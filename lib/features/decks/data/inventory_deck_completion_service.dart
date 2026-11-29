import 'dart:async';

import '../../../core/contracts/contracts.dart';
import '../../../core/domain/domain.dart';
import '../../../core/utils/streams.dart';
import '../../../core/utils/text.dart';

/// [DeckCompletionService] reale.
///
/// - Possesso: copie possedute ([ItemStatus.owned]) per [cardNameKey] del
///   nome oracle, **a prescindere dalla stampa**, fino alle copie richieste
///   (sezioni commander + mainboard).
/// - Mancanti: stampa indicata nella lista (id Scryfall o set + numero),
///   altrimenti quella risolta dal catalogo per nome.
/// - Costo: per ogni marketplace `PriceSnapshot.priceOn(m)` (NM, non foil,
///   con ripiego sul prezzo di riferimento) × copie mancanti.
/// - Reattivo a lista del mazzo, inventario e moltiplicatori di condizione
///   (l'unico segnale di cambio prezzi esposto da [PriceService]).
class InventoryDeckCompletionService implements DeckCompletionService {
  InventoryDeckCompletionService({
    required this.decks,
    required this.inventory,
    required this.catalog,
    required this.prices,
  });

  final DeckRepository decks;
  final InventoryRepository inventory;
  final CatalogRepository catalog;
  final PriceService prices;

  /// Stampe già risolte (chiave: id Scryfall, `set|numero` o nome).
  final Map<String, CardPrint?> _printCache = {};

  @override
  Stream<DeckCompletion> watchDeckCompletion(int deckId) =>
      combineLatestList<Object>([
        decks.watchEntries(deckId),
        inventory.watchItems(),
        prices.watchConditionMultipliers(),
      ]).asyncMap((v) async {
        final entries = v[0] as List<DeckEntry>;
        final items = v[1] as List<InventoryItem>;
        final c = await _compute([
          for (final e in entries)
            DeckEntryDraft(
              cardName: e.cardName,
              quantity: e.quantity,
              section: e.section,
              scryfallId: e.scryfallId,
              setCode: e.setCode,
              collectorNumber: e.collectorNumber,
              foil: e.foil,
            ),
        ], items);
        return c.copyWith(deckId: deckId);
      });

  @override
  Future<DeckCompletion> completionFor(List<DeckEntryDraft> entries) async =>
      _compute(entries, await inventory.getItems());

  Future<DeckCompletion> _compute(
    List<DeckEntryDraft> entries,
    List<InventoryItem> items,
  ) async {
    final owned = <String, int>{};
    final listed = <String, int>{};
    for (final i in items.where((i) => ItemStatus.owned.contains(i.status))) {
      final k = cardNameKey(i.cardPrint.oracleName);
      owned[k] = (owned[k] ?? 0) + i.quantity;
      if (i.status == ItemStatus.toSell) {
        listed[k] = (listed[k] ?? 0) + i.quantity;
      }
    }

    final required = <String, int>{};
    final firstEntry = <String, DeckEntryDraft>{};
    for (final e in entries.where(
      (e) =>
          e.section == DeckSection.commander ||
          e.section == DeckSection.mainboard,
    )) {
      final k = cardNameKey(e.cardName);
      required[k] = (required[k] ?? 0) + e.quantity;
      firstEntry.putIfAbsent(k, () => e);
    }

    var ownedCount = 0;
    var ownedButListed = 0;
    final lacking = <String, int>{};
    for (final MapEntry(key: k, value: need) in required.entries) {
      final have = (owned[k] ?? 0).clamp(0, need);
      ownedCount += have;
      ownedButListed += (listed[k] ?? 0).clamp(0, have);
      if (need > have) lacking[k] = need - have;
    }

    final prints = await _printsFor([
      for (final k in lacking.keys) firstEntry[k]!,
    ]);
    final missing = <MissingCard>[];
    final cost = <Marketplace, Money>{};
    for (final MapEntry(key: k, value: qty) in lacking.entries) {
      final e = firstEntry[k]!;
      final p = prints[k];
      final unit = <Marketplace, Money>{};
      if (p != null) {
        final snap = await prices.snapshot(p);
        for (final m in Marketplace.values) {
          final price = snap.priceOn(m);
          if (price != null) unit[m] = price;
        }
      }
      for (final MapEntry(key: m, value: price) in unit.entries) {
        cost[m] = (cost[m] ?? Money.zero) + price * qty;
      }
      missing.add(
        MissingCard(
          cardName: p?.oracleName ?? e.cardName,
          quantity: qty,
          cardPrint: p,
          unitPrice: unit,
        ),
      );
    }
    missing.sort((a, b) {
      final byPrice = _maxPrice(b).compareTo(_maxPrice(a));
      return byPrice != 0 ? byPrice : a.cardName.compareTo(b.cardName);
    });

    return DeckCompletion(
      requiredCount: required.values.fold(0, (s, q) => s + q),
      ownedCount: ownedCount,
      missing: missing,
      costByMarketplace: cost,
      ownedButListed: ownedButListed,
    );
  }

  static Money _maxPrice(MissingCard m) =>
      m.unitPrice.values.fold(Money.zero, (a, b) => a >= b ? a : b);

  /// Stampa per ogni voce (chiave [cardNameKey]): id Scryfall indicato,
  /// poi set + numero, poi risoluzione per nome in un'unica chiamata.
  Future<Map<String, CardPrint>> _printsFor(List<DeckEntryDraft> list) async {
    final out = <String, CardPrint>{};
    final byName = <String, String>{};
    for (final e in list) {
      final k = cardNameKey(e.cardName);
      CardPrint? p;
      if (e.scryfallId != null) {
        p = await _cached(
          'id:${e.scryfallId}',
          () => catalog.printById(e.scryfallId!),
        );
      } else if (e.setCode != null && e.collectorNumber != null) {
        p = await _cached(
          'sn:${e.setCode}|${e.collectorNumber}',
          () => catalog.printBySetAndNumber(e.setCode!, e.collectorNumber!),
        );
      }
      // La stampa indicata deve essere della stessa carta.
      if (p != null && cardNameKey(p.oracleName) == k) {
        out[k] = p;
      } else if (_printCache.containsKey('name:$k')) {
        final cached = _printCache['name:$k'];
        if (cached != null) out[k] = cached;
      } else {
        byName[k] = e.cardName;
      }
    }
    if (byName.isNotEmpty) {
      final resolved = await catalog.resolveNames(byName.values);
      for (final MapEntry(key: k, value: name) in byName.entries) {
        final p = resolved[name];
        // I nomi non trovati non si memorizzano: l'indice può aggiornarsi.
        if (p != null) out[k] = _printCache['name:$k'] = p;
      }
    }
    return out;
  }

  Future<CardPrint?> _cached(
    String key,
    Future<CardPrint?> Function() load,
  ) async {
    if (_printCache.containsKey(key)) return _printCache[key];
    final p = await load();
    _printCache[key] = p;
    return p;
  }
}
