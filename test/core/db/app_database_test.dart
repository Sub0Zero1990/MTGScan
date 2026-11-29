import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/db/app_database.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/fakes/demo_data.dart';
import 'package:mtg_scanner/core/platform/drift_settings_store.dart';

void main() {
  late AppDatabase db;
  final now = DateTime(2026, 11, 20);

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('schema v1 con tutte le tabelle', () async {
    expect(db.schemaVersion, 1);
    final names = db.allTables.map((t) => t.actualTableName).toSet();
    expect(names, {
      'cached_cards',
      'card_names',
      'card_sets',
      'storage_locations',
      'inventory_items',
      'decks',
      'deck_entries',
      'price_quotes',
      'cardmarket_price_guide',
      'marketplace_fees',
      'listings',
      'sale_events',
      'card_trader_blueprints',
      'ai_deck_ideas',
      'todo_dismissals',
      'app_settings',
    });
    final indexes = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'index' "
          "AND name LIKE 'idx_%'",
        )
        .map((r) => r.read<String>('name'))
        .get();
    expect(
      indexes,
      containsAll(['idx_inventory_status', 'idx_card_names_normalized']),
    );
  });

  test('seed della tabella commissioni', () async {
    final fees = await db.select(db.marketplaceFees).get();
    final byMarket = {for (final f in fees) f.marketplace: f};
    expect(byMarket.keys.toSet(), Marketplace.values.toSet());
    expect(byMarket[Marketplace.cardtrader]!.percentBp, 700);
    expect(byMarket[Marketplace.cardtrader]!.fixedFee, const Money(40));
    expect(byMarket[Marketplace.cardmarket]!.fixedFee, const Money(52));
  });

  test('cache carte: converter colori, Money, legalities', () async {
    final p = DemoData.atraxa;
    await db
        .into(db.cachedCards)
        .insert(
          CachedCardsCompanion.insert(
            scryfallId: p.scryfallId,
            oracleName: p.oracleName,
            setCode: p.setCode,
            setName: p.setName,
            collectorNumber: p.collectorNumber,
            lang: p.lang,
            rarity: p.rarity,
            colors: Value(p.colors),
            priceEur: Value(p.priceEur),
            legalities: const Value({'commander': 'legal'}),
            fetchedAt: now,
          ),
        );
    final row = await db.select(db.cachedCards).getSingle();
    expect(row.colors, [
      MtgColor.white,
      MtgColor.blue,
      MtgColor.black,
      MtgColor.green,
    ]);
    expect(row.priceEur, const Money(1890));
    expect(row.priceEurFoil, isNull);
    expect(row.legalities, {'commander': 'legal'});
    expect(row.lang, CardLanguage.en);
    expect(row.gameChanger, isFalse);
  });

  Future<int> insertItem({int? locationId, int? deckId}) => db
      .into(db.inventoryItems)
      .insert(
        InventoryItemsCompanion.insert(
          scryfallId: DemoData.rhysticStudy.scryfallId,
          cardName: DemoData.rhysticStudy.oracleName,
          printJson: '{}',
          language: CardLanguage.en,
          condition: Condition.nearMint,
          status: ItemStatus.toSell,
          locationId: Value(locationId),
          deckId: Value(deckId),
          askingPrice: const Value(Money(3850)),
          addedAt: now,
          updatedAt: now,
        ),
      );

  test('inventario: default, enum e set di marketplace', () async {
    final id = await insertItem();
    final row = await (db.select(
      db.inventoryItems,
    )..where((t) => t.id.equals(id))).getSingle();
    expect(row.quantity, 1);
    expect(row.foil, isFalse);
    expect(row.status, ItemStatus.toSell);
    expect(row.condition, Condition.nearMint);
    expect(row.askingPrice, const Money(3850));
    expect(row.sellOn, {Marketplace.cardtrader, Marketplace.cardmarket});
  });

  test('FK: eliminare una posizione azzera location_id', () async {
    final loc = await db
        .into(db.storageLocations)
        .insert(
          StorageLocationsCompanion.insert(
            name: 'Binder 2',
            kind: StorageLocationKind.binder,
            createdAt: now,
          ),
        );
    final id = await insertItem(locationId: loc);
    await (db.delete(db.storageLocations)..where((t) => t.id.equals(loc))).go();
    final row = await (db.select(
      db.inventoryItems,
    )..where((t) => t.id.equals(id))).getSingle();
    expect(row.locationId, isNull);
  });

  test(
    'FK: eliminare un mazzo elimina le righe e libera l’inventario',
    () async {
      final deck = await db
          .into(db.decks)
          .insert(
            DecksCompanion.insert(
              name: 'Atraxa Superfriends',
              format: DeckFormat.commander,
              source: DeckSource.moxfield,
              commanderNames: const Value(["Atraxa, Praetors' Voice"]),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await db
          .into(db.deckEntries)
          .insert(
            DeckEntriesCompanion.insert(
              deckId: deck,
              cardName: 'Cyclonic Rift',
              section: DeckSection.mainboard,
            ),
          );
      final item = await insertItem(deckId: deck);
      final d = await db.select(db.decks).getSingle();
      expect(d.commanderNames, ["Atraxa, Praetors' Voice"]);
      expect(d.protectCards, isTrue);

      await (db.delete(db.decks)..where((t) => t.id.equals(deck))).go();
      expect(await db.select(db.deckEntries).get(), isEmpty);
      final row = await (db.select(
        db.inventoryItems,
      )..where((t) => t.id.equals(item))).getSingle();
      expect(row.deckId, isNull);
    },
  );

  test('FK: eliminare una riga d’inventario elimina gli annunci', () async {
    final item = await insertItem();
    await db
        .into(db.listings)
        .insert(
          ListingsCompanion.insert(
            inventoryItemId: item,
            marketplace: Marketplace.cardtrader,
            price: const Money(3850),
            status: ListingStatus.published,
            createdAt: now,
            updatedAt: now,
          ),
        );
    await db
        .into(db.saleEvents)
        .insert(
          SaleEventsCompanion.insert(
            marketplace: Marketplace.cardtrader,
            inventoryItemId: Value(item),
            cardName: 'Rhystic Study',
            soldAt: now,
          ),
        );
    await (db.delete(db.inventoryItems)..where((t) => t.id.equals(item))).go();
    expect(await db.select(db.listings).get(), isEmpty);
    final sale = await db.select(db.saleEvents).getSingle();
    expect(sale.inventoryItemId, isNull);
    expect(sale.resolved, isFalse);
  });

  test('price_quotes: vincolo unico (fonte, carta, foil)', () async {
    PriceQuotesCompanion q(int trend) => PriceQuotesCompanion.insert(
      source: PriceSource.scryfall,
      cardKey: 'demo-x',
      trend: Value(Money(trend)),
      fetchedAt: now,
    );
    await db.into(db.priceQuotes).insert(q(100));
    expect(
      () => db.into(db.priceQuotes).insert(q(200)),
      throwsA(isA<SqliteException>()),
    );
    await db
        .into(db.priceQuotes)
        .insert(q(300).copyWith(foil: const Value(true)));
    expect(await db.select(db.priceQuotes).get(), hasLength(2));
  });

  test('tabelle restanti accettano righe', () async {
    await db
        .into(db.cardNames)
        .insert(
          CardNamesCompanion.insert(name: 'Fulmine', normalized: 'fulmine'),
        );
    await db
        .into(db.cardSets)
        .insert(
          CardSetsCompanion.insert(
            code: 'wot',
            name: 'Enchanting Tales',
            fetchedAt: now,
          ),
        );
    await db
        .into(db.cardmarketPriceGuide)
        .insert(
          CardmarketPriceGuideCompanion.insert(
            idProduct: const Value(900001),
            trend: const Value(Money(3850)),
            updatedAt: now,
          ),
        );
    await db
        .into(db.cardTraderBlueprints)
        .insert(
          CardTraderBlueprintsCompanion.insert(
            scryfallId: 'demo-x',
            blueprintId: 42,
            fetchedAt: now,
          ),
        );
    await db
        .into(db.aiDeckIdeas)
        .insert(
          AiDeckIdeasCompanion.insert(
            requestJson: '{}',
            ideaJson: '{}',
            createdAt: now,
          ),
        );
    await db
        .into(db.todoDismissals)
        .insert(
          TodoDismissalsCompanion.insert(todoId: 'sales:1', dismissedAt: now),
        );
    expect(await db.select(db.cardNames).get(), hasLength(1));
    expect(await db.select(db.cardmarketPriceGuide).get(), hasLength(1));
    expect(await db.select(db.todoDismissals).get(), hasLength(1));
  });

  test('DriftSettingsStore: get/set/watch/remove', () async {
    final store = DriftSettingsStore(db);
    expect(await store.getString('home.userName'), isNull);
    final values = <String?>[];
    final sub = store.watchString('home.userName').listen(values.add);
    for (final v in ['Davide', 'Marta', null]) {
      await pumpEventQueue();
      await store.setString('home.userName', v);
    }
    await pumpEventQueue();
    await sub.cancel();
    expect(await store.getString('home.userName'), isNull);
    expect(values, containsAllInOrder([null, 'Davide', 'Marta', null]));
  });
}
