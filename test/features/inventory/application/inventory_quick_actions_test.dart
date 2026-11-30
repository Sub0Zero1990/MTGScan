import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/db/app_database.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/inventory/application/inventory_quick_actions.dart';
import 'package:mtg_scanner/features/inventory/data/drift_inventory_repository.dart';
import 'package:mtg_scanner/features/marketplace/data/drift_marketplace_repositories.dart';
import 'package:mtg_scanner/features/marketplace/data/marketplace_dao.dart';

import '../../../fakes/fakes.dart';

void main() {
  InventoryItemDraft draft(
    CardPrint p, {
    ItemStatus status = ItemStatus.pendingConfirm,
    int quantity = 1,
    int? deckId,
    int? locationId,
    int? page,
    DateTime? addedAt,
    Money? askingPrice,
    String? notes,
  }) => InventoryItemDraft(
    cardPrint: p,
    language: p.lang,
    status: status,
    quantity: quantity,
    deckId: deckId,
    locationId: locationId,
    page: page,
    addedAt: addedAt,
    askingPrice: askingPrice,
    notes: notes,
  );

  group('con il fake', () {
    late FakeInventoryRepository inventory;
    late FakeListingRepository listings;
    late InventoryQuickActions actions;

    setUp(() {
      inventory = FakeInventoryRepository(
        items: const [],
        clock: () => DemoData.now,
      );
      listings = FakeListingRepository();
      actions = InventoryQuickActions(inventory: inventory, listings: listings);
    });

    test('conferma rapida: solo le Da confermare cambiano', () async {
      final pending = await inventory.addItem(draft(DemoData.rhysticStudy));
      final keep = await inventory.addItem(
        draft(DemoData.solRing, status: ItemStatus.toKeep, quantity: 2),
      );
      final result = await actions.setStatus(
        [pending.id, keep.id],
        ItemStatus.toSell,
        onlyPending: true,
      );
      expect(result.changes.map((c) => c.after.id), [pending.id]);
      expect(result.changedCopies, 1);
      expect(result.unchanged, 2);
      expect((await inventory.getItem(pending.id))!.status, ItemStatus.toSell);
      expect((await inventory.getItem(keep.id))!.status, ItemStatus.toKeep);
    });

    test('selezione: anche le già confermate cambiano stato; in mazzo e '
        'vendute no', () async {
      final sell = await inventory.addItem(
        draft(DemoData.rhysticStudy, status: ItemStatus.toSell),
      );
      final deck = await inventory.addItem(
        draft(DemoData.solRing, status: ItemStatus.inDeck, deckId: 1),
      );
      final sold = await inventory.addItem(
        draft(DemoData.beastWithin, status: ItemStatus.sold, quantity: 3),
      );
      final result = await actions.setStatus([
        sell.id,
        deck.id,
        sold.id,
      ], ItemStatus.toKeep);
      expect(result.changedCopies, 1);
      expect(result.skippedInDeck, 1);
      expect(result.skippedSold, 3);
      expect((await inventory.getItem(sell.id))!.status, ItemStatus.toKeep);
      final stillDeck = (await inventory.getItem(deck.id))!;
      expect(stillDeck.status, ItemStatus.inDeck);
      expect(stillDeck.deckId, 1);
      expect((await inventory.getItem(sold.id))!.status, ItemStatus.sold);
    });

    test('solo Da vendere / Da tenere', () async {
      expect(
        () => actions.setStatus([1], ItemStatus.bulk),
        throwsArgumentError,
      );
      expect(
        () => actions.setStatus([1], ItemStatus.inDeck),
        throwsArgumentError,
      );
    });

    test('righe sparite e id ripetuti vengono ignorati', () async {
      final a = await inventory.addItem(draft(DemoData.rhysticStudy));
      final result = await actions.setStatus([
        a.id,
        a.id,
        999,
      ], ItemStatus.toSell);
      expect(result.changes, hasLength(1));
    });

    test('Annulla rimette lo stato (una volta sola)', () async {
      final a = await inventory.addItem(draft(DemoData.rhysticStudy));
      final result = await actions.setStatus([a.id], ItemStatus.toSell);
      await Future.wait([
        actions.undoStatus(result),
        actions.undoStatus(result),
      ]);
      expect(inventory.items, hasLength(1));
      expect(inventory.items.single.status, ItemStatus.pendingConfirm);
      expect(inventory.items.single.quantity, 1);
    });

    test('Annulla dopo un merge: le copie assorbite restano, quelle '
        'confermate tornano da confermare', () async {
      final old = await inventory.addItem(
        draft(DemoData.rhysticStudy, status: ItemStatus.toSell, quantity: 2),
      );
      final pending = await inventory.addItem(draft(DemoData.rhysticStudy));
      final result = await actions.setStatus([pending.id], ItemStatus.toSell);
      expect(result.changes.single.after.quantity, 3);
      expect(await inventory.getItem(old.id), isNull);
      final moved = await actions.undoStatus(result);
      final byStatus = {for (final i in inventory.items) i.status: i.quantity};
      expect(byStatus, {ItemStatus.toSell: 2, ItemStatus.pendingConfirm: 1});
      // Le copie confermate tornano in una riga nuova (segnalata).
      final back = inventory.items.firstWhere(
        (i) => i.status == ItemStatus.pendingConfirm,
      );
      expect(moved, {pending.id: back.id});
    });

    test(
      'Annulla non tocca una riga cambiata di nuovo nel frattempo',
      () async {
        final a = await inventory.addItem(draft(DemoData.rhysticStudy));
        final result = await actions.setStatus([a.id], ItemStatus.toSell);
        await inventory.setStatus(a.id, ItemStatus.bulk);
        await actions.undoStatus(result);
        expect((await inventory.getItem(a.id))!.status, ItemStatus.bulk);
      },
    );

    test('Rimuovi toglie la riga intera; Annulla la rimette uguale, una '
        'volta sola, con i suoi annunci', () async {
      final item = await inventory.addItem(
        draft(
          DemoData.lightningBoltIt,
          status: ItemStatus.toSell,
          quantity: 3,
          locationId: DemoData.binder2.id,
          page: 14,
          addedAt: DemoData.now.subtract(const Duration(days: 3)),
          askingPrice: const Money(150),
          notes: 'angolo',
        ),
      );
      await listings.saveListing(
        Listing(
          id: 0,
          inventoryItemId: item.id,
          marketplace: Marketplace.cardtrader,
          price: const Money(150),
          quantity: 3,
          status: ListingStatus.published,
          externalId: 'ct-1',
          createdAt: DemoData.now,
          updatedAt: DemoData.now,
        ),
      );
      final removal = await actions.remove([item.id]);
      expect(removal.copies, 3);
      expect(inventory.items, isEmpty);

      final restored = await Future.wait([
        actions.restore(removal),
        actions.restore(removal),
      ]);
      expect(restored.expand((r) => r), hasLength(1));
      final back = inventory.items.single;
      expect(
        back.copyWith(id: item.id),
        item,
        reason: 'stessi campi, stessa data di aggiunta',
      );
      final relinked = await listings.listingsForItem(back.id);
      expect(relinked.single.externalId, 'ct-1');
      expect(relinked.single.status, ListingStatus.published);
    });

    test('Rimuovi non tocca le vendute', () async {
      final sold = await inventory.addItem(
        draft(DemoData.solRing, status: ItemStatus.sold),
      );
      final removal = await actions.remove([sold.id]);
      expect(removal.isEmpty, isTrue);
      expect(inventory.items, hasLength(1));
    });
  });

  group('con Drift (annunci in CASCADE)', () {
    late AppDatabase db;
    late DriftInventoryRepository inventory;
    late DriftListingRepository listings;
    late InventoryQuickActions actions;

    setUp(() {
      db = createTestDatabase();
      inventory = DriftInventoryRepository(db, clock: () => DemoData.now);
      listings = DriftListingRepository(
        MarketplaceDao(db),
        clock: () => DemoData.now,
      );
      actions = InventoryQuickActions(inventory: inventory, listings: listings);
    });
    tearDown(() => db.close());

    test('Rimuovi + Annulla ricollega gli annunci cancellati dal '
        'CASCADE', () async {
      final item = await inventory.addItem(
        draft(DemoData.rhysticStudy, status: ItemStatus.toSell, quantity: 2),
      );
      await listings.saveListing(
        Listing(
          id: 0,
          inventoryItemId: item.id,
          marketplace: Marketplace.cardmarket,
          price: const Money(3850),
          quantity: 2,
          createdAt: DemoData.now,
          updatedAt: DemoData.now,
        ),
      );
      final removal = await actions.remove([item.id]);
      expect(await listings.listingsForItem(item.id), isEmpty);
      final back = (await actions.restore(removal)).single;
      expect(back.quantity, 2);
      expect(back.status, ItemStatus.toSell);
      final relinked = await listings.listingsForItem(back.id);
      expect(relinked.single.price, const Money(3850));
    });

    test('conferma rapida atomica con merge e Annulla', () async {
      await inventory.addItem(
        draft(DemoData.solRing, status: ItemStatus.toKeep, quantity: 4),
      );
      final pending = await inventory.addItem(
        draft(DemoData.solRing, quantity: 2),
      );
      final result = await actions.setStatus(
        [pending.id],
        ItemStatus.toKeep,
        onlyPending: true,
      );
      expect(result.changes.single.after.quantity, 6);
      expect(await inventory.getItems(), hasLength(1));
      await actions.undoStatus(result);
      final rows = await inventory.getItems();
      expect(
        {for (final i in rows) i.status: i.quantity},
        {ItemStatus.toKeep: 4, ItemStatus.pendingConfirm: 2},
      );
    });

    Listing listing(int itemId, String externalId) => Listing(
      id: 0,
      inventoryItemId: itemId,
      marketplace: Marketplace.cardtrader,
      price: const Money(500),
      quantity: 2,
      status: ListingStatus.published,
      externalId: externalId,
      createdAt: DemoData.now,
      updatedAt: DemoData.now,
    );

    test('merge con una riga già in vendita: prezzo, marketplace, note e '
        'data della riga esistente restano; Annulla rimette le due righe '
        'com\'erano, annunci compresi', () async {
      final old = DemoData.now.subtract(const Duration(days: 30));
      final selling = await inventory.addItem(
        draft(
          DemoData.solRing,
          status: ItemStatus.toSell,
          quantity: 2,
          askingPrice: const Money(500),
          notes: 'binder rosso',
          addedAt: old,
        ).copyWith(sellOn: const {Marketplace.cardtrader}),
      );
      await listings.saveListing(listing(selling.id, 'ct-9'));
      final pending = await inventory.addItem(draft(DemoData.solRing));

      final result = await actions.setStatus(
        [pending.id],
        ItemStatus.toSell,
        onlyPending: true,
      );
      final merged = (await inventory.getItems()).single;
      expect(merged.quantity, 3);
      expect(merged.askingPrice, const Money(500));
      expect(merged.sellOn, {Marketplace.cardtrader});
      expect(merged.notes, 'binder rosso');
      expect(merged.addedAt, old);
      expect(
        (await listings.listingsForItem(merged.id)).single.externalId,
        'ct-9',
      );
      expect(result.changes.single.after, merged);

      await actions.undoStatus(result);
      final rows = await inventory.getItems();
      expect(rows, hasLength(2));
      final sell = rows.singleWhere((i) => i.status == ItemStatus.toSell);
      final back = rows.singleWhere(
        (i) => i.status == ItemStatus.pendingConfirm,
      );
      expect(
        sell.copyWith(id: selling.id),
        selling,
        reason: 'la riga in vendita torna uguale (solo l\'id cambia)',
      );
      expect(back.copyWith(id: pending.id), pending);
      expect(
        (await listings.listingsForItem(sell.id)).single.externalId,
        'ct-9',
      );
      expect(await listings.listingsForItem(back.id), isEmpty);
    });

    test(
      'Da tenere su una riga in vendita con annunci che si unisce a una '
      'Da tenere: Annulla riporta gli annunci con le copie in vendita',
      () async {
        final keep = await inventory.addItem(
          draft(DemoData.solRing, status: ItemStatus.toKeep, quantity: 4),
        );
        final sell = await inventory.addItem(
          draft(
            DemoData.solRing,
            status: ItemStatus.toSell,
            quantity: 2,
            askingPrice: const Money(500),
          ),
        );
        await listings.saveListing(listing(sell.id, 'ct-1'));
        final result = await actions.setStatus([sell.id], ItemStatus.toKeep);
        expect((await inventory.getItems()).single.quantity, 6);

        await actions.undoStatus(result);
        final rows = await inventory.getItems();
        final backSell = rows.singleWhere((i) => i.status == ItemStatus.toSell);
        final backKeep = rows.singleWhere((i) => i.status == ItemStatus.toKeep);
        expect(backSell.copyWith(id: sell.id), sell);
        expect(backKeep.copyWith(id: keep.id), keep);
        expect(
          (await listings.listingsForItem(backSell.id)).single.externalId,
          'ct-1',
        );
        expect(await listings.listingsForItem(backKeep.id), isEmpty);
      },
    );

    test('selezione con due righe della stessa carta che si uniscono tra '
        'loro: Annulla le rimette entrambe', () async {
      final keep = await inventory.addItem(
        draft(DemoData.solRing, status: ItemStatus.toKeep),
      );
      final pending = await inventory.addItem(draft(DemoData.solRing));
      final result = await actions.setStatus([
        keep.id,
        pending.id,
      ], ItemStatus.toSell);
      final merged = await inventory.getItems();
      expect(merged.single.status, ItemStatus.toSell);
      expect(merged.single.quantity, 2);

      await actions.undoStatus(result);
      final rows = await inventory.getItems();
      expect(
        {for (final i in rows) i.status: i.quantity},
        {ItemStatus.toKeep: 1, ItemStatus.pendingConfirm: 1},
      );
    });

    test(
      'Annulla non tocca una riga modificata altrove nel frattempo',
      () async {
        await inventory.addItem(
          draft(DemoData.solRing, status: ItemStatus.toSell, quantity: 2),
        );
        final pending = await inventory.addItem(draft(DemoData.solRing));
        final result = await actions.setStatus([pending.id], ItemStatus.toSell);
        final merged = (await inventory.getItems()).single;
        // Prezzo cambiato dal dettaglio.
        await inventory.updateItem(
          merged.copyWith(askingPrice: const Money(99)),
        );
        await actions.undoStatus(result);
        final rows = await inventory.getItems();
        expect(rows.single.quantity, 3);
        expect(rows.single.askingPrice, const Money(99));
      },
    );
  });
}
