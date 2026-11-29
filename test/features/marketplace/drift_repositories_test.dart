import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/db/app_database.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/marketplace/application/stream_first.dart';
import 'package:mtg_scanner/features/marketplace/data/drift_marketplace_repositories.dart';
import 'package:mtg_scanner/features/marketplace/data/marketplace_dao.dart';

import '../../fakes/fakes.dart';

void main() {
  late AppDatabase db;
  late MarketplaceDao dao;
  late DriftListingRepository listings;
  late DriftSalesRepository sales;
  final now = DateTime.utc(2026, 11, 29, 12);

  /// Riga d'inventario reale (FK di `listings` e `sale_events`).
  Future<int> insertItem() => db
      .into(db.inventoryItems)
      .insert(
        InventoryItemsCompanion.insert(
          scryfallId: DemoData.rhysticStudy.scryfallId,
          cardName: 'Rhystic Study',
          printJson: '{}',
          language: CardLanguage.en,
          condition: Condition.nearMint,
          status: ItemStatus.toSell,
          quantity: const Value(2),
          addedAt: now,
          updatedAt: now,
        ),
      );

  setUp(() {
    db = createTestDatabase();
    dao = MarketplaceDao(db);
    listings = DriftListingRepository(dao, clock: () => now);
    sales = DriftSalesRepository(dao, clock: () => now);
  });
  tearDown(() => db.close());

  test('annunci: salva (id 0 = nuovo), aggiorna, stato e watch', () async {
    final itemId = await insertItem();
    final seen = <List<Listing>>[];
    final sub = listings.watchListings().listen(seen.add);
    addTearDown(sub.cancel);
    await pumpEventQueue();

    final saved = await listings.saveListing(
      Listing(
        id: 0,
        inventoryItemId: itemId,
        marketplace: Marketplace.cardtrader,
        price: const Money(3850),
        quantity: 2,
        status: ListingStatus.published,
        externalId: '555001',
        createdAt: now,
        updatedAt: now,
      ),
    );
    expect(saved.id, greaterThan(0));
    expect(await listings.listingsForItem(itemId), [saved]);

    final updated = await listings.saveListing(saved.copyWith(quantity: 1));
    expect((await listings.listingsForItem(itemId)).single.quantity, 1);
    expect(updated.id, saved.id);

    await listings.updateStatus(
      saved.id,
      ListingStatus.failed,
      errorMessage: 'boom',
    );
    final failed = (await listings.listingsForItem(itemId)).single;
    expect(failed.status, ListingStatus.failed);
    expect(failed.errorMessage, 'boom');
    expect(
      await firstValue(listings.watchListings(status: ListingStatus.published)),
      isEmpty,
    );
    expect(
      await listings.listingsByExternalId(Marketplace.cardtrader, '555001'),
      hasLength(1),
    );
    await pumpEventQueue();
    expect(seen.length, greaterThanOrEqualTo(3));
    expect(seen.first, isEmpty);

    await expectLater(
      listings.saveListing(saved.copyWith(id: 999)),
      throwsStateError,
    );
  });

  test('vendite: idempotenti su marketplace + ordine + carta', () async {
    final itemId = await insertItem();
    final sale = SaleEvent(
      id: 0,
      marketplace: Marketplace.cardtrader,
      externalOrderId: '733001',
      inventoryItemId: itemId,
      cardName: 'Rhystic Study',
      unitPrice: const Money(3850),
      soldAt: now,
    );
    final a = await sales.recordSale(sale);
    final b = await sales.recordSale(sale.copyWith(quantity: 5));
    expect(b, a);
    expect(a.quantity, 1);
    final other = await sales.recordSale(sale.copyWith(cardName: 'Sol Ring'));
    expect(other.id, isNot(a.id));
    // Vendite a mano (senza ordine) non vengono mai fuse.
    final manual = sale.copyWith(
      marketplace: Marketplace.cardmarket,
      externalOrderId: null,
    );
    await sales.recordSale(manual);
    await sales.recordSale(manual);
    expect(await firstValue(sales.watchSales()), hasLength(4));
    expect(
      await sales.findSale(Marketplace.cardtrader, '733001', 'Rhystic Study'),
      a,
    );
  });

  test('vendite: idempotenti anche con chiamate concorrenti', () async {
    final itemId = await insertItem();
    final sale = SaleEvent(
      id: 0,
      marketplace: Marketplace.cardtrader,
      externalOrderId: '733009',
      inventoryItemId: itemId,
      cardName: 'Rhystic Study',
      soldAt: now,
    );
    final saved = await Future.wait([
      sales.recordSale(sale),
      sales.recordSale(sale),
      sales.recordSale(sale),
    ]);
    expect(saved.map((s) => s.id).toSet(), hasLength(1));
    expect(await firstValue(sales.watchSales()), hasLength(1));
  });

  test('vendite: non risolte, ordinamento e markResolved', () async {
    final unresolved = <List<SaleEvent>>[];
    final sub = sales.watchSales(unresolvedOnly: true).listen(unresolved.add);
    addTearDown(sub.cancel);
    final old = await sales.recordSale(
      SaleEvent(
        id: 0,
        marketplace: Marketplace.cardtrader,
        externalOrderId: '1',
        cardName: 'A',
        soldAt: now.subtract(const Duration(days: 1)),
      ),
    );
    final recent = await sales.recordSale(
      SaleEvent(
        id: 0,
        marketplace: Marketplace.cardtrader,
        externalOrderId: '2',
        cardName: 'B',
        soldAt: now,
      ),
    );
    await sales.recordSale(
      SaleEvent(
        id: 0,
        marketplace: Marketplace.cardtrader,
        externalOrderId: '3',
        cardName: 'C',
        soldAt: now,
        resolved: true,
      ),
    );
    await pumpEventQueue();
    expect(unresolved.last.map((s) => s.id), [recent.id, old.id]);

    await sales.markResolved(recent.id);
    await pumpEventQueue();
    expect(unresolved.last.map((s) => s.id), [old.id]);
    final row = await dao.saleById(recent.id);
    expect(row.resolved, isTrue);
    expect(row.resolvedAt, now);
  });

  test('vendita: la riga d\'inventario eliminata lascia la vendita', () async {
    final itemId = await insertItem();
    final sale = await sales.recordSale(
      SaleEvent(
        id: 0,
        marketplace: Marketplace.cardtrader,
        externalOrderId: '9',
        inventoryItemId: itemId,
        cardName: 'Rhystic Study',
        soldAt: now,
      ),
    );
    await (db.delete(
      db.inventoryItems,
    )..where((t) => t.id.equals(itemId))).go();
    final after = (await firstValue(sales.watchSales())).single;
    expect(after.id, sale.id);
    expect(after.inventoryItemId, isNull);
  });
}
