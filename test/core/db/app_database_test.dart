import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/db/app_database.dart';
import 'package:mtg_scanner/core/db/converters.dart';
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
      containsAll([
        'idx_cached_cards_name',
        'idx_cached_cards_set_number',
        'idx_card_names_normalized',
        'idx_card_names_oracle',
        'idx_inventory_status',
        'idx_inventory_card_name',
        'idx_inventory_scryfall',
        'idx_inventory_location',
        'idx_inventory_deck',
        'idx_deck_entries_deck',
        'idx_listings_item',
        'idx_listings_external',
        'idx_sale_events_order',
        'idx_sale_events_resolved',
      ]),
    );
  });

  test(
    'PRAGMA foreign_keys attivo: FK verso righe inesistenti rifiutate',
    () async {
      final fk = await db.customSelect('PRAGMA foreign_keys').getSingle();
      expect(fk.read<int>('foreign_keys'), 1);
      expect(
        () => db
            .into(db.deckEntries)
            .insert(
              DeckEntriesCompanion.insert(
                deckId: 999,
                cardName: 'Sol Ring',
                section: DeckSection.mainboard,
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
      expect(
        () => db
            .into(db.listings)
            .insert(
              ListingsCompanion.insert(
                inventoryItemId: 999,
                marketplace: Marketplace.cardtrader,
                price: const Money(1),
                status: ListingStatus.draft,
                createdAt: now,
                updatedAt: now,
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    },
  );

  test('card_names: chiave (nome, lingua), lingua di default en', () async {
    await db
        .into(db.cardNames)
        .insert(
          CardNamesCompanion.insert(name: 'Sol Ring', normalized: 'sol ring'),
        );
    // Lo stesso nome stampato in due lingue e un nome stampato uguale a un
    // nome oracle non collidono.
    for (final lang in [CardLanguage.it, CardLanguage.es]) {
      await db
          .into(db.cardNames)
          .insert(
            CardNamesCompanion.insert(
              name: 'Sol Ring',
              normalized: 'sol ring',
              lang: Value(lang),
              oracleName: const Value('Sol Ring'),
            ),
          );
    }
    final rows = await db.select(db.cardNames).get();
    expect(rows, hasLength(3));
    expect(
      rows.where((r) => r.oracleName == null).single.lang,
      CardLanguage.en,
    );
    expect(
      () => db
          .into(db.cardNames)
          .insert(
            CardNamesCompanion.insert(
              name: 'Sol Ring',
              normalized: 'sol ring',
              lang: const Value(CardLanguage.it),
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
  });

  test(
    'seed commissioni idempotente e coerente con FeeTable.defaults',
    () async {
      await db.seedDefaults();
      final fees = await db.select(db.marketplaceFees).get();
      expect(fees, hasLength(Marketplace.values.length));
      for (final f in fees) {
        final def = FeeTable.defaults.of(f.marketplace);
        expect(f.percentBp, def.percentBp);
        expect(f.fixedFee, def.fixed);
        expect(f.minFee, def.minFee);
      }
    },
  );

  test(
    'chiavi primarie testuali: cache carte, blueprint, impostazioni',
    () async {
      Future<void> blueprint(int id) => db
          .into(db.cardTraderBlueprints)
          .insert(
            CardTraderBlueprintsCompanion.insert(
              scryfallId: 'demo-x',
              blueprintId: id,
              fetchedAt: now,
            ),
          );
      await blueprint(1);
      expect(() => blueprint(2), throwsA(isA<SqliteException>()));
      await db
          .into(db.cardTraderBlueprints)
          .insertOnConflictUpdate(
            CardTraderBlueprintsCompanion.insert(
              scryfallId: 'demo-x',
              blueprintId: 3,
              fetchedAt: now,
            ),
          );
      expect(
        (await db.select(db.cardTraderBlueprints).getSingle()).blueprintId,
        3,
      );
    },
  );

  test('DateTime salvati come testo ISO: millisecondi preservati', () async {
    // build.yaml: store_date_time_values_as_text: true. In modalità
    // "secondi" due scansioni a raffica nello stesso secondo avrebbero lo
    // stesso addedAt e un ordinamento instabile.
    final t1 = DateTime(2026, 11, 20, 18, 0, 0, 123);
    final t2 = t1.add(const Duration(milliseconds: 1));
    for (final t in [t1, t2]) {
      await db
          .into(db.inventoryItems)
          .insert(
            InventoryItemsCompanion.insert(
              scryfallId: 'demo-x',
              cardName: 'X',
              printJson: '{}',
              language: CardLanguage.en,
              condition: Condition.nearMint,
              status: ItemStatus.pendingConfirm,
              addedAt: t,
              updatedAt: t,
            ),
          );
    }
    final rows = await (db.select(
      db.inventoryItems,
    )..orderBy([(t) => OrderingTerm.desc(t.addedAt)])).get();
    expect(rows.map((r) => r.addedAt), [t2, t1]);
    final utc = DateTime.utc(2026, 1, 2, 3, 4, 5, 6);
    await db
        .into(db.cardSets)
        .insert(CardSetsCompanion.insert(code: 'x', name: 'X', fetchedAt: utc));
    final set = await db.select(db.cardSets).getSingle();
    expect(set.fetchedAt.isAtSameMomentAs(utc), isTrue);
  });

  test('converter: set di marketplace vuoto e ordinato, colori', () async {
    const conv = MarketplaceSetConverter();
    expect(conv.toSql({}), '');
    expect(conv.fromSql(''), isEmpty);
    expect(
      conv.toSql({Marketplace.cardmarket, Marketplace.cardtrader}),
      'cardmarket,cardtrader',
    );
    expect(conv.fromSql(conv.toSql({Marketplace.cardtrader})), {
      Marketplace.cardtrader,
    });
    const colors = MtgColorsConverter();
    expect(colors.toSql([MtgColor.green, MtgColor.white]), 'WG');
    expect(colors.fromSql(''), isEmpty);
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
