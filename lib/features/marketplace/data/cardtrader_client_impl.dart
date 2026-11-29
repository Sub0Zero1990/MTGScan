import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart' show Value;

import '../../../core/contracts/contracts.dart';
import '../../../core/db/app_database.dart';
import '../../../core/domain/domain.dart';
import '../../../core/l10n/delegates.dart';
import '../../../core/utils/text.dart';
import '../l10n/generated/marketplace_l10n.dart';
import 'cardtrader_api.dart';
import 'cardtrader_mapping.dart';
import 'cardtrader_models.dart';
import 'marketplace_dao.dart';

/// Implementazione reale di [CardTraderClient] su CardTrader API v2.
///
/// - Token solo in [SecureStore] (`SecureKeys.cardTraderToken`).
/// - Mappatura stampa → blueprint: cache `card_trader_blueprints` per
///   `scryfall_id`; se manca, `/expansions` (codice set Scryfall = `code`
///   CardTrader, poi nome) e `/blueprints/export?expansion_id=`; le stampe
///   non inglesi (id Scryfall diverso dal blueprint) si abbinano per numero
///   da collezione + nome.
/// - Pubblicazione: `POST /products/bulk_create` (asincrono) → `GET
///   /jobs/:uuid` → `GET /products/export` per leggere gli id creati,
///   riconosciuti da `user_data_field` (`mtgscanner:item:<id riga>`).
class CardTraderApiClient implements CardTraderClient {
  CardTraderApiClient({
    required this.secureStore,
    required this.dao,
    CardTraderApi? api,
    DateTime Function()? clock,
    Future<void> Function(Duration)? sleep,
    this.jobPollInterval = const Duration(seconds: 2),
    this.maxJobPolls = 60,
    this.maxOrderPages = 20,
  }) : _clock = clock ?? DateTime.now,
       _sleep = sleep ?? Future<void>.delayed {
    this.api =
        api ?? CardTraderApi(token: _readToken, clock: _clock, sleep: _sleep);
  }

  final SecureStore secureStore;
  final MarketplaceDao dao;
  final DateTime Function() _clock;
  final Future<void> Function(Duration) _sleep;
  late final CardTraderApi api;
  final Duration jobPollInterval;
  final int maxJobPolls;
  final int maxOrderPages;

  static const int _ordersPageSize = 100;

  List<CtExpansion>? _expansions;
  final Map<int, List<CtBlueprint>> _blueprintsByExpansion = {};
  final Map<int, CtBlueprint> _blueprintsById = {};

  MarketplaceL10n get _l10n => lookupMarketplaceL10n(kAppLocale);

  Future<String?> _readToken() => secureStore.read(SecureKeys.cardTraderToken);

  // -------------------------------------------------------- connessione

  @override
  Future<bool> isConnected() async {
    final token = await _readToken();
    return token != null && token.trim().isNotEmpty;
  }

  @override
  Future<CardTraderAccount> connect(String token) async {
    final trimmed = token.trim();
    if (trimmed.isEmpty) {
      throw const CardTraderException(
        CardTraderErrorKind.unauthorized,
        'Token vuoto',
      );
    }
    final info = await api.info(overrideToken: trimmed);
    await secureStore.write(SecureKeys.cardTraderToken, trimmed);
    return _account(info);
  }

  @override
  Future<void> disconnect() async {
    await secureStore.delete(SecureKeys.cardTraderToken);
    _expansions = null;
    _blueprintsByExpansion.clear();
    _blueprintsById.clear();
  }

  @override
  Future<CardTraderAccount> info() async => _account(await api.info());

  static CardTraderAccount _account(CtInfo info) => CardTraderAccount(
    id: info.userId ?? info.appId,
    username: info.username ?? info.appName,
    email: info.email,
  );

  // ------------------------------------------------------------- prezzi

  /// Prezzi del marketplace per una stampa: offerte NM (o Mint) nella
  /// lingua della stampa e con lo stesso foil, escluse firmate, alterate e
  /// gradate. `low` = più economica, `trend` = media delle offerte trovate
  /// (le ≤ 25 più economiche restituite dall'API). [condition] è ignorata:
  /// le quotazioni sono NM e il moltiplicatore lo applica `PriceService`.
  @override
  Future<PriceQuote?> marketQuote(
    CardPrint card, {
    bool foil = false,
    Condition condition = Condition.nearMint,
  }) async {
    if (!await isConnected()) return null;
    try {
      final bp = await resolveBlueprint(card);
      if (bp == null) return null;
      final language = CardTraderMapping.language(card.lang);
      final offers = await api.marketplaceProducts(
        bp.id,
        foil: foil,
        language: language,
      );
      final prices = [
        for (final o in offers)
          if (_isComparableOffer(o, foil: foil, language: language))
            o.priceCents,
      ]..sort();
      if (prices.isEmpty) return null;
      final sum = prices.fold(0, (s, p) => s + p);
      return PriceQuote(
        source: PriceSource.cardtrader,
        scryfallId: card.scryfallId,
        cardmarketId: card.cardmarketId,
        foil: foil,
        low: Money(prices.first),
        trend: Money(sum).multiplyRatio(1, prices.length),
        fetchedAt: _clock(),
      );
    } on CardTraderException {
      return null;
    }
  }

  static const Set<String> _nmOrBetter = {'mint', 'near mint'};

  static bool _isComparableOffer(
    CtMarketplaceProduct o, {
    required bool foil,
    required String language,
  }) =>
      o.currency.toUpperCase() == 'EUR' &&
      _nmOrBetter.contains(o.condition?.toLowerCase()) &&
      (o.foil ?? false) == foil &&
      (o.language == null || o.language!.toLowerCase() == language) &&
      !o.signed &&
      !o.altered &&
      !o.graded;

  // ---------------------------------------------------------- blueprint

  /// Blueprint CardTrader della stampa, `null` se non trovato. Con i dati
  /// di dettaglio (proprietà ammesse) solo se scaricati in questa sessione.
  Future<({int id, CtBlueprint? details})?> resolveBlueprint(
    CardPrint card,
  ) async {
    final cached = await dao.blueprintFor(card.scryfallId);
    if (cached != null) {
      return (
        id: cached.blueprintId,
        details: _blueprintsById[cached.blueprintId],
      );
    }
    final expansion = await _expansionFor(card);
    if (expansion == null) return null;
    final blueprints = await _blueprintsOf(expansion.id);
    final match = _match(card, blueprints);
    if (match == null) return null;
    if (match.scryfallId != card.scryfallId) {
      await dao.upsertBlueprints([
        CardTraderBlueprintsCompanion.insert(
          scryfallId: card.scryfallId,
          blueprintId: match.id,
          expansionId: Value(match.expansionId),
          fetchedAt: _clock(),
        ),
      ]);
    }
    return (id: match.id, details: match);
  }

  Future<CtExpansion?> _expansionFor(CardPrint card) async {
    final all = _expansions ??= await api.expansions();
    final code = card.setCode.toLowerCase();
    return all.firstWhereOrNull((e) => e.code.toLowerCase() == code) ??
        all.firstWhereOrNull(
          (e) => e.name.toLowerCase() == card.setName.toLowerCase(),
        );
  }

  Future<List<CtBlueprint>> _blueprintsOf(int expansionId) async {
    final cached = _blueprintsByExpansion[expansionId];
    if (cached != null) return cached;
    final list = await api.blueprints(expansionId);
    _blueprintsByExpansion[expansionId] = list;
    for (final b in list) {
      _blueprintsById[b.id] = b;
    }
    final now = _clock();
    await dao.upsertBlueprints([
      for (final b in list)
        if (b.scryfallId case final String id when id.isNotEmpty)
          CardTraderBlueprintsCompanion.insert(
            scryfallId: id,
            blueprintId: b.id,
            expansionId: Value(b.expansionId),
            fetchedAt: now,
          ),
    ]);
    return list;
  }

  static String _number(String? n) {
    final s = (n ?? '').trim().toLowerCase();
    final stripped = s.replaceFirst(RegExp('^0+(?=.)'), '');
    return stripped;
  }

  static CtBlueprint? _match(CardPrint card, List<CtBlueprint> blueprints) {
    final exact = blueprints.firstWhereOrNull(
      (b) => b.scryfallId == card.scryfallId,
    );
    if (exact != null) return exact;
    final name = cardNameKey(card.oracleName);
    final sameName = blueprints
        .where((b) => cardNameKey(b.name) == name)
        .toList();
    final number = _number(card.collectorNumber);
    final byNumber = sameName
        .where((b) => _number(b.collectorNumber) == number)
        .toList();
    if (byNumber.length == 1) return byNumber.single;
    // Solo nome: accettabile se non ci sono varianti ambigue.
    if (byNumber.isEmpty && sameName.length == 1) return sameName.single;
    return null;
  }

  // -------------------------------------------------------- pubblicazione

  @override
  Future<ListingPreview> previewListings(List<ListingRequest> requests) async {
    final prepared = await _prepare(requests);
    final warnings = <String>[
      if (!await isConnected()) _l10n.ctWarningNotConnected,
      for (final p in prepared) ...p.warnings,
    ];
    return ListingPreview(
      marketplace: Marketplace.cardtrader,
      requests: requests,
      payload: _encode([
        for (final p in prepared)
          if (p.payload != null) p.payload!,
      ]),
      warnings: warnings,
    );
  }

  /// Corpo esatto di `POST /products/bulk_create`.
  static String _encode(List<Json> products) =>
      const JsonEncoder.withIndent('  ').convert({'products': products});

  @override
  Future<List<ListingResult>> publishListings(
    List<ListingRequest> requests,
  ) async {
    final prepared = await _prepare(requests);
    final results = <_Prepared, ListingResult>{};
    final valid = <_Prepared>[];
    for (final p in prepared) {
      if (p.payload == null) {
        results[p] = ListingResult(
          request: p.request,
          success: false,
          errorMessage: p.error ?? _l10n.ctErrorBlueprintNotFound,
        );
      } else {
        valid.add(p);
      }
    }
    if (valid.isNotEmpty) {
      final outcome = await _bulkCreate(valid);
      results.addAll(outcome);
    }
    return [for (final p in prepared) results[p]!];
  }

  Future<Map<_Prepared, ListingResult>> _bulkCreate(
    List<_Prepared> valid,
  ) async {
    ListingResult fail(_Prepared p, String message) => ListingResult(
      request: p.request,
      success: false,
      errorMessage: message,
    );
    Map<_Prepared, ListingResult> failAll(String message) => {
      for (final p in valid) p: fail(p, message),
    };

    final CtJob job;
    try {
      final uuid = await api.bulkCreate([for (final p in valid) p.payload!]);
      var current = await api.job(uuid);
      var polls = 1;
      while (!current.isFinished && polls < maxJobPolls) {
        await _sleep(jobPollInterval);
        current = await api.job(uuid);
        polls++;
      }
      job = current;
    } on CardTraderException catch (e) {
      return failAll(_l10n.ctErrorPublish(e.message ?? e.kind.name));
    }
    if (job.isFailed) {
      return failAll(_l10n.ctErrorPublish(job.message ?? job.state));
    }
    if (!job.isCompleted) return failAll(_l10n.ctErrorJobTimeout);

    final List<CtProduct> own;
    try {
      own = await api.exportProducts();
    } on CardTraderException catch (e) {
      return failAll(_l10n.ctErrorPublish(e.message ?? e.kind.name));
    }
    final used = <int>{};
    final out = <_Prepared, ListingResult>{};
    for (final p in valid) {
      final tag = CardTraderMapping.userDataFor(p.request.inventoryItemId);
      final candidates =
          own
              .where(
                (o) =>
                    o.userDataField == tag &&
                    o.blueprintId == p.blueprintId &&
                    !used.contains(o.id),
              )
              .toList()
            ..sort((a, b) {
              int score(CtProduct o) =>
                  (o.priceCents == p.request.price.cents ? 2 : 0) +
                  (o.quantity == p.request.quantity ? 1 : 0);
              final s = score(b).compareTo(score(a));
              return s != 0 ? s : b.id.compareTo(a.id);
            });
      final product = candidates.firstOrNull;
      if (product == null) {
        out[p] = fail(p, _l10n.ctErrorProductNotFound);
      } else {
        used.add(product.id);
        out[p] = ListingResult(
          request: p.request,
          success: true,
          externalId: product.id.toString(),
        );
      }
    }
    return out;
  }

  Future<List<_Prepared>> _prepare(List<ListingRequest> requests) async {
    final connected = await isConnected();
    final out = <_Prepared>[];
    for (final r in requests) {
      final card = r.cardPrint.oracleName;
      if (!connected) {
        out.add(
          _Prepared(r, payload: _payload(r, null, r.condition.cardTraderName)),
        );
        continue;
      }
      ({int id, CtBlueprint? details})? bp;
      try {
        bp = await resolveBlueprint(r.cardPrint);
      } on CardTraderException {
        final msg = _l10n.ctWarningLookupFailed(card);
        out.add(_Prepared(r, error: msg, warnings: [msg]));
        continue;
      }
      if (bp == null) {
        final msg = _l10n.ctWarningBlueprintNotFound(card);
        out.add(_Prepared(r, error: msg, warnings: [msg]));
        continue;
      }
      final details = bp.details;
      final language = CardTraderMapping.language(r.language);
      final languages = details?.possibleValues('mtg_language');
      if (languages != null &&
          !languages.map((l) => l.toLowerCase()).contains(language)) {
        final msg = _l10n.ctWarningLanguageUnavailable(
          card,
          r.language.shortLabel,
        );
        out.add(_Prepared(r, error: msg, warnings: [msg]));
        continue;
      }
      final foils = details?.possibleValues('mtg_foil');
      if (r.foil && foils != null && !foils.contains('true')) {
        final msg = _l10n.ctWarningFoilUnavailable(card);
        out.add(_Prepared(r, error: msg, warnings: [msg]));
        continue;
      }
      final condition = CardTraderMapping.conditionFor(
        r.condition,
        details?.possibleValues('condition'),
      );
      if (condition == null) {
        final msg = _l10n.ctWarningConditionUnavailable(card);
        out.add(_Prepared(r, error: msg, warnings: [msg]));
        continue;
      }
      out.add(
        _Prepared(
          r,
          blueprintId: bp.id,
          payload: _payload(r, bp.id, condition),
          warnings: [
            if (condition != r.condition.cardTraderName)
              _l10n.ctWarningConditionAdjusted(
                card,
                r.condition.cardTraderName,
                condition,
              ),
          ],
        ),
      );
    }
    return out;
  }

  static Json _payload(ListingRequest r, int? blueprintId, String condition) =>
      {
        'blueprint_id': blueprintId,
        'price': CardTraderMapping.priceForPayload(r.price),
        'quantity': r.quantity,
        'error_mode': 'strict',
        'user_data_field': CardTraderMapping.userDataFor(r.inventoryItemId),
        'properties': {
          'condition': condition,
          'mtg_language': CardTraderMapping.language(r.language),
          'mtg_foil': r.foil,
        },
      };

  // --------------------------------------------------------------- ordini

  /// Ordini come venditore pagati (o oltre) dopo [since]. Gli ordini
  /// annullati o con richiesta di annullamento sono esclusi. Senza token
  /// restituisce una lista vuota.
  @override
  Future<List<MarketplaceOrder>> ordersSince(DateTime since) async {
    if (!await isConnected()) return const [];
    final all = <CtOrder>[];
    for (var page = 1; page <= maxOrderPages; page++) {
      final batch = await api.orders(
        from: since,
        page: page,
        limit: _ordersPageSize,
      );
      all.addAll(batch);
      if (batch.length < _ordersPageSize) break;
    }
    final seen = <int>{};
    return [
      for (final o in all)
        if (seen.add(o.id) &&
            o.isSale &&
            (o.orderAs == null || o.orderAs == 'seller') &&
            o.soldAt != null &&
            o.soldAt!.isAfter(since))
          MarketplaceOrder(
            externalId: o.id.toString(),
            marketplace: Marketplace.cardtrader,
            createdAt: o.soldAt!,
            lines: [
              for (final i in o.items)
                OrderLine(
                  cardName: i.name,
                  scryfallId: i.scryfallId,
                  blueprintId: i.blueprintId,
                  externalProductId: i.productId?.toString(),
                  quantity: i.quantity,
                  unitPrice: i.priceCents == null ? null : Money(i.priceCents!),
                ),
            ],
          ),
    ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  // ------------------------------------------------- API non condivise

  /// I propri product su CardTrader (`/products/export`).
  Future<List<CtProduct>> listOwnProducts() => api.exportProducts();
}

class _Prepared {
  _Prepared(
    this.request, {
    this.payload,
    this.blueprintId,
    this.error,
    this.warnings = const [],
  });

  final ListingRequest request;
  final Json? payload;
  final int? blueprintId;

  /// Motivo per cui la richiesta non è pubblicabile.
  final String? error;
  final List<String> warnings;
}
