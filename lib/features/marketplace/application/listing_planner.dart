import 'package:collection/collection.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/domain/domain.dart';
import '../../../core/utils/streams.dart';
import '../../../core/utils/text.dart';

/// Piano annunci reale (schermata Annunci, card "Pronte da vendere").
///
/// Regole (docs/ARCHITECTURE.md §4.1, stessa semantica di
/// `FakeListingPlanner`):
/// - righe = carte `toSell` (+ righe `inDeck` mostrate come escluse
///   "Esclusa · Serve ad X"); le `toKeep` non compaiono;
/// - **protezione mazzi**: per ogni nome ([cardNameKey]) le copie richieste
///   dai mazzi protetti meno quelle già `inDeck`/`toKeep` vengono trattenute
///   tra le `toSell`/`bulk`, partendo dalle righe più vecchie; riga
///   interamente trattenuta → esclusa, in parte → `reservedQuantity`;
/// - prezzo unitario = prezzo personalizzato o prezzo suggerito per la
///   strategia (`PriceService.suggestedPrice`);
/// - **lotto bulk** = righe `bulk` o con prezzo unitario sotto
///   [bulkThreshold];
/// - totale = somma delle righe non escluse; netto = per riga il netto
///   migliore tra i marketplace di `item.sellOn` (tutti se vuoto).
///
/// Si ricalcola quando cambiano inventario, requisiti/mazzi, tabella
/// commissioni o moltiplicatori di condizione.
class ReactiveListingPlanner implements ListingPlanner {
  ReactiveListingPlanner({
    required this.inventory,
    required this.prices,
    required this.decks,
    required this.fees,
    this.bulkThreshold = const Money(10),
  });

  final InventoryRepository inventory;
  final PriceService prices;
  final DeckRepository decks;
  final FeeCalculator fees;
  final Money bulkThreshold;

  static const InventoryFilter _filter = InventoryFilter(
    statuses: {
      ItemStatus.toSell,
      ItemStatus.bulk,
      ItemStatus.inDeck,
      ItemStatus.toKeep,
    },
  );

  @override
  Stream<SellPlan> watchPlan(PricingStrategy strategy) =>
      combineLatestList<Object>([
        inventory.watchItems(_filter),
        decks.watchProtectedRequirements(),
        decks.watchDecks(),
        fees.watchTable(),
        prices.watchConditionMultipliers(),
      ]).asyncMap(
        (v) => build(
          items: v[0] as List<InventoryItem>,
          requirements: v[1] as Map<String, DeckRequirement>,
          deckList: v[2] as List<Deck>,
          table: v[3] as FeeTable,
          strategy: strategy,
        ),
      );

  /// Calcolo del piano (puro rispetto agli input, salvo i prezzi).
  Future<SellPlan> build({
    required List<InventoryItem> items,
    required Map<String, DeckRequirement> requirements,
    required List<Deck> deckList,
    required FeeTable table,
    required PricingStrategy strategy,
  }) async {
    final relevant = items
        .where(
          (i) =>
              i.status == ItemStatus.toSell ||
              i.status == ItemStatus.bulk ||
              i.status == ItemStatus.inDeck,
        )
        .toList();
    final deckNames = {for (final d in deckList) d.id: d.name};
    final stillNeeded = _stillNeeded(items, requirements);
    final snapshots = await prices.snapshotsForItems(relevant);

    // Le righe più vecchie trattengono per prime le copie dei mazzi.
    final oldestFirst = [...relevant]
      ..sort((a, b) {
        final c = a.addedAt.compareTo(b.addedAt);
        return c != 0 ? c : a.id.compareTo(b.id);
      });
    final built = <int, SellPlanLine>{};
    for (final item in oldestFirst) {
      final key = cardNameKey(item.cardPrint.oracleName);
      final unit = await _unitPrice(item, snapshots[item.id], strategy);
      if (item.status == ItemStatus.inDeck) {
        final deck =
            deckNames[item.deckId] ??
            requirements[key]?.deckNames.firstOrNull ??
            '';
        built[item.id] = SellPlanLine(
          item: item,
          unitPrice: unit,
          sellableQuantity: 0,
          reservedQuantity: item.quantity,
          reservedForDecks: [if (deck.isNotEmpty) deck],
          customPrice: item.askingPrice != null,
          excludedForDeck: deck,
        );
        continue;
      }
      final needed = stillNeeded[key] ?? 0;
      final reserved = needed.clamp(0, item.quantity);
      if (reserved > 0) stillNeeded[key] = needed - reserved;
      final sellable = item.quantity - reserved;
      final reservedFor = reserved > 0
          ? requirements[key]?.deckNames ?? const <String>[]
          : const <String>[];
      built[item.id] = SellPlanLine(
        item: item,
        unitPrice: unit,
        sellableQuantity: sellable,
        reservedQuantity: reserved,
        reservedForDecks: reservedFor,
        customPrice: item.askingPrice != null,
        excludedForDeck: sellable == 0 ? reservedFor.firstOrNull : null,
      );
    }

    final lines = <SellPlanLine>[];
    final bulk = <SellPlanLine>[];
    var total = Money.zero;
    var net = Money.zero;
    // Ordine dell'inventario (addedAt decrescente).
    for (final item in relevant) {
      final line = built[item.id]!;
      final isBulk =
          item.status == ItemStatus.bulk ||
          (item.status != ItemStatus.inDeck && line.unitPrice < bulkThreshold);
      (isBulk ? bulk : lines).add(line);
      if (line.excluded) continue;
      total += line.total;
      net += bestNet(table, item.sellOn, line.total);
    }
    return SellPlan(
      strategy: strategy,
      lines: lines,
      bulkLines: bulk,
      bulkThreshold: bulkThreshold,
      total: total,
      estimatedNet: net,
    );
  }

  /// Netto migliore tra i marketplace abilitati (tutti se [sellOn] è
  /// vuoto).
  Money bestNet(FeeTable table, Set<Marketplace> sellOn, Money gross) {
    final markets = sellOn.isEmpty ? Marketplace.values : sellOn;
    return markets
        .map((m) => fees.estimate(table, m, gross).net)
        .reduce((a, b) => a.max(b));
  }

  /// Copie ancora da trattenere per nome: richieste − già `inDeck`/`toKeep`.
  static Map<String, int> _stillNeeded(
    List<InventoryItem> items,
    Map<String, DeckRequirement> requirements,
  ) {
    final covered = <String, int>{};
    for (final i in items) {
      if (i.status != ItemStatus.inDeck && i.status != ItemStatus.toKeep) {
        continue;
      }
      final k = cardNameKey(i.cardPrint.oracleName);
      covered[k] = (covered[k] ?? 0) + i.quantity;
    }
    return {
      for (final e in requirements.entries)
        e.key: (e.value.quantity - (covered[e.key] ?? 0)).clamp(0, 1 << 30),
    };
  }

  Future<Money> _unitPrice(
    InventoryItem item,
    PriceSnapshot? snapshot,
    PricingStrategy strategy,
  ) async {
    final custom = item.askingPrice;
    if (custom != null) return custom;
    final snap =
        snapshot ??
        await prices.snapshot(
          item.cardPrint,
          foil: item.foil,
          condition: item.condition,
        );
    return await prices.suggestedPrice(snap, strategy) ?? Money.zero;
  }
}
