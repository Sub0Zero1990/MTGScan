import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';

import '../../fakes/fakes.dart';

ProviderContainer _container([List<Override> overrides = const []]) =>
    createTestContainer(overrides: overrides);

void main() {
  group('DemoData', () {
    test('coerente: id univoci e stampe referenziate', () {
      final ids = DemoData.prints.map((p) => p.scryfallId).toList();
      expect(ids.toSet(), hasLength(ids.length));
      final itemIds = DemoData.inventory.map((i) => i.id).toList();
      expect(itemIds.toSet(), hasLength(itemIds.length));
      for (final i in DemoData.inventory) {
        expect(ids, contains(i.cardPrint.scryfallId));
        if (i.status == ItemStatus.inDeck) expect(i.deckId, isNotNull);
      }
      final deckIds = DemoData.decks.map((d) => d.id).toSet();
      for (final e in DemoData.deckEntries) {
        expect(deckIds, contains(e.deckId));
      }
    });
  });

  group('FakeCatalogRepository', () {
    final catalog = FakeCatalogRepository();

    test('fuzzy, stampe e risoluzioni', () async {
      expect(await catalog.suggestNames('Rhystic Studv'), ['Rhystic Study']);
      expect(await catalog.suggestNames('fulmine'), ['Lightning Bolt']);
      expect(await catalog.printsOfName('Rhystic Study'), hasLength(3));
      expect(
        await catalog.printBySetAndNumber('WOT', '25'),
        DemoData.rhysticStudy,
      );
      expect(
        await catalog.printBySetAndNumber(
          'clb',
          '187',
          language: CardLanguage.it,
        ),
        DemoData.lightningBoltIt,
      );
      expect(await catalog.isKnownCardName('sol ring'), isTrue);
      expect(await catalog.isKnownCardName('Drago Inventato'), isFalse);
      final resolved = await catalog.resolveNames(['Sol Ring', 'Nope']);
      expect(resolved.keys, ['Sol Ring']);
      expect(await catalog.sets(), isNotEmpty);
    });
  });

  group('FakeInventoryRepository', () {
    test('merge delle quantità e stream reattivo', () async {
      final repo = FakeInventoryRepository.empty(clock: () => DemoData.now);
      final draft = InventoryItemDraft(
        cardPrint: DemoData.lightningBoltIt,
        language: CardLanguage.it,
        status: ItemStatus.toSell,
      );
      final emitted = <int>[];
      final sub = repo.watchItems().listen((l) => emitted.add(l.length));
      final a = await repo.addItem(draft);
      final b = await repo.addItem(draft.copyWith(quantity: 2));
      expect(b.id, a.id);
      expect(b.quantity, 3);
      final c = await repo.addItem(draft.copyWith(foil: true));
      expect(c.id, isNot(a.id));
      await pumpEventQueue();
      await sub.cancel();
      expect(emitted.last, 2);
    });

    test('statistiche, filtri, posizioni e quantità', () async {
      final repo = FakeInventoryRepository();
      final stats = await repo.watchStats().first;
      expect(stats.count(ItemStatus.toSell), 6); // 1+1+3+1
      expect(stats.count(ItemStatus.pendingConfirm), 12);
      expect(stats.count(ItemStatus.sold), 1);
      expect(
        stats.totalCards,
        stats.quantityByStatus.values.fold(0, (a, b) => a + b) - 1,
      );

      final inDeck = await repo.getItems(
        const InventoryFilter(statuses: {ItemStatus.inDeck}),
      );
      expect(
        inDeck.map((i) => i.cardPrint.oracleName),
        contains('Cyclonic Rift'),
      );
      final search = await repo.getItems(
        const InventoryFilter(query: 'rhystic'),
      );
      expect(search.single.cardPrint, DemoData.rhysticStudy);
      final byLocation = await repo.getItems(
        InventoryFilter(locationId: DemoData.blueBox.id),
      );
      expect(byLocation, isNotEmpty);

      final counts = await repo.ownedCountsByName();
      expect(counts['lightning bolt'], 3);
      expect(counts.containsKey('sol ring'), isFalse); // venduta

      final bolt = search.isEmpty
          ? null
          : (await repo.getItems(const InventoryFilter(query: 'bolt'))).single;
      await repo.adjustQuantity(bolt!.id, -1);
      expect((await repo.getItem(bolt.id))!.quantity, 2);
      await repo.adjustQuantity(bolt.id, -2);
      expect(await repo.getItem(bolt.id), isNull);

      final loc = await repo.addLocation('Binder 3');
      await repo.deleteLocation(DemoData.blueBox.id);
      expect(
        (await repo.getItems()).where((i) => i.location == DemoData.blueBox),
        isEmpty,
      );
      expect((await repo.getLocations()).map((l) => l.id), contains(loc.id));
    });
  });

  group('prezzi e commissioni', () {
    test('FakePriceService: riferimenti del mockup e strategie', () async {
      final prices = FakePriceService(clock: () => DemoData.now);
      final s = await prices.snapshot(DemoData.rhysticStudy);
      expect(s.trend, const Money(3850));
      expect(s.low, const Money(3600));
      expect(s.avgRecent, const Money(3781));
      expect(
        await prices.suggestedPrice(s, PricingStrategy.market),
        const Money(3850),
      );
      expect(
        (await prices.suggestedPrice(s, PricingStrategy.quick))! < s.low!,
        isTrue,
      );
      expect(
        (await prices.suggestedPrice(s, PricingStrategy.max))! > s.trend!,
        isTrue,
      );
      expect(s.marketplacePrices, {
        Marketplace.cardmarket: const Money(3850),
        Marketplace.cardtrader: const Money(4004),
      });
      expect(s.priceOn(Marketplace.cardtrader), const Money(4004));
      final lp = await prices.snapshot(
        DemoData.rhysticStudy,
        condition: Condition.lightPlayed,
      );
      expect(lp.trend, const Money(2695));
    });

    test('FakeFeeCalculator: netti del mockup e minimo', () async {
      final fees = FakeFeeCalculator();
      final table = await fees.currentTable();
      expect(
        fees.estimate(table, Marketplace.cardtrader, const Money(3850)).net,
        const Money(3540),
      );
      expect(
        fees.estimate(table, Marketplace.cardmarket, const Money(3850)).net,
        const Money(3605),
      );
      expect(
        fees.estimate(table, Marketplace.cardtrader, const Money(10)).net,
        Money.zero,
      );
      expect(
        fees.estimate(table, Marketplace.cardtrader, Money.zero).fee,
        Money.zero,
      );
    });
  });

  group('composizione via provider', () {
    test('piano annunci: totali, esclusioni mazzo e bulk', () async {
      final c = _container();
      final plan = await c
          .read(listingPlannerProvider)
          .watchPlan(PricingStrategy.market)
          .first;
      final rift = plan.lines.firstWhere(
        (l) => l.item.cardPrint.oracleName == 'Cyclonic Rift',
      );
      expect(rift.excluded, isTrue);
      expect(rift.excludedForDeck, 'Atraxa Superfriends');
      expect(plan.bulkLines.map((l) => l.item.cardPrint.oracleName), {
        'Grizzly Bears',
        'Shock',
      });
      final expected = Money.sum(
        [...plan.lines, ...plan.bulkLines].map((l) => l.total),
      );
      expect(plan.total, expected);
      expect(plan.estimatedNet < plan.total, isTrue);
      expect(plan.readyCount, 6 + 18);
    });

    test('protezione mazzi: le copie richieste non si vendono', () async {
      final inventory = FakeInventoryRepository(
        items: [
          InventoryItem(
            id: 1,
            cardPrint: DemoData.monasterySwiftspear,
            language: CardLanguage.en,
            quantity: 5,
            status: ItemStatus.toSell,
            addedAt: DemoData.now,
          ),
        ],
      );
      final c = _container([
        inventoryRepositoryProvider.overrideWithValue(inventory),
      ]);
      final plan = await c
          .read(listingPlannerProvider)
          .watchPlan(PricingStrategy.market)
          .first;
      // Mono-Red Burn richiede 4 Swiftspear: se ne vende 1.
      expect(plan.lines.single.sellableQuantity, 1);
    });

    test('completamento mazzo Atraxa', () async {
      final c = _container();
      final completion = await c
          .read(deckCompletionServiceProvider)
          .watchDeckCompletion(DemoData.atraxaDeckId)
          .first;
      expect(completion.deckId, DemoData.atraxaDeckId);
      expect(completion.missing.map((m) => m.cardName), [
        'Liliana, Dreadhorde General',
        'Deepglow Skate',
        'The Chain Veil',
        "Karn's Bastion",
        'Grateful Apparition',
        'Evolution Sage',
      ]);
      expect(
        completion.costByMarketplace[Marketplace.cardmarket],
        const Money(3510),
      );
      expect(completion.cheapestMarketplace, Marketplace.cardmarket);
      final krenko = await c
          .read(deckCompletionServiceProvider)
          .watchDeckCompletion(DemoData.krenkoDeckId)
          .first;
      expect(krenko.isComplete, isTrue);
    });

    test('voci "Da fare" dalle tre fonti, ordinate', () async {
      final c = _container();
      final sub = c.listen(todoItemsProvider, (_, _) {});
      addTearDown(sub.close);
      final items = await c.read(todoItemsProvider.future);
      expect(items.map((t) => t.kind).toList(), [
        TodoKind.confirmScans,
        TodoKind.removeListing,
        TodoKind.deckMissing,
        TodoKind.deckMissing,
      ]);
      expect(items.first.title, '12 carte da confermare');
      expect(items[1].title, 'Sol Ring venduta su CardTrader');
      expect(items[1].subtitle, 'Rimuovila da Cardmarket');
      expect(items[2].title, 'Atraxa Superfriends');
      expect(items[2].subtitle, '6 carte mancanti');
      for (final t in items) {
        expect(t.route, isNotNull);
      }
    });

    test('vendita risolta → il to-do sparisce', () async {
      final c = _container();
      final sub = c.listen(todoItemsProvider, (_, _) {});
      addTearDown(sub.close);
      await c.read(todoItemsProvider.future);
      await c.read(salesRepositoryProvider).markResolved(1);
      await pumpEventQueue();
      final items = c.read(todoItemsProvider).requireValue;
      expect(items.where((t) => t.kind == TodoKind.removeListing), isEmpty);
    });
  });

  group('altri fake', () {
    test('deck repository: crea, protezioni, elimina', () async {
      final repo = FakeDeckRepository(decks: const [], entries: const []);
      final deck = await repo.createDeck(const DeckDraft(name: 'Test'), const [
        DeckEntryDraft(cardName: 'Sol Ring'),
        DeckEntryDraft(cardName: 'Sol Ring', quantity: 2),
        DeckEntryDraft(cardName: 'Shock', section: DeckSection.sideboard),
      ]);
      final req = await repo.protectedRequirements();
      expect(req['sol ring']!.quantity, 3);
      expect(req['sol ring']!.deckNames, ['Test']);
      expect(req.containsKey('shock'), isFalse);
      await repo.updateDeck(deck.copyWith(protectCards: false));
      expect(await repo.protectedRequirements(), isEmpty);
      await repo.deleteDeck(deck.id);
      expect(await repo.getEntries(deck.id), isEmpty);
    });

    test('deck importer minimale', () {
      final r = FakeDeckImporter().parseText(
        'Commander\n1 Atraxa, Praetors\' Voice\nDeck\n4x Lightning Bolt\n???',
      );
      expect(r.entries, hasLength(2));
      expect(r.entries.first.section, DeckSection.commander);
      expect(r.cardCount, 5);
      expect(r.unparsedLines, ['???']);
    });

    test('CardTrader, export Cardmarket, vendite, annunci', () async {
      final ct = FakeCardTraderClient(connected: false);
      expect(await ct.isConnected(), isFalse);
      await ct.connect('tok');
      expect((await ct.info()).username, 'demo');
      final req = ListingRequest(
        inventoryItemId: 1,
        cardPrint: DemoData.rhysticStudy,
        language: CardLanguage.en,
        condition: Condition.nearMint,
        quantity: 1,
        price: const Money(3850),
      );
      final preview = await ct.previewListings([req]);
      expect(preview.payload, contains('Near Mint'));
      final results = await ct.publishListings([req]);
      expect(results.single.success, isTrue);
      expect(await ct.ordersSince(DateTime(2000)), hasLength(1));

      final csv = FakeCardmarketExporter().exportStock([req]);
      expect(csv.rowCount, 1);
      expect(csv.content, contains('Rhystic Study'));

      final listings = FakeListingRepository();
      final saved = await listings.saveListing(
        Listing(
          id: 0,
          inventoryItemId: 1,
          marketplace: Marketplace.cardtrader,
          price: const Money(3850),
          createdAt: DemoData.now,
          updatedAt: DemoData.now,
        ),
      );
      await listings.updateStatus(saved.id, ListingStatus.published);
      expect(
        (await listings.listingsForItem(1)).single.status,
        ListingStatus.published,
      );
    });

    test('AI: connessione e idee filtrate per budget', () async {
      final conn = FakeAiConnectionService(connected: false);
      await conn.connect();
      expect((await conn.status()).connected, isTrue);
      expect((await conn.models()).where((m) => m.recommended), hasLength(1));
      final ideas = await FakeAiDeckAdvisor().suggestIdeas(
        const DeckIdeaRequest(maxCostToComplete: Money(3000)),
      );
      expect(ideas.map((i) => i.title), [
        'Tatyova, Benthic Druid',
        'Zada, Hedron Grinder',
      ]);
    });

    test('recognizer pilotabile senza timer', () async {
      final r = FakeCardRecognizer();
      final got = <RecognizedCard>[];
      final sub = r.recognitions.listen(got.add);
      await r.start();
      r.emitNext();
      await r.setTorch(enabled: true);
      await pumpEventQueue();
      expect(got.single.best, DemoData.rhysticStudy);
      expect(r.torchEnabled, isTrue);
      await sub.cancel();
      await r.dispose();
      expect(r.isRunning, isFalse);
    });

    test('secure store e settings', () async {
      final SecureStore s = FakeSecureStore();
      await s.write(SecureKeys.cardTraderToken, 'x');
      expect(await s.read(SecureKeys.cardTraderToken), 'x');
      await s.delete(SecureKeys.cardTraderToken);
      expect(await s.read(SecureKeys.cardTraderToken), isNull);
      final settings = FakeSettingsStore();
      await settings.setString(SettingsKeys.userName, 'Davide');
      expect(await settings.watchString(SettingsKeys.userName).first, 'Davide');
    });
  });
}
