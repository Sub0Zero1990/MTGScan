import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/marketplace/application/order_sync_service.dart';
import 'package:mtg_scanner/features/marketplace/application/stream_first.dart';

import '../../fakes/fakes.dart';
import 'cardtrader_test_utils.dart';

void main() {
  final now = DemoData.now;

  InventoryItem row(
    int id,
    CardPrint p, {
    int quantity = 1,
    Set<Marketplace> sellOn = kDefaultSellOn,
    ItemStatus status = ItemStatus.toSell,
    int minutesAgo = 0,
  }) => InventoryItem(
    id: id,
    cardPrint: p,
    language: p.lang,
    quantity: quantity,
    status: status,
    sellOn: sellOn,
    addedAt: now.subtract(Duration(minutes: minutesAgo)),
  );

  Listing listing(int id, int itemId, String productId, {int quantity = 1}) =>
      Listing(
        id: id,
        inventoryItemId: itemId,
        marketplace: Marketplace.cardtrader,
        price: const Money(3850),
        quantity: quantity,
        status: ListingStatus.published,
        externalId: productId,
        createdAt: now,
        updatedAt: now,
      );

  MarketplaceOrder order(
    String id,
    List<OrderLine> lines, {
    Duration ago = const Duration(hours: 1),
  }) => MarketplaceOrder(
    externalId: id,
    marketplace: Marketplace.cardtrader,
    createdAt: now.subtract(ago),
    lines: lines,
  );

  late FakeInventoryRepository inventory;
  late FakeListingRepository listings;
  late FakeSalesRepository sales;
  late FakeSettingsStore settings;

  OrderSyncService service(
    List<MarketplaceOrder> orders, {
    bool connected = true,
  }) => OrderSyncService(
    client: FakeCardTraderClient(connected: connected, orders: orders),
    inventory: inventory,
    listings: listings,
    sales: sales,
    settings: settings,
    clock: () => now,
  );

  setUp(() {
    inventory = FakeInventoryRepository(
      items: [
        row(1, ctRhystic),
        row(4, ctBoltIt, quantity: 3),
        row(
          5,
          DemoData.smotheringTithe,
          sellOn: const {Marketplace.cardtrader},
        ),
      ],
      clock: () => now,
    );
    listings = FakeListingRepository(
      listings: [
        listing(10, 1, '555001'),
        listing(11, 4, '555002', quantity: 3),
      ],
    );
    sales = FakeSalesRepository(sales: const []);
    settings = FakeSettingsStore();
  });

  final rhysticLine = OrderLine(
    cardName: 'Rhystic Study',
    scryfallId: ctRhystic.scryfallId,
    externalProductId: '555001',
    unitPrice: const Money(3850),
  );
  const boltLine = OrderLine(
    cardName: 'Lightning Bolt',
    externalProductId: '555002',
    unitPrice: Money(120),
  );

  test(
    'vendita intera: riga venduta, annuncio venduto, to-do Cardmarket',
    () async {
      final result = await service([
        order('733001', [rhysticLine]),
      ]).poll();

      expect(result.ordersRead, 1);
      expect(result.newSales, hasLength(1));
      final sold = inventory.items.singleWhere((i) => i.id == 1);
      expect(sold.status, ItemStatus.sold);
      final l = (await listings.listingsForItem(1)).single;
      expect(l.status, ListingStatus.sold);

      final sale = (await firstValue(sales.watchSales())).single;
      expect(sale.marketplace, Marketplace.cardtrader);
      expect(sale.externalOrderId, '733001');
      expect(sale.inventoryItemId, 1);
      expect(sale.unitPrice, const Money(3850));
      expect(sale.soldAt, now.subtract(const Duration(hours: 1)));
      expect(sale.resolved, isFalse);

      // Il to-do "venduta su CardTrader → rimuovila da Cardmarket" della Home.
      final todos = await firstValue(SalesTodoSource(sales).watch());
      expect(todos.single.title, 'Rhystic Study venduta su CardTrader');
      expect(todos.single.subtitle, 'Rimuovila da Cardmarket');
      expect(todos.single.kind, TodoKind.removeListing);

      expect(
        await settings.getString(SettingsKeys.lastOrdersPoll),
        now.toUtc().toIso8601String(),
      );
    },
  );

  test('vendita parziale: 1 copia su 3, annuncio ridotto', () async {
    await service([
      order('733001', [boltLine]),
    ]).poll();
    final bolts = inventory.items
        .where((i) => i.cardPrint.scryfallId == ctBoltIt.scryfallId)
        .toList();
    expect(
      {for (final b in bolts) b.status: b.quantity},
      {ItemStatus.toSell: 2, ItemStatus.sold: 1},
    );
    final sold = bolts.singleWhere((b) => b.status == ItemStatus.sold);
    expect(sold.askingPrice, const Money(120));
    final l = (await listings.listingsForItem(4)).single;
    expect(l.status, ListingStatus.published);
    expect(l.quantity, 2);
    final sale = (await firstValue(sales.watchSales())).single;
    expect(sale.inventoryItemId, sold.id);
  });

  test('polling ripetuto: nessuna vendita né modifica doppia', () async {
    final orders = [
      order('733001', [rhysticLine, boltLine]),
    ];
    await service(orders).poll();
    final itemsAfterFirst = inventory.items;
    final second = await service(orders).poll();
    expect(second.newSales, isEmpty);
    expect(inventory.items, itemsAfterFirst);
    expect(await firstValue(sales.watchSales()), hasLength(2));
  });

  test('stessa carta su più righe dello stesso ordine: una vendita', () async {
    await service([
      order('733005', [boltLine, boltLine]),
    ]).poll();
    final sale = (await firstValue(sales.watchSales())).single;
    expect(sale.quantity, 2);
    final bolts = inventory.items.where(
      (i) => i.cardPrint.scryfallId == ctBoltIt.scryfallId,
    );
    expect(
      {for (final b in bolts) b.status: b.quantity},
      {ItemStatus.toSell: 1, ItemStatus.sold: 2},
    );
    expect((await listings.listingsForItem(4)).single.quantity, 1);
  });

  test('senza annuncio: abbinamento per stampa o nome', () async {
    await service([
      order('800', const [
        OrderLine(cardName: 'Smothering Tithe', externalProductId: '999'),
      ]),
    ]).poll();
    expect(
      inventory.items.singleWhere((i) => i.id == 5).status,
      ItemStatus.sold,
    );
    // Solo su CardTrader: nessun to-do da risolvere.
    final sale = (await firstValue(sales.watchSales())).single;
    expect(sale.resolved, isTrue);
    expect(await firstValue(SalesTodoSource(sales).watch()), isEmpty);
  });

  test('carta sconosciuta: vendita registrata, inventario intatto', () async {
    final before = inventory.items;
    await service([
      order('801', const [OrderLine(cardName: 'Black Lotus')]),
    ]).poll();
    expect(inventory.items, before);
    final sale = (await firstValue(sales.watchSales())).single;
    expect(sale.inventoryItemId, isNull);
    expect(sale.resolved, isFalse);
  });

  test('finestra: primo polling 7 giorni, poi dall\'ultimo (−1 h)', () async {
    final old = order('1', [rhysticLine], ago: const Duration(days: 8));
    final recent = order('2', [boltLine], ago: const Duration(days: 6));
    final first = await service([old, recent]).poll();
    expect(first.ordersRead, 1);

    await settings.setString(
      SettingsKeys.lastOrdersPoll,
      now.subtract(const Duration(minutes: 30)).toUtc().toIso8601String(),
    );
    final lateOrder = order('3', [
      rhysticLine,
    ], ago: const Duration(minutes: 80));
    final second = await service([old, recent, lateOrder]).poll();
    expect(second.ordersRead, 1);
    expect(second.newSales.single.externalOrderId, '3');
  });

  test('non collegato: nessuna chiamata e nessun aggiornamento', () async {
    final result = await service([
      order('733001', [rhysticLine]),
    ], connected: false).poll();
    expect(result.connected, isFalse);
    expect(await settings.getString(SettingsKeys.lastOrdersPoll), isNull);
    expect(await firstValue(sales.watchSales()), isEmpty);
  });

  test('vendita già registrata a mano (es. dal seed demo): saltata', () async {
    sales = FakeSalesRepository(
      sales: [
        SaleEvent(
          id: 1,
          marketplace: Marketplace.cardtrader,
          externalOrderId: '733001',
          cardName: 'Rhystic Study',
          soldAt: now,
        ),
      ],
    );
    final result = await service([
      order('733001', [rhysticLine]),
    ]).poll();
    expect(result.newSales, isEmpty);
    expect(
      inventory.items.singleWhere((i) => i.id == 1).status,
      ItemStatus.toSell,
    );
  });

  group('revisione: niente copie sbagliate o vendute due volte', () {
    test(
      'polling concorrenti: lo stesso ordine elaborato una sola volta',
      () async {
        final client = _LateOrdersClient([
          order('733001', [boltLine]),
        ]);
        final s = OrderSyncService(
          client: client,
          inventory: inventory,
          listings: listings,
          sales: sales,
          settings: settings,
          clock: () => now,
        );
        // Il primo polling non vede ancora l'ordine; il secondo e il terzo,
        // in coda, lo vedono entrambi.
        await Future.wait([s.poll(), s.poll(), s.poll()]);
        final bolts = inventory.items.where(
          (i) => i.cardPrint.scryfallId == ctBoltIt.scryfallId,
        );
        expect(
          {for (final b in bolts) b.status: b.quantity},
          {ItemStatus.toSell: 2, ItemStatus.sold: 1},
        );
        expect(await firstValue(sales.watchSales()), hasLength(1));
      },
    );

    test(
      'stampa diversa con lo stesso nome: nessuna copia segnata, to-do',
      () async {
        final before = inventory.items;
        await service([
          order('802', const [
            OrderLine(
              cardName: 'Lightning Bolt',
              scryfallId: 'another-print-of-bolt',
              externalProductId: '999',
            ),
          ]),
        ]).poll();
        expect(inventory.items, before);
        final sale = (await firstValue(sales.watchSales())).single;
        expect(sale.inventoryItemId, isNull);
        expect(sale.resolved, isFalse);
      },
    );

    test('solo nome ma più stampe in vendita: nessuna copia segnata', () async {
      inventory = FakeInventoryRepository(
        items: [
          row(4, ctBoltIt, quantity: 3),
          row(6, DemoData.lightningBoltIt.copyWith(scryfallId: 'bolt-2')),
        ],
        clock: () => now,
      );
      final before = inventory.items;
      await service([
        order('803', const [OrderLine(cardName: 'Lightning Bolt')]),
      ]).poll();
      expect(inventory.items, before);
    });

    test(
      'product non dell\'app: abbinato per blueprint (stampe non inglesi)',
      () async {
        final s = OrderSyncService(
          client: FakeCardTraderClient(
            orders: [
              order('804', const [
                OrderLine(
                  cardName: 'Lightning Bolt',
                  scryfallId: 'english-bolt-id',
                  blueprintId: 210187,
                  externalProductId: '999',
                ),
              ]),
            ],
          ),
          inventory: inventory,
          listings: listings,
          sales: sales,
          settings: settings,
          clock: () => now,
          blueprintOf: (scryfallId) async =>
              scryfallId == ctBoltIt.scryfallId ? 210187 : null,
        );
        await s.poll();
        final bolts = inventory.items.where(
          (i) => i.cardPrint.scryfallId == ctBoltIt.scryfallId,
        );
        expect(
          {for (final b in bolts) b.status: b.quantity},
          {ItemStatus.toSell: 2, ItemStatus.sold: 1},
        );
      },
    );
  });
}

/// Client che restituisce gli ordini solo dalla seconda lettura in poi.
class _LateOrdersClient extends FakeCardTraderClient {
  _LateOrdersClient(this._late) : super(orders: const []);

  final List<MarketplaceOrder> _late;
  int _reads = 0;

  @override
  Future<List<MarketplaceOrder>> ordersSince(DateTime since) async =>
      _reads++ == 0 ? const [] : _late;
}
