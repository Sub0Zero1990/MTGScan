import 'dart:async';
import 'dart:collection';

import 'package:dio/dio.dart';

import 'cardtrader_models.dart';

/// Tipo di errore restituito da [CardTraderApi].
enum CardTraderErrorKind {
  /// Token mancante, non valido o revocato (HTTP 401).
  unauthorized,

  /// Risorsa inesistente (HTTP 404).
  notFound,

  /// Parametri non validi (HTTP 422 / 400).
  invalid,

  /// Troppe richieste anche dopo i tentativi (HTTP 429).
  rateLimited,

  /// Rete assente o timeout.
  network,

  /// Errore del server o risposta illeggibile.
  server,
}

class CardTraderException implements Exception {
  const CardTraderException(this.kind, [this.message]);

  final CardTraderErrorKind kind;
  final String? message;

  @override
  String toString() => 'CardTraderException(${kind.name}: $message)';
}

/// Limitatore a finestra scorrevole: al massimo [maxRequests] richieste in
/// [window].
class SlidingWindowLimiter {
  SlidingWindowLimiter({
    required this.maxRequests,
    required this.window,
    required this.clock,
    required this.sleep,
  });

  final int maxRequests;
  final Duration window;
  final DateTime Function() clock;
  final Future<void> Function(Duration) sleep;
  final Queue<DateTime> _sent = Queue();

  Future<void> acquire() async {
    while (true) {
      final now = clock();
      while (_sent.isNotEmpty && now.difference(_sent.first) >= window) {
        _sent.removeFirst();
      }
      if (_sent.length < maxRequests) {
        _sent.addLast(now);
        return;
      }
      final wait = window - now.difference(_sent.first);
      await sleep(
        wait > Duration.zero ? wait : const Duration(milliseconds: 1),
      );
    }
  }
}

/// Accesso a basso livello a CardTrader API v2.
///
/// - Base URL `https://api.cardtrader.com/api/v2`, header
///   `Authorization: Bearer <token>`.
/// - Limiti dichiarati: 200 richieste / 10 s in generale, 10 richieste/s per
///   `/marketplace/products`, 1 richiesta/s per `/jobs`. Il client li
///   rispetta in anticipo e, se riceve comunque 429, riprova con attesa
///   crescente (al massimo [maxRetries] volte).
class CardTraderApi {
  CardTraderApi({
    required this.token,
    Dio? dio,
    DateTime Function()? clock,
    Future<void> Function(Duration)? sleep,
    this.maxRetries = 3,
  }) : dio = dio ?? Dio(),
       _sleep = sleep ?? Future<void>.delayed,
       _clock = clock ?? DateTime.now {
    this.dio.options
      ..baseUrl = baseUrl
      ..connectTimeout = const Duration(seconds: 15)
      ..receiveTimeout = const Duration(seconds: 60)
      ..responseType = ResponseType.json
      ..headers['Accept'] = 'application/json';
    _general = SlidingWindowLimiter(
      maxRequests: 200,
      window: const Duration(seconds: 10),
      clock: _clock,
      sleep: _sleep,
    );
    _marketplace = SlidingWindowLimiter(
      maxRequests: 10,
      window: const Duration(seconds: 1),
      clock: _clock,
      sleep: _sleep,
    );
    _jobs = SlidingWindowLimiter(
      maxRequests: 1,
      window: const Duration(seconds: 1),
      clock: _clock,
      sleep: _sleep,
    );
  }

  static const String baseUrl = 'https://api.cardtrader.com/api/v2';

  /// Id del gioco Magic: The Gathering su CardTrader.
  static const int magicGameId = 1;

  /// Token salvato (letto a ogni richiesta).
  final Future<String?> Function() token;
  final Dio dio;
  final int maxRetries;
  final Future<void> Function(Duration) _sleep;
  final DateTime Function() _clock;
  late final SlidingWindowLimiter _general;
  late final SlidingWindowLimiter _marketplace;
  late final SlidingWindowLimiter _jobs;

  // ------------------------------------------------------------ endpoint

  /// `GET /info`. Con [overrideToken] verifica un token non ancora salvato.
  Future<CtInfo> info({String? overrideToken}) async => CtInfo.fromJson(
    _asMap(await _request('GET', '/info', overrideToken: overrideToken)),
  );

  /// `GET /expansions` (solo Magic).
  Future<List<CtExpansion>> expansions() async => [
    for (final e in _asList(await _request('GET', '/expansions')))
      CtExpansion.fromJson(e),
  ].where((e) => e.gameId == magicGameId || e.gameId == 0).toList();

  /// `GET /blueprints/export?expansion_id=`.
  Future<List<CtBlueprint>> blueprints(int expansionId) async => [
    for (final b in _asList(
      await _request(
        'GET',
        '/blueprints/export',
        query: {'expansion_id': expansionId},
      ),
    ))
      CtBlueprint.fromJson(b),
  ];

  /// `GET /marketplace/products?blueprint_id=` (fino a 25 offerte più
  /// economiche per blueprint). [foil] e [language] restringono la ricerca
  /// lato server; il chiamante filtra comunque anche in locale.
  Future<List<CtMarketplaceProduct>> marketplaceProducts(
    int blueprintId, {
    bool? foil,
    String? language,
  }) async {
    final data = await _request(
      'GET',
      '/marketplace/products',
      query: {
        'blueprint_id': blueprintId,
        'foil': ?foil,
        'language': ?language,
      },
      limiter: _marketplace,
    );
    // Risposta: { "<blueprint_id>": [ product, ... ] }.
    final out = <CtMarketplaceProduct>[];
    if (data is Map) {
      for (final entry in data.entries) {
        final value = entry.value;
        if (value is! List) continue;
        for (final p in value) {
          if (p is! Map) continue;
          final parsed = CtMarketplaceProduct.tryParse(
            p.cast<String, Object?>(),
          );
          if (parsed != null) out.add(parsed);
        }
      }
    } else {
      for (final p in _asList(data)) {
        final parsed = CtMarketplaceProduct.tryParse(p);
        if (parsed != null) out.add(parsed);
      }
    }
    return out;
  }

  /// `POST /products/bulk_create`: restituisce l'uuid del job asincrono.
  Future<String> bulkCreate(List<Json> products) async {
    final data = _asMap(
      await _request(
        'POST',
        '/products/bulk_create',
        body: {'products': products},
      ),
    );
    final job = data['job'];
    final uuid = switch (job) {
      final String s => s,
      final Map<Object?, Object?> m => m['uuid']?.toString(),
      _ => data['uuid']?.toString(),
    };
    if (uuid == null || uuid.isEmpty) {
      throw const CardTraderException(
        CardTraderErrorKind.server,
        'Risposta di bulk_create senza job',
      );
    }
    return uuid;
  }

  /// `GET /jobs/:uuid`.
  Future<CtJob> job(String uuid) async => CtJob.fromJson(
    _asMap(await _request('GET', '/jobs/$uuid', limiter: _jobs)),
  );

  /// `GET /products/export`: i propri product (può impiegare minuti con
  /// inventari grandi).
  Future<List<CtProduct>> exportProducts({int? blueprintId}) async => [
    for (final p in _asList(
      await _request(
        'GET',
        '/products/export',
        query: {'blueprint_id': ?blueprintId},
        receiveTimeout: const Duration(minutes: 3),
      ),
    ))
      CtProduct.fromJson(p),
  ];

  /// `GET /orders` come venditore, dal giorno [from] (filtro per data,
  /// senza ora), una pagina alla volta.
  Future<List<CtOrder>> orders({
    required DateTime from,
    int page = 1,
    int limit = 100,
  }) async {
    final day = from.toUtc();
    final fromParam =
        '${day.year.toString().padLeft(4, '0')}-'
        '${day.month.toString().padLeft(2, '0')}-'
        '${day.day.toString().padLeft(2, '0')}';
    return [
      for (final o in _asList(
        await _request(
          'GET',
          '/orders',
          query: {
            'order_as': 'seller',
            'from': fromParam,
            'sort': 'date.asc',
            'page': page,
            'limit': limit,
          },
        ),
      ))
        CtOrder.fromJson(o),
    ];
  }

  // ------------------------------------------------------------- interni

  Future<Object?> _request(
    String method,
    String path, {
    Map<String, Object?>? query,
    Object? body,
    String? overrideToken,
    SlidingWindowLimiter? limiter,
    Duration? receiveTimeout,
  }) async {
    final bearer = overrideToken ?? await token();
    if (bearer == null || bearer.trim().isEmpty) {
      throw const CardTraderException(
        CardTraderErrorKind.unauthorized,
        'Token CardTrader assente',
      );
    }
    for (var attempt = 0; ; attempt++) {
      await _general.acquire();
      if (limiter != null) await limiter.acquire();
      try {
        final response = await dio.request<Object?>(
          path,
          data: body,
          queryParameters: query,
          options: Options(
            method: method,
            receiveTimeout: receiveTimeout,
            headers: {'Authorization': 'Bearer ${bearer.trim()}'},
          ),
        );
        return response.data;
      } on DioException catch (e) {
        final status = e.response?.statusCode;
        if (status == 429 && attempt < maxRetries) {
          await _sleep(_retryDelay(e.response, attempt));
          continue;
        }
        throw _map(e);
      }
    }
  }

  Duration _retryDelay(Response<Object?>? response, int attempt) {
    final header = response?.headers.value('retry-after');
    final seconds = header == null ? null : int.tryParse(header);
    if (seconds != null) return Duration(seconds: seconds);
    return Duration(seconds: 1 << attempt);
  }

  static CardTraderException _map(DioException e) {
    final status = e.response?.statusCode;
    final message = _errorMessage(e.response?.data) ?? e.message;
    return switch (status) {
      null => CardTraderException(CardTraderErrorKind.network, message),
      401 ||
      403 => CardTraderException(CardTraderErrorKind.unauthorized, message),
      404 => CardTraderException(CardTraderErrorKind.notFound, message),
      400 || 422 => CardTraderException(CardTraderErrorKind.invalid, message),
      429 => CardTraderException(CardTraderErrorKind.rateLimited, message),
      _ => CardTraderException(CardTraderErrorKind.server, message),
    };
  }

  /// Messaggio da `{"error_code", "errors", "extra": {"message"}}` o
  /// `{"error": "..."}`.
  static String? _errorMessage(Object? data) {
    if (data is! Map) return data is String && data.isNotEmpty ? data : null;
    final extra = data['extra'];
    if (extra is Map && extra['message'] is String) {
      return extra['message'] as String;
    }
    final errors = data['errors'];
    if (errors is List && errors.isNotEmpty) return errors.join(', ');
    if (data['error'] is String) return data['error'] as String;
    return data['error_code']?.toString();
  }

  static Json _asMap(Object? data) {
    if (data is Map) return data.cast<String, Object?>();
    throw const CardTraderException(
      CardTraderErrorKind.server,
      'Risposta inattesa (atteso un oggetto)',
    );
  }

  static List<Json> _asList(Object? data) {
    if (data is List) {
      return [
        for (final e in data)
          if (e is Map) e.cast<String, Object?>(),
      ];
    }
    // Alcuni endpoint possono incapsulare la lista (`{"array": [...]}`).
    if (data is Map) {
      for (final key in const ['array', 'data', 'results']) {
        if (data[key] is List) return _asList(data[key]);
      }
    }
    throw const CardTraderException(
      CardTraderErrorKind.server,
      'Risposta inattesa (attesa una lista)',
    );
  }
}
