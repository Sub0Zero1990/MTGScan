import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/db/app_database.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/utils/text.dart';
import 'package:mtg_scanner/features/inventory/data/drift_inventory_repository.dart';

import '../../../fakes/fakes.dart';

void main() {
  late AppDatabase db;
  late DriftInventoryRepository repo;
  var clockNow = DemoData.now;

  setUp(() {
    clockNow = DemoData.now;
    db = createTestDatabase();
    repo = DriftInventoryRepository(db, clock: () => clockNow);
  });
  tearDown(() => db.close());

  InventoryItemDraft draft(
    CardPrint p, {
    ItemStatus status = ItemStatus.toSell,
    int quantity = 1,
    int? deckId,
    int? locationId,
    int? page,
    Condition condition = Condition.nearMint,
    DateTime? addedAt,
  }) => InventoryItemDraft(
    cardPrint: p,
    language: p.lang,
    status: status,
    quantity: quantity,
    deckId: deckId,
    locationId: locationId,
    page: page,
    condition: condition,
    addedAt: addedAt,
  );

  Future<int> insertDeck(String name) => db
      .into(db.decks)
      .insert(
        DecksCompanion.insert(
          name: name,
          format: DeckFormat.commander,
          source: DeckSource.manual,
          createdAt: DemoData.now,
          updatedAt: DemoData.now,
        ),
      );

  Future<int> insertListing(int itemId) => db
      .into(db.listings)
      .insert(
        ListingsCompanion.insert(
          inventoryItemId: itemId,
          marketplace: Marketplace.cardtrader,
          price: const Money(3850),
          status: ListingStatus.published,
          createdAt: DemoData.now,
          updatedAt: DemoData.now,
        ),
      );

  Future<int> insertSale(int itemId) => db
      .into(db.saleEvents)
      .insert(
        SaleEventsCompanion.insert(
          marketplace: Marketplace.cardtrader,
          inventoryItemId: Value(itemId),
          cardName: 'Rhystic Study',
          soldAt: DemoData.now,
        ),
      );

  group('addItem', () {
    test('inserisce e rilegge tutti i campi', () async {
      final loc = await repo.addLocation('Binder 2');
      final item = await repo.addItem(
        InventoryItemDraft(
          cardPrint: DemoData.lightningBoltIt,
          language: CardLanguage.it,
          foil: true,
          condition: Condition.excellent,
          locationId: loc.id,
          page: 14,
          quantity: 3,
          status: ItemStatus.toSell,
          askingPrice: const Money(199),
          sellOn: const {Marketplace.cardmarket},
          notes: 'angolo rovinato',
        ),
      );
      expect(item.id, greaterThan(0));
      expect(item.cardPrint, DemoData.lightningBoltIt);
      expect(item.language, CardLanguage.it);
      expect(item.foil, isTrue);
      expect(item.condition, Condition.excellent);
      expect(item.location, loc);
      expect(item.page, 14);
      expect(item.quantity, 3);
      expect(item.askingPrice, const Money(199));
      expect(item.sellOn, {Marketplace.cardmarket});
      expect(item.notes, 'angolo rovinato');
      expect(item.addedAt, DemoData.now);
      expect(await repo.getItem(item.id), item);
    });

    test('merge per mergeKey: la riga esistente sopravvive', () async {
      final a = await repo.addItem(draft(DemoData.solRing));
      final b = await repo.addItem(draft(DemoData.solRing, quantity: 2));
      expect(b.id, a.id);
      expect(b.quantity, 3);
      expect(await repo.getItems(), hasLength(1));
    });

    test('nessun merge se cambia un campo della chiave', () async {
      final loc = await repo.addLocation('Binder 1');
      final deck = await insertDeck('A');
      await repo.addItem(draft(DemoData.solRing));
      await repo.addItem(draft(DemoData.solRing, condition: Condition.good));
      await repo.addItem(draft(DemoData.solRing, locationId: loc.id));
      await repo.addItem(draft(DemoData.solRing, locationId: loc.id, page: 3));
      await repo.addItem(draft(DemoData.solRing, status: ItemStatus.toKeep));
      await repo.addItem(
        draft(DemoData.solRing, status: ItemStatus.inDeck, deckId: deck),
      );
      await repo.addItem(draft(DemoData.solRing).copyWith(foil: true));
      expect(await repo.getItems(), hasLength(7));
    });

    test('posizione inesistente: la riga resta senza posizione', () async {
      final item = await repo.addItem(draft(DemoData.shock, locationId: 42));
      expect(item.location, isNull);
    });

    test('addItems inserisce in blocco con merge', () async {
      final out = await repo.addItems([
        draft(DemoData.shock, status: ItemStatus.bulk),
        draft(DemoData.shock, status: ItemStatus.bulk),
        draft(DemoData.grizzlyBears, status: ItemStatus.bulk),
      ]);
      expect(out, hasLength(3));
      expect(out[0].id, out[1].id);
      expect(out[1].quantity, 2);
      expect(await repo.getItems(), hasLength(2));
    });
  });

  group('merge in modifica (come il fake)', () {
    test('Conferma carta: pendingConfirm → toSell si fonde con la riga '
        'identica, la riga confermata sopravvive', () async {
      final existing = await repo.addItem(draft(DemoData.rhysticStudy));
      final pending = await repo.addItem(
        draft(
          DemoData.rhysticStudy,
          status: ItemStatus.pendingConfirm,
          quantity: 2,
        ),
      );
      expect(pending.id, isNot(existing.id));

      final confirmed = await repo.updateItem(
        pending.copyWith(status: ItemStatus.toSell),
      );
      expect(confirmed.id, pending.id);
      expect(confirmed.quantity, 3);
      expect(await repo.getItems(), hasLength(1));
      expect(await repo.getItem(existing.id), isNull);
    });

    test('annunci e vendite della riga assorbita passano alla '
        'sopravvissuta (niente CASCADE)', () async {
      final existing = await repo.addItem(draft(DemoData.rhysticStudy));
      final listing = await insertListing(existing.id);
      final sale = await insertSale(existing.id);
      final pending = await repo.addItem(
        draft(DemoData.rhysticStudy, status: ItemStatus.pendingConfirm),
      );
      final otherListing = await insertListing(pending.id);

      final merged = await repo.updateItem(
        pending.copyWith(status: ItemStatus.toSell),
      );
      expect(merged.id, pending.id);
      final listings = await db.select(db.listings).get();
      expect(
        listings.map((l) => l.id),
        unorderedEquals([listing, otherListing]),
      );
      expect(listings.every((l) => l.inventoryItemId == pending.id), isTrue);
      final sales = await db.select(db.saleEvents).get();
      expect(sales.single.id, sale);
      expect(sales.single.inventoryItemId, pending.id);
    });

    test('setStatus fa lo stesso merge e restituisce la riga', () async {
      await repo.addItem(draft(DemoData.solRing, status: ItemStatus.toKeep));
      final b = await repo.addItem(draft(DemoData.solRing));
      final merged = await repo.setStatus(b.id, ItemStatus.toKeep);
      expect(merged!.quantity, 2);
      expect(merged.id, b.id);
      expect((await repo.getItems()).single.id, b.id);
      expect(await repo.setStatus(999, ItemStatus.toKeep), isNull);
    });

    test('nessun merge tra mazzi diversi', () async {
      final d1 = await insertDeck('A');
      final d2 = await insertDeck('B');
      final a = await repo.addItem(
        draft(DemoData.solRing, status: ItemStatus.inDeck, deckId: d1),
      );
      final b = await repo.addItem(
        draft(DemoData.solRing, status: ItemStatus.inDeck, deckId: d2),
      );
      expect(b.id, isNot(a.id));
      final moved = await repo.updateItem(b.copyWith(deckId: d1));
      expect(moved.quantity, 2);
      expect((await repo.getItems()).single.deckId, d1);
    });

    test('updateItem senza merge e riga inesistente', () async {
      final a = await repo.addItem(draft(DemoData.solRing));
      final updated = await repo.updateItem(
        a.copyWith(askingPrice: const Money(199), page: 3),
      );
      expect(updated.askingPrice, const Money(199));
      expect(updated.page, 3);
      expect(updated.quantity, 1);
      expect(
        () => repo.updateItem(a.copyWith(id: 999)),
        throwsA(isA<StateError>()),
      );
    });

    test('updateItem cambia posizione e condizione', () async {
      final loc = await repo.addLocation(
        'Scatola blu',
        kind: StorageLocationKind.box,
      );
      final a = await repo.addItem(draft(DemoData.solRing));
      final updated = await repo.updateItem(
        a.copyWith(location: loc, condition: Condition.played, quantity: 4),
      );
      expect(updated.location, loc);
      expect(updated.condition, Condition.played);
      expect(updated.quantity, 4);
    });

    test('vendita parziale: adjustQuantity + addItem(sold)', () async {
      final bolts = await repo.addItem(
        draft(DemoData.lightningBoltIt, quantity: 3),
      );
      await repo.adjustQuantity(bolts.id, -1);
      await repo.addItem(
        draft(DemoData.lightningBoltIt, status: ItemStatus.sold),
      );
      final stats = await repo.watchStats().first;
      expect(stats.count(ItemStatus.toSell), 2);
      expect(stats.count(ItemStatus.sold), 1);
      expect(stats.totalCards, 2);
      expect(stats.distinctItems, 1);
    });
  });

  group('quantità ed eliminazione', () {
    test(
      'adjustQuantity a 0 elimina la riga; id inesistente ignorato',
      () async {
        final a = await repo.addItem(draft(DemoData.solRing, quantity: 2));
        await repo.adjustQuantity(a.id, 3);
        expect((await repo.getItem(a.id))!.quantity, 5);
        await repo.adjustQuantity(a.id, -5);
        expect(await repo.getItem(a.id), isNull);
        await repo.adjustQuantity(999, 1);
      },
    );

    test('deleteItem elimina anche gli annunci (CASCADE)', () async {
      final a = await repo.addItem(draft(DemoData.solRing));
      await insertListing(a.id);
      await repo.deleteItem(a.id);
      expect(await repo.getItem(a.id), isNull);
      expect(await db.select(db.listings).get(), isEmpty);
    });
  });

  group('query', () {
    late StorageLocation binder;
    late StorageLocation box;

    setUp(() async {
      binder = await repo.addLocation('Binder 2');
      box = await repo.addLocation(
        'Scatola blu',
        kind: StorageLocationKind.box,
      );
      final deck = await insertDeck('Atraxa');
      var minutes = 0;
      Future<void> add(
        CardPrint p,
        ItemStatus s, {
        int? locationId,
        int? deckId,
        int qty = 1,
      }) => repo.addItem(
        draft(
          p,
          status: s,
          locationId: locationId,
          deckId: deckId,
          quantity: qty,
          addedAt: DemoData.now.subtract(Duration(minutes: minutes++)),
        ),
      );
      await add(
        DemoData.rhysticStudy,
        ItemStatus.toSell,
        locationId: binder.id,
      );
      await add(
        DemoData.smotheringTithe,
        ItemStatus.toSell,
        locationId: binder.id,
      );
      await add(DemoData.cyclonicRift, ItemStatus.inDeck, deckId: deck);
      await add(
        DemoData.lightningBoltIt,
        ItemStatus.toSell,
        locationId: box.id,
        qty: 3,
      );
      await add(DemoData.lightningGreaves, ItemStatus.toKeep);
      await add(DemoData.solRing, ItemStatus.sold);
      await add(DemoData.counterspell, ItemStatus.pendingConfirm, qty: 2);
      await add(DemoData.shock, ItemStatus.bulk, qty: 8, locationId: box.id);
    });

    test(
      'ordinamento per addedAt decrescente, vendute escluse di default',
      () async {
        final names = (await repo.getItems())
            .map((i) => i.cardPrint.oracleName)
            .toList();
        expect(names, [
          'Rhystic Study',
          'Smothering Tithe',
          'Cyclonic Rift',
          'Lightning Bolt',
          'Lightning Greaves',
          'Counterspell',
          'Shock',
        ]);
      },
    );

    test('filtri per stato, posizione e mazzo', () async {
      Future<List<String>> names(InventoryFilter f) async =>
          (await repo.getItems(f)).map((i) => i.cardPrint.oracleName).toList();
      expect(
        await names(const InventoryFilter(statuses: {ItemStatus.toSell})),
        ['Rhystic Study', 'Smothering Tithe', 'Lightning Bolt'],
      );
      expect(await names(const InventoryFilter(statuses: {ItemStatus.sold})), [
        'Sol Ring',
      ]);
      expect(await names(InventoryFilter(locationId: box.id)), [
        'Lightning Bolt',
        'Shock',
      ]);
      final deckId = (await repo.getItems(
        const InventoryFilter(statuses: {ItemStatus.inDeck}),
      )).single.deckId;
      expect(await names(InventoryFilter(deckId: deckId)), ['Cyclonic Rift']);
    });

    test('ricerca testuale su nome, nome stampato, set e posizione, senza '
        'accenti e maiuscole', () async {
      Future<List<String>> search(String q) async =>
          (await repo.getItems(InventoryFilter(query: q)))
              .map((i) => i.cardPrint.oracleName)
              .toList();
      expect(await search('rhystic'), ['Rhystic Study']);
      expect(await search('FÙLMINE'), ['Lightning Bolt']);
      expect(await search('lightning'), [
        'Lightning Bolt',
        'Lightning Greaves',
      ]);
      expect(await search('rna'), ['Smothering Tithe']);
      expect(await search('ravnica allegiance'), ['Smothering Tithe']);
      expect(await search('binder 2'), ['Rhystic Study', 'Smothering Tithe']);
      expect(await search('scatola'), ['Lightning Bolt', 'Shock']);
      expect(await search('nessuna carta'), isEmpty);
      expect(
        await repo.getItems(
          const InventoryFilter(query: 'bolt', statuses: {ItemStatus.toKeep}),
        ),
        isEmpty,
      );
    });

    test('statistiche: somma delle quantità per stato', () async {
      final stats = await repo.watchStats().first;
      expect(stats.count(ItemStatus.toSell), 5);
      expect(stats.count(ItemStatus.toKeep), 1);
      expect(stats.count(ItemStatus.inDeck), 1);
      expect(stats.count(ItemStatus.pendingConfirm), 2);
      expect(stats.count(ItemStatus.bulk), 8);
      expect(stats.count(ItemStatus.sold), 1);
      expect(stats.totalCards, 17);
      expect(stats.distinctItems, 7);
    });

    test('ownedCountsByName: chiave cardNameKey, stati filtrabili', () async {
      await repo.addItem(
        draft(DemoData.rhysticStudyJ22, status: ItemStatus.toKeep, quantity: 2),
      );
      final all = await repo.ownedCountsByName();
      expect(all[cardNameKey('Rhystic Study')], 3);
      expect(all[cardNameKey('Lightning Bolt')], 3);
      expect(all.containsKey(cardNameKey('Sol Ring')), isFalse);
      final kept = await repo.ownedCountsByName(
        statuses: {ItemStatus.toKeep, ItemStatus.inDeck},
      );
      expect(kept, {
        cardNameKey('Rhystic Study'): 2,
        cardNameKey('Lightning Greaves'): 1,
        cardNameKey('Cyclonic Rift'): 1,
      });
    });
  });

  group('stream reattivi', () {
    test(
      'watchItems emette subito e a ogni modifica, più ascoltatori',
      () async {
        final a = <int>[];
        final b = <int>[];
        final s1 = repo.watchItems().listen((l) => a.add(l.length));
        await pumpEventQueue();
        await repo.addItem(draft(DemoData.solRing));
        await pumpEventQueue();
        final s2 = repo.watchItems().listen((l) => b.add(l.length));
        await pumpEventQueue();
        await repo.addItem(draft(DemoData.shock));
        await pumpEventQueue();
        expect(a, [0, 1, 2]);
        expect(b, [1, 2]);
        await s1.cancel();
        await s2.cancel();
      },
    );

    test('watchItems(filter) segue i cambi di stato', () async {
      final seen = <List<String>>[];
      final sub = repo
          .watchItems(const InventoryFilter(statuses: {ItemStatus.toSell}))
          .listen(
            (l) => seen.add(l.map((i) => i.cardPrint.oracleName).toList()),
          );
      await pumpEventQueue();
      final item = await repo.addItem(draft(DemoData.solRing));
      await pumpEventQueue();
      await repo.setStatus(item.id, ItemStatus.toKeep);
      await pumpEventQueue();
      expect(seen, [
        <String>[],
        ['Sol Ring'],
        <String>[],
      ]);
      await sub.cancel();
    });

    test('watchItem e watchStats seguono le modifiche', () async {
      final item = await repo.addItem(draft(DemoData.solRing));
      final qty = <int?>[];
      final toSell = <int>[];
      final s1 = repo.watchItem(item.id).listen((i) => qty.add(i?.quantity));
      final s2 = repo.watchStats().listen(
        (s) => toSell.add(s.count(ItemStatus.toSell)),
      );
      await pumpEventQueue();
      await repo.adjustQuantity(item.id, 2);
      await pumpEventQueue();
      await repo.deleteItem(item.id);
      await pumpEventQueue();
      expect(qty.first, 1);
      expect(qty, contains(3));
      expect(qty.last, isNull);
      expect(toSell.first, 1);
      expect(toSell.last, 0);
      await s1.cancel();
      await s2.cancel();
    });

    test('rinominare una posizione aggiorna le righe osservate', () async {
      final loc = await repo.addLocation('Binder');
      await repo.addItem(draft(DemoData.solRing, locationId: loc.id));
      final names = <String?>[];
      final sub = repo.watchItems().listen(
        (l) => names.add(l.single.location?.name),
      );
      await pumpEventQueue();
      await repo.updateLocation(loc.copyWith(name: 'Binder rosso'));
      await pumpEventQueue();
      expect(names.last, 'Binder rosso');
      await sub.cancel();
    });
  });

  group('posizioni', () {
    test('CRUD con ordine e tipo', () async {
      final seen = <List<String>>[];
      final sub = repo.watchLocations().listen(
        (l) => seen.add(l.map((x) => x.name).toList()),
      );
      await pumpEventQueue();
      final b1 = await repo.addLocation('  Binder 1 ');
      final box = await repo.addLocation(
        'Scatola blu',
        kind: StorageLocationKind.box,
      );
      expect(b1.name, 'Binder 1');
      expect(b1.sortOrder, 0);
      expect(box.sortOrder, 1);
      expect(box.kind, StorageLocationKind.box);
      expect(await repo.getLocations(), [b1, box]);

      await repo.updateLocation(
        box.copyWith(name: 'Scatola rossa', sortOrder: -1),
      );
      expect((await repo.getLocations()).map((l) => l.name), [
        'Scatola rossa',
        'Binder 1',
      ]);
      await pumpEventQueue();
      expect(seen.first, isEmpty);
      expect(seen.last, ['Scatola rossa', 'Binder 1']);
      await sub.cancel();
    });

    test(
      'eliminare una posizione lascia le righe senza posizione e pagina',
      () async {
        final loc = await repo.addLocation('Binder 2');
        final item = await repo.addItem(
          draft(DemoData.rhysticStudy, locationId: loc.id, page: 14),
        );
        await repo.deleteLocation(loc.id);
        final after = (await repo.getItem(item.id))!;
        expect(after.location, isNull);
        expect(after.page, isNull);
        expect(await repo.getLocations(), isEmpty);
      },
    );
  });

  test('date: millisecondi conservati e ordinamento stabile', () async {
    clockNow = DateTime(2026, 11, 20, 18, 0, 0, 1);
    final a = await repo.addItem(draft(DemoData.solRing));
    clockNow = DateTime(2026, 11, 20, 18, 0, 0, 2);
    final b = await repo.addItem(draft(DemoData.shock));
    expect(a.addedAt, DateTime(2026, 11, 20, 18, 0, 0, 1));
    expect((await repo.getItems()).map((i) => i.id), [b.id, a.id]);
  });

  group('concorrenza (revisione)', () {
    test('addItem concorrenti con la stessa chiave: una sola riga', () async {
      final results = await Future.wait([
        for (var i = 0; i < 20; i++) repo.addItem(draft(DemoData.solRing)),
      ]);
      final rows = await repo.getItems();
      expect(rows, hasLength(1));
      expect(rows.single.quantity, 20);
      expect(results.map((r) => r.id).toSet(), {rows.single.id});
    });

    test('addItem e addItems concorrenti (scanner + lotto bulk)', () async {
      await Future.wait([
        repo.addItem(draft(DemoData.shock, status: ItemStatus.bulk)),
        repo.addItems([
          draft(DemoData.shock, status: ItemStatus.bulk),
          draft(DemoData.shock, status: ItemStatus.bulk, quantity: 2),
        ]),
        repo.addItem(draft(DemoData.shock, status: ItemStatus.bulk)),
      ]);
      final rows = await repo.getItems();
      expect(rows.single.quantity, 5);
    });

    test('setStatus concorrente con adjustQuantity: nessun aggiornamento '
        'perso', () async {
      final a = await repo.addItem(draft(DemoData.solRing, quantity: 3));
      await Future.wait([
        repo.setStatus(a.id, ItemStatus.toKeep),
        repo.adjustQuantity(a.id, -1),
      ]);
      final after = (await repo.getItem(a.id))!;
      expect(after.status, ItemStatus.toKeep);
      expect(after.quantity, 2);
    });

    test('conferme concorrenti di due pendingConfirm identiche', () async {
      final existing = await repo.addItem(draft(DemoData.rhysticStudy));
      await insertListing(existing.id);
      final p1 = await repo.addItem(
        draft(DemoData.rhysticStudy, status: ItemStatus.pendingConfirm),
      );
      // Seconda pendingConfirm in un'altra pagina (chiave diversa).
      final p2 = await repo.addItem(
        draft(
          DemoData.rhysticStudy,
          status: ItemStatus.pendingConfirm,
          page: 2,
        ),
      );
      await Future.wait([
        repo.updateItem(p1.copyWith(status: ItemStatus.toSell)),
        repo.updateItem(p2.copyWith(status: ItemStatus.toSell, page: null)),
      ]);
      final rows = await repo.getItems();
      expect(rows, hasLength(1));
      expect(rows.single.quantity, 3);
      final listings = await db.select(db.listings).get();
      expect(listings.single.inventoryItemId, rows.single.id);
    });
  });

  test('addItem concorrenti su DB in un isolate in background (come '
      'drift_flutter): una sola riga', () async {
    final dir = await Directory.systemTemp.createTemp('mtg_inv_');
    final bg = AppDatabase(
      NativeDatabase.createInBackground(File('${dir.path}/db.sqlite')),
    );
    addTearDown(() async {
      await bg.close();
      await dir.delete(recursive: true);
    });
    final r = DriftInventoryRepository(bg, clock: () => DemoData.now);
    await Future.wait([
      for (var i = 0; i < 20; i++) r.addItem(draft(DemoData.solRing)),
      r.addItems([draft(DemoData.solRing), draft(DemoData.solRing)]),
    ]);
    final rows = await r.getItems();
    expect(rows, hasLength(1));
    expect(rows.single.quantity, 22);
  });

  group('merge con foreign key attive (revisione)', () {
    test('foreign key attive nel DB di test', () async {
      final fk = await db.customSelect('PRAGMA foreign_keys').getSingle();
      expect(fk.data.values.single, 1);
    });

    test(
      'setStatus: annunci e vendite della riga assorbita sopravvivono',
      () async {
        final kept = await repo.addItem(
          draft(DemoData.solRing, status: ItemStatus.toKeep),
        );
        final listing = await insertListing(kept.id);
        final sale = await insertSale(kept.id);
        final b = await repo.addItem(draft(DemoData.solRing));
        final merged = await repo.setStatus(b.id, ItemStatus.toKeep);
        expect(merged!.id, b.id);
        expect(merged.quantity, 2);
        final l = (await db.select(db.listings).get()).single;
        expect(l.id, listing);
        expect(l.inventoryItemId, b.id);
        final s = (await db.select(db.saleEvents).get()).single;
        expect(s.id, sale);
        expect(s.inventoryItemId, b.id);
      },
    );

    test('adjustQuantity a 0: annunci eliminati (CASCADE), vendite '
        'conservate senza riga (SET NULL)', () async {
      final a = await repo.addItem(draft(DemoData.solRing));
      await insertListing(a.id);
      final sale = await insertSale(a.id);
      await repo.adjustQuantity(a.id, -1);
      expect(await db.select(db.listings).get(), isEmpty);
      final s = (await db.select(db.saleEvents).get()).single;
      expect(s.id, sale);
      expect(s.inventoryItemId, isNull);
      expect(s.cardName, 'Rhystic Study');
    });

    test(
      'setStatus(sold) conserva la riga, gli annunci e le vendite',
      () async {
        final a = await repo.addItem(draft(DemoData.solRing));
        await insertListing(a.id);
        await insertSale(a.id);
        final sold = await repo.setStatus(a.id, ItemStatus.sold);
        expect(sold!.status, ItemStatus.sold);
        expect(
          (await db.select(db.listings).get()).single.inventoryItemId,
          a.id,
        );
        expect(await repo.getItems(), isEmpty);
        expect(
          await repo.getItems(
            const InventoryFilter(statuses: {ItemStatus.sold}),
          ),
          hasLength(1),
        );
        expect(await repo.ownedCountsByName(), isEmpty);
      },
    );
  });

  test(
    'quantità non positive rifiutate (il backup non le reimporterebbe)',
    () async {
      await expectLater(
        repo.addItem(draft(DemoData.solRing, quantity: 0)),
        throwsArgumentError,
      );
      await expectLater(
        repo.addItems([
          draft(DemoData.shock),
          draft(DemoData.solRing, quantity: -1),
        ]),
        throwsArgumentError,
      );
      expect(await repo.getItems(), isEmpty, reason: 'addItems annullato');
      final a = await repo.addItem(draft(DemoData.solRing));
      await expectLater(
        repo.updateItem(a.copyWith(quantity: 0)),
        throwsArgumentError,
      );
      expect((await repo.getItem(a.id))!.quantity, 1);
    },
  );
}
