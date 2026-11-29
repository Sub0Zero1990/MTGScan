import 'dart:async';

import '../../../core/contracts/contracts.dart';
import '../../../core/db/app_database.dart';
import '../../../core/domain/domain.dart';
import 'price_guide_entry.dart';
import 'price_guide_updater.dart';
import 'pricing_dao.dart';
import 'pricing_settings.dart';

/// [PriceService] reale: aggrega tre fonti, tutte quotate **NM**.
///
/// 1. **Scryfall** (`prices.eur` / `eur_foil`, cioè il trend Cardmarket):
///    dalla stampa aggiornata del catalogo (`CatalogRepository.printById`,
///    cache di WP-A), altrimenti dalla `CardPrint` ricevuta.
/// 2. **Price guide Cardmarket** (tabella `cardmarket_price_guide`, chiave
///    `cardmarketId`): low, trend, avg1/7/30 e varianti foil.
/// 3. **Marketplace CardTrader** (`CardTraderClient.marketQuote`), in cache
///    in `price_quotes` (chiave id Scryfall) per [cardTraderTtl].
///
/// Lo [PriceSnapshot] (vedi [buildPriceSnapshot]) applica poi il
/// moltiplicatore della condizione.
class AggregatedPriceService implements PriceService {
  AggregatedPriceService({
    required this._dao,
    required this._settings,
    required this._cardTrader,
    required this._clock,
    this._catalog,
    this._guideUpdater,
    this.cardTraderTtl = const Duration(hours: 6),
    this.remoteTimeout = const Duration(seconds: 8),
    this.autoRefreshInterval = const Duration(hours: 1),
    this.cardTraderConcurrency = 4,
  });

  final PricingDao _dao;
  final PricingSettings _settings;
  final CardTraderClient _cardTrader;
  final DateTime Function() _clock;
  final CatalogRepository? _catalog;
  final PriceGuideUpdater? _guideUpdater;

  /// Validità delle quotazioni CardTrader in cache.
  final Duration cardTraderTtl;

  /// Timeout per catalogo e CardTrader (poi si usa ciò che c'è in cache).
  final Duration remoteTimeout;

  /// Ogni quanto, al massimo, una richiesta di prezzi avvia in background
  /// il controllo del price guide (che poi scarica solo una volta al giorno).
  final Duration autoRefreshInterval;
  final int cardTraderConcurrency;

  DateTime? _lastAutoRefresh;

  // --- Contratto -----------------------------------------------------------

  @override
  Future<PriceSnapshot> snapshot(
    CardPrint card, {
    bool foil = false,
    Condition condition = Condition.nearMint,
  }) async {
    final quotes = await this.quotes(card, foil: foil);
    return buildPriceSnapshot(
      scryfallId: card.scryfallId,
      foil: foil,
      condition: condition,
      quotes: quotes,
      multipliers: await _settings.multipliers(),
      now: _clock(),
    );
  }

  @override
  Future<Map<int, PriceSnapshot>> snapshotsForItems(
    List<InventoryItem> items,
  ) async {
    if (items.isEmpty) return const {};
    _maybeAutoRefresh();
    final now = _clock();
    final multipliers = await _settings.multipliers();

    // Una sola lettura per stampa, anche se più righe la condividono.
    final prints = <String, CardPrint>{
      for (final i in items) i.cardPrint.scryfallId: i.cardPrint,
    };
    final fresh = await _freshPrints(prints.keys);
    CardPrint merged(String id) => _merge(prints[id]!, fresh[id]);

    final guideIds = {for (final id in prints.keys) ?merged(id).cardmarketId};
    final guideRows = await _dao.guideRows(guideIds);

    final keys = {for (final i in items) (i.cardPrint.scryfallId, i.foil)};
    final ctQuotes = <(String, bool), PriceQuote?>{};
    final queue = keys.toList();
    Future<void> worker() async {
      while (queue.isNotEmpty) {
        final key = queue.removeLast();
        ctQuotes[key] = await _cardTraderQuote(merged(key.$1), foil: key.$2);
      }
    }

    await Future.wait([
      for (var i = 0; i < cardTraderConcurrency; i++) worker(),
    ]);

    return {
      for (final item in items)
        item.id: () {
          final card = merged(item.cardPrint.scryfallId);
          final row = card.cardmarketId == null
              ? null
              : guideRows[card.cardmarketId];
          return buildPriceSnapshot(
            scryfallId: card.scryfallId,
            foil: item.foil,
            condition: item.condition,
            quotes: [
              ?_scryfallQuote(card, foil: item.foil, now: now),
              if (row != null)
                guideQuoteFromRow(
                  row,
                  foil: item.foil,
                  fetchedAt: row.updatedAt,
                  scryfallId: card.scryfallId,
                ),
              ?ctQuotes[(card.scryfallId, item.foil)],
            ],
            multipliers: multipliers,
            now: now,
          );
        }(),
    };
  }

  @override
  Future<List<PriceQuote>> quotes(CardPrint card, {bool foil = false}) async {
    _maybeAutoRefresh();
    final now = _clock();
    final fresh = await _freshPrints([card.scryfallId]);
    final merged = _merge(card, fresh[card.scryfallId]);
    final guideId = merged.cardmarketId;
    final row = guideId == null ? null : await _dao.guideRow(guideId);
    return [
      ?_scryfallQuote(merged, foil: foil, now: now),
      if (row != null)
        guideQuoteFromRow(
          row,
          foil: foil,
          fetchedAt: row.updatedAt,
          scryfallId: card.scryfallId,
        ),
      ?await _cardTraderQuote(merged, foil: foil),
    ];
  }

  @override
  Future<Money?> suggestedPrice(
    PriceSnapshot snapshot,
    PricingStrategy strategy,
  ) async => (await _settings.rules()).suggest(snapshot, strategy);

  @override
  Stream<ConditionMultipliers> watchConditionMultipliers() =>
      _settings.watchMultipliers();

  @override
  Future<void> saveConditionMultipliers(ConditionMultipliers multipliers) =>
      _settings.saveMultipliers(multipliers);

  @override
  Future<void> refreshPriceGuide({bool force = false}) async {
    await _guideUpdater?.refresh(force: force);
  }

  // --- Fonti ---------------------------------------------------------------

  /// Controllo del price guide in background (errori ignorati: restano i
  /// dati del giorno prima e il fallback Scryfall).
  void _maybeAutoRefresh() {
    final updater = _guideUpdater;
    if (updater == null) return;
    final now = _clock();
    final last = _lastAutoRefresh;
    if (last != null && now.difference(last).abs() < autoRefreshInterval) {
      return;
    }
    _lastAutoRefresh = now;
    unawaited(updater.refresh().then((_) {}, onError: (Object _) {}));
  }

  Future<Map<String, CardPrint>> _freshPrints(Iterable<String> ids) async {
    final catalog = _catalog;
    if (catalog == null) return const {};
    try {
      final list = await catalog.printsByIds(ids).timeout(remoteTimeout);
      return {for (final p in list) p.scryfallId: p};
    } on Object {
      return const {};
    }
  }

  /// Prezzi e `cardmarketId` più recenti dal catalogo, il resto dalla stampa
  /// ricevuta.
  static CardPrint _merge(CardPrint card, CardPrint? fresh) {
    if (fresh == null) return card;
    return card.copyWith(
      cardmarketId: card.cardmarketId ?? fresh.cardmarketId,
      priceEur: fresh.priceEur ?? card.priceEur,
      priceEurFoil: fresh.priceEurFoil ?? card.priceEurFoil,
    );
  }

  static PriceQuote? _scryfallQuote(
    CardPrint card, {
    required bool foil,
    required DateTime now,
  }) {
    final price = card.scryfallPrice(foil: foil);
    if (price == null) return null;
    return PriceQuote(
      source: PriceSource.scryfall,
      scryfallId: card.scryfallId,
      cardmarketId: card.cardmarketId,
      foil: foil,
      trend: price,
      fetchedAt: now,
    );
  }

  /// Quotazione CardTrader NM: cache valida → cache; altrimenti chiamata al
  /// client (con timeout) e salvataggio; in errore la cache scaduta.
  Future<PriceQuote?> _cardTraderQuote(
    CardPrint card, {
    required bool foil,
  }) async {
    final now = _clock();
    final cachedRow = await _dao.quote(
      PriceSource.cardtrader,
      card.scryfallId,
      foil,
    );
    final cached = cachedRow == null ? null : _quoteFromRow(cachedRow, card);
    if (cached != null &&
        now.difference(cached.fetchedAt).abs() < cardTraderTtl) {
      return cached;
    }
    try {
      final quote = await _cardTrader
          .marketQuote(card, foil: foil)
          .timeout(remoteTimeout);
      if (quote == null) return null;
      final stored = quote.copyWith(
        source: PriceSource.cardtrader,
        scryfallId: card.scryfallId,
        foil: foil,
        fetchedAt: now,
      );
      await _dao.upsertQuote(
        source: PriceSource.cardtrader,
        cardKey: card.scryfallId,
        quote: stored,
      );
      return stored;
    } on Object {
      return cached;
    }
  }

  static PriceQuote _quoteFromRow(PriceQuoteRow row, CardPrint card) =>
      PriceQuote(
        source: row.source,
        scryfallId: card.scryfallId,
        cardmarketId: card.cardmarketId,
        foil: row.foil,
        low: row.low,
        trend: row.trend,
        avgRecent: row.avgRecent,
        avg1: row.avg1,
        avg7: row.avg7,
        avg30: row.avg30,
        fetchedAt: row.fetchedAt,
      );
}

/// Combina le quotazioni NM di una copia in uno [PriceSnapshot] e applica il
/// moltiplicatore di [condition] a ogni importo.
///
/// - **Trend**: price guide Cardmarket, poi Scryfall.
/// - **Più basso**: price guide Cardmarket, poi il più basso CardTrader.
/// - **Media recente**: price guide (avg7, poi avg1/avg30).
/// - **Per marketplace** (§4.1): Cardmarket = trend; CardTrader = prezzo più
///   basso del marketplace CardTrader (o il suo trend). Un marketplace senza
///   dati è assente (`priceOn` ripiega sul riferimento).
PriceSnapshot buildPriceSnapshot({
  required String scryfallId,
  required bool foil,
  required Condition condition,
  required List<PriceQuote> quotes,
  required ConditionMultipliers multipliers,
  required DateTime now,
}) {
  PriceQuote? of(PriceSource s) =>
      quotes.where((q) => q.source == s).firstOrNull;
  final scryfall = of(PriceSource.scryfall);
  final guide = of(PriceSource.cardmarketGuide);
  final cardTrader = of(PriceSource.cardtrader);

  Money? adjust(Money? nm) =>
      nm == null ? null : multipliers.apply(nm, condition);

  final trend = guide?.trend ?? scryfall?.trend;
  final low = guide?.low ?? cardTrader?.low;
  final avgRecent = guide?.avgRecent;
  final ctPrice = cardTrader?.low ?? cardTrader?.trend;

  return PriceSnapshot(
    scryfallId: scryfallId,
    foil: foil,
    condition: condition,
    low: adjust(low),
    trend: adjust(trend),
    avgRecent: adjust(avgRecent),
    marketplacePrices: {
      if (trend != null) Marketplace.cardmarket: adjust(trend)!,
      if (ctPrice != null) Marketplace.cardtrader: adjust(ctPrice)!,
    },
    quotes: quotes,
    fetchedAt: now,
  );
}
