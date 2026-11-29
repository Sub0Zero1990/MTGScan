import 'package:collection/collection.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/domain/domain.dart';
import '../../../core/utils/text.dart';
import 'stream_first.dart';

/// Esito di un polling ordini.
class OrderSyncResult {
  const OrderSyncResult({
    required this.ordersRead,
    required this.newSales,
    this.connected = true,
  });

  static const OrderSyncResult notConnected = OrderSyncResult(
    ordersRead: 0,
    newSales: [],
    connected: false,
  );

  final int ordersRead;
  final List<SaleEvent> newSales;
  final bool connected;
}

/// Polling degli ordini CardTrader → vendite (docs/ARCHITECTURE.md §4.2).
///
/// Per ogni riga d'ordine nuova (chiave d'idempotenza: marketplace + id
/// ordine + nome carta, già presente in `sale_events` = saltata):
/// 1. trova la riga d'inventario: annuncio con `externalId` = id del product
///    venduto, altrimenti una riga `toSell`/`bulk` della stessa stampa
///    (`scryfallId`) o dello stesso nome;
/// 2. la segna venduta: tutta (`setStatus(sold)`) o in parte
///    (`adjustQuantity(-n)` + `addItem(sold)`);
/// 3. aggiorna l'annuncio (`sold`, oppure quantità ridotta se venduto in
///    parte);
/// 4. registra la vendita: se la carta era in vendita anche su Cardmarket
///    la vendita resta "da risolvere" e la Home mostra il to-do
///    "venduta su CardTrader → rimuovila da Cardmarket" (`SalesTodoSource`).
class OrderSyncService {
  OrderSyncService({
    required this.client,
    required this.inventory,
    required this.listings,
    required this.sales,
    required this.settings,
    DateTime Function()? clock,
    this.initialLookback = const Duration(days: 7),
    this.overlap = const Duration(hours: 1),
  }) : _clock = clock ?? DateTime.now;

  final CardTraderClient client;
  final InventoryRepository inventory;
  final ListingRepository listings;
  final SalesRepository sales;
  final SettingsStore settings;
  final DateTime Function() _clock;

  /// Finestra del primo polling (nessun `lastOrdersPoll` salvato).
  final Duration initialLookback;

  /// Sovrapposizione con il polling precedente (ordini registrati in
  /// ritardo); i duplicati sono scartati dalla chiave d'idempotenza.
  final Duration overlap;

  Future<void>? _running;

  /// Esegue un polling (le chiamate concorrenti attendono quello in corso).
  Future<OrderSyncResult> poll() async {
    final running = _running;
    if (running != null) {
      await running;
    }
    final future = _poll();
    _running = future.then((_) {}, onError: (_) {});
    try {
      return await future;
    } finally {
      _running = null;
    }
  }

  Future<OrderSyncResult> _poll() async {
    if (!await client.isConnected()) return OrderSyncResult.notConnected;
    final startedAt = _clock();
    final last = DateTime.tryParse(
      await settings.getString(SettingsKeys.lastOrdersPoll) ?? '',
    );
    final since = last == null
        ? startedAt.subtract(initialLookback)
        : last.subtract(overlap);
    final orders = await client.ordersSince(since);

    final known = {
      for (final s in await firstValue(sales.watchSales()))
        if (s.externalOrderId != null)
          _key(s.marketplace, s.externalOrderId!, s.cardName),
    };
    final newSales = <SaleEvent>[];
    for (final order in orders) {
      final byName = groupBy(order.lines, (OrderLine l) => l.cardName);
      for (final entry in byName.entries) {
        final key = _key(order.marketplace, order.externalId, entry.key);
        if (!known.add(key)) continue;
        newSales.add(await _recordLines(order, entry.key, entry.value));
      }
    }
    await settings.setString(
      SettingsKeys.lastOrdersPoll,
      startedAt.toUtc().toIso8601String(),
    );
    return OrderSyncResult(ordersRead: orders.length, newSales: newSales);
  }

  static String _key(Marketplace m, String orderId, String cardName) =>
      '${m.name}|$orderId|$cardName';

  Future<SaleEvent> _recordLines(
    MarketplaceOrder order,
    String cardName,
    List<OrderLine> lines,
  ) async {
    InventoryItem? soldRow;
    InventoryItem? source;
    var quantity = 0;
    for (final line in lines) {
      quantity += line.quantity;
      final outcome = await _markSold(order.marketplace, line);
      soldRow ??= outcome.soldRow;
      source ??= outcome.source;
    }
    final unitPrice = lines.map((l) => l.unitPrice).nonNulls.firstOrNull;
    final otherOnSale =
        source != null && await _onOtherMarketplace(source, order.marketplace);
    return sales.recordSale(
      SaleEvent(
        id: 0,
        marketplace: order.marketplace,
        externalOrderId: order.externalId,
        inventoryItemId: soldRow?.id,
        cardName: cardName,
        quantity: quantity,
        unitPrice: unitPrice,
        soldAt: order.createdAt,
        // Nessun to-do se la copia non era in vendita sull'altro sito.
        resolved: source != null && !otherOnSale,
      ),
    );
  }

  Future<bool> _onOtherMarketplace(
    InventoryItem item,
    Marketplace soldOn,
  ) async {
    final other = Marketplace.values.firstWhere((m) => m != soldOn);
    if (item.sellOn.contains(other)) return true;
    final itemListings = await listings.listingsForItem(item.id);
    return itemListings.any(
      (l) => l.marketplace == other && l.status == ListingStatus.published,
    );
  }

  Future<({InventoryItem? soldRow, InventoryItem? source})> _markSold(
    Marketplace marketplace,
    OrderLine line,
  ) async {
    final listing = await _listingFor(marketplace, line);
    var item = listing == null
        ? null
        : await inventory.getItem(listing.inventoryItemId);
    if (item == null || item.status == ItemStatus.sold) {
      item = await _fallbackItem(line);
    }
    InventoryItem? soldRow;
    if (item != null) {
      final q = line.quantity.clamp(1, item.quantity);
      if (q >= item.quantity) {
        soldRow = await inventory.setStatus(item.id, ItemStatus.sold);
      } else {
        await inventory.adjustQuantity(item.id, -q);
        soldRow = await inventory.addItem(
          InventoryItemDraft(
            cardPrint: item.cardPrint,
            language: item.language,
            foil: item.foil,
            condition: item.condition,
            locationId: item.location?.id,
            page: item.page,
            quantity: q,
            status: ItemStatus.sold,
            askingPrice: line.unitPrice ?? item.askingPrice,
            sellOn: item.sellOn,
            notes: item.notes,
          ),
        );
      }
    }
    if (listing != null) {
      final q = line.quantity;
      if (listing.quantity <= q) {
        await listings.updateStatus(listing.id, ListingStatus.sold);
      } else {
        await listings.saveListing(
          listing.copyWith(quantity: listing.quantity - q, updatedAt: _clock()),
        );
      }
    }
    return (soldRow: soldRow, source: item);
  }

  Future<Listing?> _listingFor(Marketplace marketplace, OrderLine line) async {
    final productId = line.externalProductId;
    if (productId == null) return null;
    final all = await firstValue(listings.watchListings());
    return all.firstWhereOrNull(
      (l) =>
          l.marketplace == marketplace &&
          l.externalId == productId &&
          l.status == ListingStatus.published,
    );
  }

  /// Riga in vendita della stessa stampa o, in mancanza, dello stesso nome
  /// (prima le `toSell`, poi le `bulk`; a parità la più vecchia).
  Future<InventoryItem?> _fallbackItem(OrderLine line) async {
    final candidates = await inventory.getItems(
      const InventoryFilter(statuses: {ItemStatus.toSell, ItemStatus.bulk}),
    );
    int rank(InventoryItem i) => i.status == ItemStatus.toSell ? 0 : 1;
    final sorted = [...candidates]
      ..sort((a, b) {
        final r = rank(a).compareTo(rank(b));
        return r != 0 ? r : a.addedAt.compareTo(b.addedAt);
      });
    final scryfallId = line.scryfallId;
    if (scryfallId != null) {
      final byPrint = sorted.firstWhereOrNull(
        (i) => i.cardPrint.scryfallId == scryfallId,
      );
      if (byPrint != null) return byPrint;
    }
    final key = cardNameKey(line.cardName);
    return sorted.firstWhereOrNull(
      (i) => cardNameKey(i.cardPrint.oracleName) == key,
    );
  }
}
