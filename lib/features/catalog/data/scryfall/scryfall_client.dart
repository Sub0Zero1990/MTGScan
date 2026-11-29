import 'dart:convert';
import 'dart:math' as math;

import 'package:dio/dio.dart';

import 'rate_limiter.dart';

typedef JsonMap = Map<String, Object?>;

/// Errore restituito da Scryfall (oggetto `error`, vedi
/// https://scryfall.com/docs/api/errors) o errore di rete
/// ([status] `null`, [code] `network`).
class ScryfallException implements Exception {
  const ScryfallException({
    required this.status,
    required this.code,
    required this.details,
    this.type,
    this.warnings = const [],
  });

  /// Converte un oggetto `error` di Scryfall.
  factory ScryfallException.fromJson(JsonMap json, {int? httpStatus}) =>
      ScryfallException(
        status: (json['status'] as num?)?.toInt() ?? httpStatus,
        code: json['code'] as String? ?? 'unknown',
        details: json['details'] as String? ?? '',
        type: json['type'] as String?,
        warnings: [
          for (final w in json['warnings'] as List<Object?>? ?? const [])
            if (w is String) w,
        ],
      );

  /// Codice HTTP; `null` per errori di rete/timeout.
  final int? status;

  /// `code` di Scryfall (`not_found`, `bad_request`, …) o `network`.
  final String code;
  final String details;

  /// Dettaglio facoltativo (es. `ambiguous` per `cards/named?fuzzy`).
  final String? type;
  final List<String> warnings;

  bool get isNotFound => status == 404;
  bool get isAmbiguous => type == 'ambiguous';

  /// Errore di connettività (nessuna risposta dal server).
  bool get isNetwork => status == null;

  /// Errore temporaneo lato server o limite superato.
  bool get isTransient => isNetwork || status == 429 || (status ?? 0) >= 500;

  @override
  String toString() =>
      'ScryfallException($status $code${type == null ? '' : '/$type'}: '
      '$details)';
}

/// Una pagina di un oggetto `list` di Scryfall.
class ScryfallPage {
  const ScryfallPage({
    required this.data,
    this.hasMore = false,
    this.nextPage,
    this.totalCards,
    this.notFound = const [],
    this.warnings = const [],
  });

  factory ScryfallPage.fromJson(JsonMap json) => ScryfallPage(
    data: [
      for (final d in json['data'] as List<Object?>? ?? const [])
        if (d is Map) d.cast<String, Object?>(),
    ],
    hasMore: json['has_more'] as bool? ?? false,
    nextPage: json['next_page'] as String?,
    totalCards: (json['total_cards'] as num?)?.toInt(),
    notFound: [
      for (final d in json['not_found'] as List<Object?>? ?? const [])
        if (d is Map) d.cast<String, Object?>(),
    ],
    warnings: [
      for (final w in json['warnings'] as List<Object?>? ?? const [])
        if (w is String) w,
    ],
  );

  final List<JsonMap> data;
  final bool hasMore;
  final String? nextPage;
  final int? totalCards;

  /// Identificatori non trovati (`cards/collection`).
  final List<JsonMap> notFound;
  final List<String> warnings;
}

/// Parametri di `cards/search`.
enum ScryfallUnique { cards, art, prints }

/// Client HTTP per https://api.scryfall.com.
///
/// - header `User-Agent` e `Accept` obbligatori (docs/api, "Required
///   Headers");
/// - rate limit con [ScryfallRateLimiter] (10/s, 2/s per gli endpoint di
///   ricerca);
/// - retry con backoff esponenziale su 5xx ed errori di rete; su 429 pausa
///   globale (Retry-After o [rateLimitPause]) e un solo nuovo tentativo;
/// - errori convertiti in [ScryfallException] dall'oggetto `error`.
class ScryfallClient {
  ScryfallClient({
    Dio? dio,
    ScryfallRateLimiter? rateLimiter,
    Sleeper? sleep,
    this.userAgent = defaultUserAgent,
    this.maxRetries = 3,
    this.maxRateLimitRetries = 1,
    this.initialBackoff = const Duration(milliseconds: 500),
    this.maxBackoff = const Duration(seconds: 8),
    this.rateLimitPause = const Duration(seconds: 30),
    this.maxSearchPages = 10,
  }) : dio = dio ?? Dio(),
       rateLimiter = rateLimiter ?? ScryfallRateLimiter(sleep: sleep),
       _sleep = sleep ?? SystemTimeSource().sleep {
    this.dio.options
      ..baseUrl = baseUrl
      ..connectTimeout = const Duration(seconds: 10)
      ..receiveTimeout = const Duration(seconds: 30)
      ..responseType = ResponseType.json
      ..headers.addAll({'User-Agent': userAgent, 'Accept': 'application/json'});
  }

  static const baseUrl = 'https://api.scryfall.com';
  static const defaultUserAgent = 'MTGScanner/0.1';

  /// Massimo di identificatori per `cards/collection` (verificato: con 76
  /// Scryfall risponde 400 `bad_request`).
  static const collectionBatchSize = 75;

  final Dio dio;
  final ScryfallRateLimiter rateLimiter;
  final String userAgent;
  final int maxRetries;
  final int maxRateLimitRetries;
  final Duration initialBackoff;
  final Duration maxBackoff;
  final Duration rateLimitPause;

  /// Limite di pagine seguite da [searchAll] (175 carte per pagina).
  final int maxSearchPages;
  final Sleeper _sleep;

  // ---------------------------------------------------------------------------
  // Endpoint
  // ---------------------------------------------------------------------------

  /// `GET cards/{id}`.
  Future<JsonMap> card(String scryfallId) =>
      _getJson('/cards/${Uri.encodeComponent(scryfallId)}');

  /// `GET cards/{set}/{number}[/{lang}]`.
  Future<JsonMap> cardBySetAndNumber(
    String setCode,
    String collectorNumber, {
    String? lang,
  }) {
    final parts = [
      'cards',
      setCode.toLowerCase(),
      collectorNumber,
      ?lang,
    ].map(Uri.encodeComponent);
    return _getJson('/${parts.join('/')}');
  }

  /// `GET cards/named?fuzzy=` (accetta anche nomi stampati non inglesi).
  Future<JsonMap> namedFuzzy(String name) =>
      _getJson('/cards/named', query: {'fuzzy': name});

  /// `GET cards/named?exact=`.
  Future<JsonMap> namedExact(String name) =>
      _getJson('/cards/named', query: {'exact': name});

  /// `GET cards/search`: una pagina.
  Future<ScryfallPage> search(
    String query, {
    ScryfallUnique unique = ScryfallUnique.cards,
    String order = 'released',
    String dir = 'desc',
    bool includeMultilingual = false,
  }) async => ScryfallPage.fromJson(
    await _getJson(
      '/cards/search',
      query: {
        'q': query,
        'unique': unique.name,
        'order': order,
        'dir': dir,
        if (includeMultilingual) 'include_multilingual': 'true',
      },
    ),
  );

  /// `GET cards/search` seguendo `next_page` (al massimo [maxSearchPages]).
  /// Nessun risultato (404 `not_found`) → lista vuota.
  Future<List<JsonMap>> searchAll(
    String query, {
    ScryfallUnique unique = ScryfallUnique.prints,
    String order = 'released',
    String dir = 'desc',
    bool includeMultilingual = false,
  }) async {
    ScryfallPage page;
    try {
      page = await search(
        query,
        unique: unique,
        order: order,
        dir: dir,
        includeMultilingual: includeMultilingual,
      );
    } on ScryfallException catch (e) {
      if (e.isNotFound) return const [];
      rethrow;
    }
    final out = [...page.data];
    var pages = 1;
    while (page.hasMore && page.nextPage != null && pages < maxSearchPages) {
      page = ScryfallPage.fromJson(await _getJson(page.nextPage!));
      out.addAll(page.data);
      pages++;
    }
    return out;
  }

  /// `POST cards/collection` in batch da [collectionBatchSize].
  /// Gli identificatori sono oggetti come `{"id": …}`, `{"name": …}`,
  /// `{"set": …, "collector_number": …}`.
  Future<ScryfallPage> collection(List<JsonMap> identifiers) async {
    final data = <JsonMap>[];
    final notFound = <JsonMap>[];
    for (var i = 0; i < identifiers.length; i += collectionBatchSize) {
      final batch = identifiers.sublist(
        i,
        math.min(i + collectionBatchSize, identifiers.length),
      );
      final page = ScryfallPage.fromJson(
        await _sendJson(
          'POST',
          '/cards/collection',
          body: {'identifiers': batch},
        ),
      );
      data.addAll(page.data);
      notFound.addAll(page.notFound);
    }
    return ScryfallPage(data: data, notFound: notFound);
  }

  /// `GET catalog/card-names`: tutti i nomi oracle inglesi.
  Future<List<String>> cardNames() async {
    final json = await _getJson('/catalog/card-names');
    return [
      for (final n in json['data'] as List<Object?>? ?? const [])
        if (n is String) n,
    ];
  }

  /// `GET sets` (segue `next_page` se presente).
  Future<List<JsonMap>> sets() async {
    var page = ScryfallPage.fromJson(await _getJson('/sets'));
    final out = [...page.data];
    while (page.hasMore && page.nextPage != null) {
      page = ScryfallPage.fromJson(await _getJson(page.nextPage!));
      out.addAll(page.data);
    }
    return out;
  }

  // ---------------------------------------------------------------------------
  // Trasporto
  // ---------------------------------------------------------------------------

  Future<JsonMap> _getJson(String path, {Map<String, Object?>? query}) =>
      _sendJson('GET', path, query: query);

  Future<JsonMap> _sendJson(
    String method,
    String path, {
    Map<String, Object?>? query,
    Object? body,
  }) async {
    final limiterPath = Uri.parse(path).path;
    var retries = 0;
    var rateLimitRetries = 0;
    while (true) {
      await rateLimiter.acquire(limiterPath);
      try {
        final response = await dio.request<Object?>(
          path,
          queryParameters: query,
          data: body,
          options: Options(
            method: method,
            contentType: body == null ? null : Headers.jsonContentType,
          ),
        );
        return _asJsonMap(response.data);
      } on DioException catch (e) {
        final error = _toException(e);
        if (error.status == 429) {
          final pause = _retryAfter(e.response) ?? rateLimitPause;
          rateLimiter.pauseFor(pause);
          if (rateLimitRetries++ < maxRateLimitRetries) continue;
          throw error;
        }
        if (error.isTransient && retries < maxRetries) {
          await _sleep(_backoff(retries++));
          continue;
        }
        throw error;
      }
    }
  }

  Duration _backoff(int attempt) {
    final us = initialBackoff.inMicroseconds * math.pow(2, attempt);
    return Duration(
      microseconds: math.min(us.toInt(), maxBackoff.inMicroseconds),
    );
  }

  static Duration? _retryAfter(Response<Object?>? response) {
    final value = response?.headers.value('retry-after');
    final seconds = value == null ? null : int.tryParse(value.trim());
    return seconds == null ? null : Duration(seconds: seconds);
  }

  static JsonMap _asJsonMap(Object? data) {
    final decoded = data is String ? jsonDecode(data) : data;
    if (decoded is Map) return decoded.cast<String, Object?>();
    throw const ScryfallException(
      status: 200,
      code: 'invalid_response',
      details: 'Risposta non JSON',
    );
  }

  static ScryfallException _toException(DioException e) {
    final response = e.response;
    if (response == null) {
      return ScryfallException(
        status: null,
        code: 'network',
        details: e.message ?? e.type.name,
      );
    }
    try {
      final json = _asJsonMap(response.data);
      if (json['object'] == 'error') {
        return ScryfallException.fromJson(
          json,
          httpStatus: response.statusCode,
        );
      }
    } on Object {
      // Corpo non JSON (es. pagina HTML di un proxy): uso solo lo status.
    }
    return ScryfallException(
      status: response.statusCode,
      code: 'http_${response.statusCode}',
      details: response.statusMessage ?? '',
    );
  }
}
