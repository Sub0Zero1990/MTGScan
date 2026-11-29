import 'dart:async';
import 'dart:convert';

import 'package:collection/collection.dart';

import '../contracts/contracts.dart';
import '../domain/domain.dart';
import '../utils/streams.dart';
import '../utils/text.dart';
import 'demo_data.dart';

/// Client CardTrader finto: nessuna rete. Token valido = qualsiasi stringa
/// non vuota.
class FakeCardTraderClient implements CardTraderClient {
  FakeCardTraderClient({this.connected = true, List<MarketplaceOrder>? orders})
    : _orders =
          orders ??
          [
            MarketplaceOrder(
              externalId: 'demo-order-1',
              marketplace: Marketplace.cardtrader,
              createdAt: DemoData.now.subtract(const Duration(hours: 2)),
              lines: [
                OrderLine(
                  cardName: 'Sol Ring',
                  scryfallId: DemoData.solRing.scryfallId,
                  externalProductId: 'demo-product-1',
                  unitPrice: const Money(150),
                ),
              ],
            ),
          ];

  /// Stato di collegamento (modificabile nei test).
  bool connected;
  final List<MarketplaceOrder> _orders;
  int _nextProduct = 1000;

  static const CardTraderAccount demoAccount = CardTraderAccount(
    id: 1,
    username: 'demo',
  );

  @override
  Future<bool> isConnected() async => connected;

  @override
  Future<CardTraderAccount> connect(String token) async {
    if (token.trim().isEmpty) throw ArgumentError('Token vuoto');
    connected = true;
    return demoAccount;
  }

  @override
  Future<void> disconnect() async => connected = false;

  @override
  Future<CardTraderAccount> info() async {
    if (!connected) throw StateError('CardTrader non collegato');
    return demoAccount;
  }

  @override
  Future<PriceQuote?> marketQuote(
    CardPrint card, {
    bool foil = false,
    Condition condition = Condition.nearMint,
  }) async {
    final base = card.scryfallPrice(foil: foil);
    if (base == null) return null;
    return PriceQuote(
      source: PriceSource.cardtrader,
      scryfallId: card.scryfallId,
      foil: foil,
      low: base.applyBasisPoints(9500),
      trend: base.applyBasisPoints(10400),
      fetchedAt: DateTime.now(),
    );
  }

  static Map<String, Object?> _payload(ListingRequest r) => {
    'blueprint_id': null,
    'scryfall_id': r.cardPrint.scryfallId,
    'price': r.price.cents / 100,
    'quantity': r.quantity,
    'properties': {
      'condition': r.condition.cardTraderName,
      'mtg_language': r.language.cardTraderCode,
      'mtg_foil': r.foil,
    },
  };

  @override
  Future<ListingPreview> previewListings(List<ListingRequest> requests) async =>
      ListingPreview(
        marketplace: Marketplace.cardtrader,
        requests: requests,
        payload: const JsonEncoder.withIndent('  ')
            .convert({'products': requests.map(_payload).toList()}),
      );

  @override
  Future<List<ListingResult>> publishListings(
    List<ListingRequest> requests,
  ) async => [
    for (final r in requests)
      ListingResult(
        request: r,
        success: true,
        externalId: 'demo-product-${_nextProduct++}',
      ),
  ];

  @override
  Future<List<MarketplaceOrder>> ordersSince(DateTime since) async =>
      _orders.where((o) => o.createdAt.isAfter(since)).toList();
}

/// Export CSV minimale (WP-E definisce il formato reale in docs/).
class FakeCardmarketExporter implements CardmarketExporter {
  @override
  ExportFile exportStock(List<ListingRequest> requests) {
    final buf = StringBuffer(
      'idProduct;name;expansion;number;language;condition;foil;quantity;price\n',
    );
    for (final r in requests) {
      buf.writeln(
        [
          r.cardPrint.cardmarketId ?? '',
          r.cardPrint.oracleName,
          r.cardPrint.setName,
          r.cardPrint.collectorNumber,
          r.language.cardmarketId,
          r.condition.code,
          r.foil ? 'X' : '',
          r.quantity,
          r.price.format(symbol: false),
        ].join(';'),
      );
    }
    return ExportFile(
      fileName: 'cardmarket-stock.csv',
      mimeType: 'text/csv',
      content: buf.toString(),
      rowCount: requests.length,
    );
  }
}

/// Piano annunci finto, composto dalle altre interfacce.
///
/// - righe = carte `toSell` (+ righe `inDeck` mostrate come escluse);
/// - protezione mazzi: le copie richieste e non coperte da copie
///   `inDeck`/`toKeep` vengono tolte dalle `toSell`/`bulk`;
/// - bulk = stato `bulk` o prezzo unitario sotto [bulkThreshold];
/// - netto = miglior netto tra i marketplace abilitati della riga.
///
/// Reattivo come dovrà esserlo il reale: si ricalcola quando cambiano
/// inventario, requisiti dei mazzi, tabella commissioni o moltiplicatori.
class FakeListingPlanner implements ListingPlanner {
  FakeListingPlanner({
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

  @override
  Stream<SellPlan> watchPlan(PricingStrategy strategy) =>
      combineLatestList<Object>([
        inventory.watchItems(
          const InventoryFilter(
            statuses: {
              ItemStatus.toSell,
              ItemStatus.bulk,
              ItemStatus.inDeck,
              ItemStatus.toKeep,
            },
          ),
        ),
        decks.watchProtectedRequirements(),
        decks.watchDecks(),
        fees.watchTable(),
        prices.watchConditionMultipliers(),
      ]).asyncMap(
        (v) => _build(
          v[0] as List<InventoryItem>,
          v[1] as Map<String, DeckRequirement>,
          v[2] as List<Deck>,
          v[3] as FeeTable,
          strategy,
        ),
      );

  Future<SellPlan> _build(
    List<InventoryItem> items,
    Map<String, DeckRequirement> requirements,
    List<Deck> deckList,
    FeeTable table,
    PricingStrategy strategy,
  ) async {
    final deckNames = {for (final d in deckList) d.id: d.name};

    // Copie già "coperte" da righe inDeck/toKeep, per nome.
    final covered = <String, int>{};
    for (final i in items.where(
      (i) => i.status == ItemStatus.inDeck || i.status == ItemStatus.toKeep,
    )) {
      final k = cardNameKey(i.cardPrint.oracleName);
      covered[k] = (covered[k] ?? 0) + i.quantity;
    }
    final stillNeeded = <String, int>{
      for (final e in requirements.entries)
        e.key: (e.value.quantity - (covered[e.key] ?? 0)).clamp(0, 1 << 30),
    };

    final lines = <SellPlanLine>[];
    final bulk = <SellPlanLine>[];
    var total = Money.zero;
    var net = Money.zero;
    // Ordine stabile: prima le righe aggiunte da più tempo trattengono le
    // copie per i mazzi.
    final ordered = [...items]..sort((a, b) => a.addedAt.compareTo(b.addedAt));
    final built = <int, SellPlanLine>{};
    for (final item in ordered) {
      final key = cardNameKey(item.cardPrint.oracleName);
      final snapshot = await prices.snapshot(
        item.cardPrint,
        foil: item.foil,
        condition: item.condition,
      );
      final unit =
          item.askingPrice ??
          await prices.suggestedPrice(snapshot, strategy) ??
          Money.zero;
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
          excludedForDeck: deck,
        );
        continue;
      }
      if (item.status == ItemStatus.toKeep) continue;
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
    // Output nell'ordine dell'inventario (addedAt decrescente).
    for (final item in items) {
      final line = built[item.id];
      if (line == null) continue;
      if (item.status != ItemStatus.inDeck &&
          (item.status == ItemStatus.bulk || line.unitPrice < bulkThreshold)) {
        bulk.add(line);
      } else {
        lines.add(line);
      }
      if (!line.excluded) {
        total += line.total;
        final markets = item.sellOn.isEmpty ? Marketplace.values : item.sellOn;
        net += markets
            .map((m) => fees.estimate(table, m, line.total).net)
            .reduce((a, b) => a.max(b));
      }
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
}

/// Annunci in memoria.
class FakeListingRepository implements ListingRepository {
  FakeListingRepository({List<Listing>? listings})
    : _listings = ValueStore(List.of(listings ?? const <Listing>[])) {
    _nextId = _listings.value.fold(0, (m, l) => l.id > m ? l.id : m) + 1;
  }

  final ValueStore<List<Listing>> _listings;
  late int _nextId;

  @override
  Stream<List<Listing>> watchListings({ListingStatus? status}) =>
      _listings.watch().map(
        (all) =>
            all.where((l) => status == null || l.status == status).toList(),
      );

  @override
  Future<List<Listing>> listingsForItem(int inventoryItemId) async => _listings
      .value
      .where((l) => l.inventoryItemId == inventoryItemId)
      .toList();

  @override
  Future<Listing> saveListing(Listing listing) async {
    final saved = listing.id == 0 ? listing.copyWith(id: _nextId++) : listing;
    final exists = _listings.value.any((l) => l.id == saved.id);
    _listings.value = exists
        ? [for (final l in _listings.value) l.id == saved.id ? saved : l]
        : [..._listings.value, saved];
    return saved;
  }

  @override
  Future<void> updateStatus(
    int listingId,
    ListingStatus status, {
    String? errorMessage,
  }) async {
    _listings.value = [
      for (final l in _listings.value)
        l.id == listingId
            ? l.copyWith(
                status: status,
                errorMessage: errorMessage,
                updatedAt: DateTime.now(),
              )
            : l,
    ];
  }
}

/// Vendite in memoria (seed: Sol Ring venduta su CardTrader).
class FakeSalesRepository implements SalesRepository {
  FakeSalesRepository({List<SaleEvent>? sales})
    : _sales = ValueStore(List.of(sales ?? DemoData.sales)) {
    _nextId = _sales.value.fold(0, (m, s) => s.id > m ? s.id : m) + 1;
  }

  final ValueStore<List<SaleEvent>> _sales;
  late int _nextId;

  @override
  Stream<List<SaleEvent>> watchSales({bool unresolvedOnly = false}) =>
      _sales.watch().map(
        (all) =>
            all.where((s) => !unresolvedOnly || !s.resolved).toList()
              ..sort((a, b) => b.soldAt.compareTo(a.soldAt)),
      );

  /// Idempotente su (`marketplace`, `externalOrderId`, `cardName`) come
  /// `DriftSalesRepository`: una vendita già registrata viene restituita.
  @override
  Future<SaleEvent> recordSale(SaleEvent sale) async {
    final orderId = sale.externalOrderId;
    if (orderId != null) {
      for (final s in _sales.value) {
        if (s.marketplace == sale.marketplace &&
            s.externalOrderId == orderId &&
            s.cardName == sale.cardName) {
          return s;
        }
      }
    }
    final saved = sale.copyWith(id: _nextId++);
    _sales.value = [..._sales.value, saved];
    return saved;
  }

  @override
  Future<void> markResolved(int saleId) async {
    _sales.value = [
      for (final s in _sales.value)
        s.id == saleId ? s.copyWith(resolved: true) : s,
    ];
  }
}
