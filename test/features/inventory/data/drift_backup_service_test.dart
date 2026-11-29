import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/db/app_database.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/platform/drift_settings_store.dart';
import 'package:mtg_scanner/features/inventory/data/drift_backup_service.dart';
import 'package:mtg_scanner/features/inventory/data/drift_inventory_repository.dart';

import '../../../fakes/fakes.dart';

void main() {
  late AppDatabase db;
  late DriftInventoryRepository repo;
  late DriftBackupService backup;

  setUp(() {
    db = createTestDatabase();
    repo = DriftInventoryRepository(db, clock: () => DemoData.now);
    backup = DriftBackupService(db, clock: () => DemoData.now);
  });
  tearDown(() => db.close());

  /// Popola il DB con posizioni, un mazzo, righe, annunci, vendite e
  /// impostazioni (le relazioni devono sopravvivere al round-trip).
  Future<void> seed() async {
    final binder = await repo.addLocation('Binder 2');
    final box = await repo.addLocation(
      'Scatola blu',
      kind: StorageLocationKind.box,
    );
    final deckId = await db
        .into(db.decks)
        .insert(
          DecksCompanion.insert(
            name: 'Atraxa Superfriends',
            format: DeckFormat.commander,
            source: DeckSource.moxfield,
            createdAt: DemoData.now,
            updatedAt: DemoData.now,
          ),
        );
    await db
        .into(db.deckEntries)
        .insert(
          DeckEntriesCompanion.insert(
            deckId: deckId,
            cardName: 'Cyclonic Rift',
            section: DeckSection.mainboard,
          ),
        );
    final rhystic = await repo.addItem(
      InventoryItemDraft(
        cardPrint: DemoData.rhysticStudy,
        language: CardLanguage.en,
        locationId: binder.id,
        page: 14,
        status: ItemStatus.toSell,
        askingPrice: const Money(3850),
        notes: 'àccénti “tipografici”',
      ),
    );
    await repo.addItem(
      InventoryItemDraft(
        cardPrint: DemoData.lightningBoltIt,
        language: CardLanguage.it,
        foil: true,
        locationId: box.id,
        quantity: 3,
        status: ItemStatus.toSell,
        sellOn: const {Marketplace.cardmarket},
      ),
    );
    await repo.addItem(
      InventoryItemDraft(
        cardPrint: DemoData.cyclonicRift,
        language: CardLanguage.en,
        status: ItemStatus.inDeck,
        deckId: deckId,
      ),
    );
    await db
        .into(db.listings)
        .insert(
          ListingsCompanion.insert(
            inventoryItemId: rhystic.id,
            marketplace: Marketplace.cardtrader,
            price: const Money(3850),
            status: ListingStatus.published,
            externalId: const Value('ct-1'),
            createdAt: DemoData.now,
            updatedAt: DemoData.now,
          ),
        );
    await db
        .into(db.saleEvents)
        .insert(
          SaleEventsCompanion.insert(
            marketplace: Marketplace.cardtrader,
            inventoryItemId: Value(rhystic.id),
            cardName: 'Rhystic Study',
            unitPrice: const Value(Money(3850)),
            soldAt: DemoData.now,
          ),
        );
    await DriftSettingsStore(db).setString('home.userName', 'Davide');
  }

  Future<Map<String, List<Map<String, Object?>>>> dump() async => {
    for (final name in DriftBackupService.userTables)
      name: [
        for (final r
            in await db
                .customSelect('SELECT * FROM "$name" ORDER BY 1, 2')
                .get())
          r.data,
      ],
  };

  test('export: formato, versione e tabelle utente', () async {
    await seed();
    final json = jsonDecode(await backup.exportJson()) as Map<String, Object?>;
    expect(json['format'], DriftBackupService.formatId);
    expect(json['schemaVersion'], db.schemaVersion);
    expect(json['exportedAt'], DemoData.now.toIso8601String());
    final tables = json['tables']! as Map<String, Object?>;
    expect(tables.keys.toSet(), DriftBackupService.userTables.toSet());
    expect(tables['inventory_items'], hasLength(3));
    expect(tables['storage_locations'], hasLength(2));
    // Le cache non sono nel backup.
    expect(tables.containsKey('cached_cards'), isFalse);
    expect(tables.containsKey('price_quotes'), isFalse);
  });

  test('round-trip: export → modifica → import ripristina tutto', () async {
    await seed();
    final before = await dump();
    final statsBefore = await repo.watchStats().first;
    final json = await backup.exportJson();

    // Modifiche dopo l'export: verranno annullate dall'import.
    for (final i in await repo.getItems()) {
      await repo.deleteItem(i.id);
    }
    await repo.addLocation('Nuova');
    await DriftSettingsStore(db).setString('home.userName', 'Altro');
    expect((await repo.watchStats().first).totalCards, 0);

    await backup.importJson(json);
    expect(await dump(), before);
    expect(
      (await repo.watchStats().first).quantityByStatus,
      statsBefore.quantityByStatus,
    );

    final rhystic = (await repo.getItems(
      const InventoryFilter(query: 'rhystic'),
    )).single;
    expect(rhystic.location?.name, 'Binder 2');
    expect(rhystic.page, 14);
    expect(rhystic.askingPrice, const Money(3850));
    expect(rhystic.notes, 'àccénti “tipografici”');
    expect(rhystic.cardPrint, DemoData.rhysticStudy);
    final listing = (await db.select(db.listings).get()).single;
    expect(listing.inventoryItemId, rhystic.id);
    final bolt = (await repo.getItems(const InventoryFilter(query: 'bolt')))
        .single;
    expect(bolt.foil, isTrue);
    expect(bolt.sellOn, {Marketplace.cardmarket});
    expect(await DriftSettingsStore(db).getString('home.userName'), 'Davide');
    // Gli autoincrement ripartono dopo gli id importati.
    final next = await repo.addLocation('Dopo import');
    expect(next.id, greaterThan(2));
  });

  test('import notifica gli stream aperti', () async {
    await seed();
    final json = await backup.exportJson();
    for (final i in await repo.getItems()) {
      await repo.deleteItem(i.id);
    }
    final counts = <int>[];
    final sub = repo.watchItems().listen((l) => counts.add(l.length));
    await pumpEventQueue();
    await backup.importJson(json);
    await pumpEventQueue();
    expect(counts.first, 0);
    expect(counts.last, 3);
    await sub.cancel();
  });

  test('backup vuoto (DB nuovo) importabile', () async {
    final empty = await backup.exportJson();
    await seed();
    await backup.importJson(empty);
    expect(await repo.getItems(), isEmpty);
    expect(await repo.getLocations(), isEmpty);
  });

  group('file non validi: rifiutati senza toccare i dati', () {
    late String valid;

    setUp(() async {
      await seed();
      valid = await backup.exportJson();
    });

    Map<String, Object?> validMap() =>
        jsonDecode(valid) as Map<String, Object?>;

    Map<String, Object?> tablesOf(Map<String, Object?> m) =>
        m['tables']! as Map<String, Object?>;

    final cases = <String, String Function(Map<String, Object?> Function())>{
      'non JSON': (_) => 'non json',
      'lista invece di oggetto': (_) => '[1, 2]',
      'oggetto qualunque': (_) => '{"x": 1}',
      'formato sbagliato': (m) => jsonEncode(m()..['format'] = 'altro'),
      'senza schemaVersion': (m) => jsonEncode(m()..remove('schemaVersion')),
      'schema più recente': (m) => jsonEncode(m()..['schemaVersion'] = 99),
      'senza tabelle': (m) => jsonEncode(m()..remove('tables')),
      'tabella mancante': (m) {
        final map = m();
        tablesOf(map).remove('inventory_items');
        return jsonEncode(map);
      },
      'tabella sconosciuta': (m) {
        final map = m();
        tablesOf(map)['cached_cards'] = <Object>[];
        return jsonEncode(map);
      },
      'colonna sconosciuta': (m) {
        final map = m();
        final rows = tablesOf(map)['inventory_items']! as List<Object?>;
        (rows.first! as Map<String, Object?>)['hacker'] = 1;
        return jsonEncode(map);
      },
      'valore non scalare': (m) {
        final map = m();
        final rows = tablesOf(map)['storage_locations']! as List<Object?>;
        (rows.first! as Map<String, Object?>)['name'] = {'a': 1};
        return jsonEncode(map);
      },
      'enum sconosciuto': (m) {
        final map = m();
        final rows = tablesOf(map)['inventory_items']! as List<Object?>;
        (rows.first! as Map<String, Object?>)['status'] = 'boh';
        return jsonEncode(map);
      },
      'colonna obbligatoria nulla': (m) {
        final map = m();
        final rows = tablesOf(map)['inventory_items']! as List<Object?>;
        (rows.first! as Map<String, Object?>)['card_name'] = null;
        return jsonEncode(map);
      },
      'foreign key verso una posizione inesistente': (m) {
        final map = m();
        tablesOf(map)['storage_locations'] = <Object>[];
        return jsonEncode(map);
      },
      'stampa illeggibile': (m) {
        final map = m();
        final rows = tablesOf(map)['inventory_items']! as List<Object?>;
        (rows.first! as Map<String, Object?>)['print_json'] = '{"x":1}';
        return jsonEncode(map);
      },
      'quantità non positiva': (m) {
        final map = m();
        final rows = tablesOf(map)['inventory_items']! as List<Object?>;
        (rows.first! as Map<String, Object?>)['quantity'] = 0;
        return jsonEncode(map);
      },
    };

    for (final MapEntry(key: name, value: build) in cases.entries) {
      test(name, () async {
        final before = await dump();
        await expectLater(
          backup.importJson(build(validMap)),
          throwsFormatException,
        );
        expect(await dump(), before, reason: 'transazione annullata');
      });
    }
  });

  test('segreti mai nel backup: chiavi token/chiavi API escluse da '
      'app_settings in export e ignorate in import', () async {
    final settings = DriftSettingsStore(db);
    await settings.setString(SecureKeys.cardTraderToken, 'ct-segreto');
    await settings.setString(SecureKeys.openRouterKey, 'sk-or-segreto');
    await settings.setString('ai.pkceVerifier', 'verifier-segreto');
    await settings.setString('marketplace.apiToken', 'tok-segreto');
    await settings.setString(SettingsKeys.userName, 'Davide');
    final json = await backup.exportJson();
    expect(json, isNot(contains('segreto')));
    expect(json, contains('Davide'));

    // Un backup costruito a mano con un segreto: la riga viene scartata.
    final map = jsonDecode(json) as Map<String, Object?>;
    ((map['tables']! as Map<String, Object?>)['app_settings']! as List).add({
      'key': 'cardtrader.token',
      'value': 'iniettato',
    });
    await backup.importJson(jsonEncode(map));
    expect(await settings.getString('cardtrader.token'), isNull);
    expect(await settings.getString(SettingsKeys.userName), 'Davide');
  });

  test('10.000 righe: export e import in tempi ragionevoli', () async {
    final loc = await repo.addLocation('Scatola');
    await db.batch((b) {
      b.insertAll(db.inventoryItems, [
        for (var i = 0; i < 10000; i++)
          InventoryItemsCompanion.insert(
            scryfallId: DemoData.solRing.scryfallId,
            cardName: DemoData.solRing.oracleName,
            printJson: jsonEncode(DemoData.solRing.toJson()),
            language: CardLanguage.en,
            condition: Condition.nearMint,
            locationId: Value(loc.id),
            page: Value(i),
            status: ItemStatus.bulk,
            addedAt: DemoData.now,
            updatedAt: DemoData.now,
          ),
      ]);
    });
    final sw = Stopwatch()..start();
    final json = await backup.exportJson();
    final exportMs = sw.elapsedMilliseconds;
    sw.reset();
    await backup.importJson(json);
    final importMs = sw.elapsedMilliseconds;
    // ignore: avoid_print
    print('export $exportMs ms, import $importMs ms, ${json.length} byte');
    expect((await repo.watchStats().first).count(ItemStatus.bulk), 10000);
    expect(exportMs + importMs, lessThan(30000));
  });

  test('booleani JSON (true/false) accettati come 0/1', () async {
    await seed();
    final map = jsonDecode(await backup.exportJson()) as Map<String, Object?>;
    final rows =
        (map['tables']! as Map<String, Object?>)['inventory_items']!
            as List<Object?>;
    for (final r in rows.cast<Map<String, Object?>>()) {
      r['foil'] = r['foil'] == 1;
    }
    await backup.importJson(jsonEncode(map));
    final bolt = (await repo.getItems(const InventoryFilter(query: 'bolt')))
        .single;
    expect(bolt.foil, isTrue);
    final rift = (await repo.getItems(const InventoryFilter(query: 'rift')))
        .single;
    expect(rift.foil, isFalse);
  });
}
