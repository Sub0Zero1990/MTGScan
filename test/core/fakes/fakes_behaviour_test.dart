import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/router/routes.dart';
import 'package:mtg_scanner/core/utils/text.dart';

import '../../fakes/fakes.dart';

/// Comportamenti dei fake che le implementazioni reali devono replicare
/// (merge, reattività degli stream). Servono anche come specifica eseguibile
/// dei contratti per i package A–H.
void main() {
  InventoryItemDraft draft(
    CardPrint p, {
    ItemStatus status = ItemStatus.toSell,
    int quantity = 1,
    int? deckId,
  }) => InventoryItemDraft(
    cardPrint: p,
    language: p.lang,
    status: status,
    quantity: quantity,
    deckId: deckId,
  );

  group('InventoryRepository: merge in modifica', () {
    test('Conferma carta: pendingConfirm → toSell si fonde con la riga '
        'identica, la riga confermata sopravvive', () async {
      final repo = FakeInventoryRepository.empty(clock: () => DemoData.now);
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
      expect(repo.items, hasLength(1));
      expect(await repo.getItem(existing.id), isNull);
    });

    test('setStatus fa lo stesso merge e restituisce la riga', () async {
      final repo = FakeInventoryRepository.empty(clock: () => DemoData.now);
      await repo.addItem(draft(DemoData.solRing, status: ItemStatus.toKeep));
      final b = await repo.addItem(draft(DemoData.solRing));
      final merged = await repo.setStatus(b.id, ItemStatus.toKeep);
      expect(merged!.quantity, 2);
      expect(merged.id, b.id);
      expect(repo.items.single.id, b.id);
      expect(await repo.setStatus(999, ItemStatus.toKeep), isNull);
    });

    test('nessun merge tra mazzi diversi', () async {
      final repo = FakeInventoryRepository.empty(clock: () => DemoData.now);
      final a = await repo.addItem(
        draft(DemoData.solRing, status: ItemStatus.inDeck, deckId: 1),
      );
      final b = await repo.addItem(
        draft(DemoData.solRing, status: ItemStatus.inDeck, deckId: 2),
      );
      expect(b.id, isNot(a.id));
      final moved = await repo.updateItem(b.copyWith(deckId: 1));
      expect(moved.quantity, 2);
      expect(repo.items.single.deckId, 1);
    });

    test('updateItem senza merge e riga inesistente', () async {
      final repo = FakeInventoryRepository.empty(clock: () => DemoData.now);
      final a = await repo.addItem(draft(DemoData.solRing));
      final updated = await repo.updateItem(
        a.copyWith(askingPrice: const Money(199), page: 3),
      );
      expect(updated.askingPrice, const Money(199));
      expect(updated.quantity, 1);
      expect(
        () => repo.updateItem(a.copyWith(id: 999)),
        throwsA(isA<StateError>()),
      );
    });

    test('vendita parziale: adjustQuantity + addItem(sold)', () async {
      final repo = FakeInventoryRepository.empty(clock: () => DemoData.now);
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
    });
  });

  test('BackupService fake: export → import ripristina i dati', () async {
    final repo = FakeInventoryRepository(clock: () => DemoData.now);
    final backup = FakeBackupService(repo);
    final json = await backup.exportJson();
    final before = await repo.watchStats().first;

    for (final i in await repo.getItems()) {
      await repo.deleteItem(i.id);
    }
    expect((await repo.watchStats().first).totalCards, 0);

    await backup.importJson(json);
    final after = await repo.watchStats().first;
    expect(after.quantityByStatus, before.quantityByStatus);
    expect(
      (await repo.getLocations()).map((l) => l.name).toSet(),
      DemoData.locations.map((l) => l.name).toSet(),
    );
    final bolt = (await repo.getItems(const InventoryFilter(query: 'bolt')))
        .single;
    expect(bolt.location?.name, DemoData.blueBox.name);

    expect(() => backup.importJson('non json'), throwsFormatException);
    expect(() => backup.importJson('{"x":1}'), throwsFormatException);
  });

  group('DeckRepository: requisiti reattivi', () {
    test('watchProtectedRequirements segue liste e protezione', () async {
      final repo = FakeDeckRepository(decks: const [], entries: const []);
      final seen = <Map<String, DeckRequirement>>[];
      final sub = repo.watchProtectedRequirements().listen(seen.add);
      await pumpEventQueue();
      expect(seen.last, isEmpty);

      final deck = await repo.createDeck(const DeckDraft(name: 'A'), const [
        DeckEntryDraft(cardName: 'Sol Ring'),
      ]);
      await pumpEventQueue();
      expect(seen.last['sol ring']!.quantity, 1);

      await repo.replaceEntries(deck.id, const [
        DeckEntryDraft(cardName: 'Sol Ring', quantity: 2),
      ]);
      await pumpEventQueue();
      expect(seen.last['sol ring']!.quantity, 2);

      // Più mazzi: vale il massimo, con tutti i nomi.
      await repo.createDeck(const DeckDraft(name: 'B'), const [
        DeckEntryDraft(cardName: 'sol ring', quantity: 1),
      ]);
      await pumpEventQueue();
      expect(seen.last['sol ring']!.quantity, 2);
      expect(seen.last['sol ring']!.deckNames, ['A', 'B']);

      await repo.updateDeck(deck.copyWith(protectCards: false));
      await pumpEventQueue();
      expect(seen.last['sol ring']!.quantity, 1);
      expect(await repo.protectedRequirements(), seen.last);
      await sub.cancel();
    });

    test('matching per prima faccia delle carte a due facce', () async {
      final repo = FakeDeckRepository(decks: const [], entries: const []);
      await repo.createDeck(const DeckDraft(name: 'A'), const [
        DeckEntryDraft(cardName: 'Delver of Secrets'),
      ]);
      final req = await repo.protectedRequirements();
      expect(
        req.containsKey(
          cardNameKey('Delver of Secrets // Insectile Aberration'),
        ),
        isTrue,
      );
    });
  });

  group('composizione reattiva via provider', () {
    test(
      'to-do mazzi: un mazzo aggiunto dopo appare (no asyncExpand)',
      () async {
        final c = createTestContainer();
        final sub = c.listen(todoItemsProvider, (_, _) {});
        addTearDown(sub.close);
        await c.read(todoItemsProvider.future);
        int deckTodos() => c
            .read(todoItemsProvider)
            .requireValue
            .where((t) => t.kind == TodoKind.deckMissing)
            .length;
        expect(deckTodos(), 2);

        final deck = await c.read(deckRepositoryProvider).createDeck(
          const DeckDraft(name: 'Nuovo'),
          const [DeckEntryDraft(cardName: 'Liliana, Dreadhorde General')],
        );
        await pumpEventQueue();
        expect(deckTodos(), 3);
        final todo = c
            .read(todoItemsProvider)
            .requireValue
            .firstWhere((t) => t.id == 'decks:${deck.id}');
        expect(todo.route, AppRoutes.deck(deck.id));
        expect(todo.subtitle, '1 carta mancante');

        await c.read(deckRepositoryProvider).deleteDeck(deck.id);
        await pumpEventQueue();
        expect(deckTodos(), 2);
      },
    );

    test('to-do mazzi: comprare la carta mancante chiude la voce', () async {
      final c = createTestContainer();
      final sub = c.listen(todoItemsProvider, (_, _) {});
      addTearDown(sub.close);
      await c.read(todoItemsProvider.future);
      final deck = await c.read(deckRepositoryProvider).createDeck(
        const DeckDraft(name: 'Uno'),
        const [DeckEntryDraft(cardName: 'Evolution Sage')],
      );
      await pumpEventQueue();
      bool has() => c
          .read(todoItemsProvider)
          .requireValue
          .any((t) => t.id == 'decks:${deck.id}');
      expect(has(), isTrue);
      await c
          .read(inventoryRepositoryProvider)
          .addItem(draft(DemoData.evolutionSage, status: ItemStatus.toKeep));
      await pumpEventQueue();
      expect(has(), isFalse);
    });

    test('completamento: si aggiorna con l\'inventario e usa i prezzi per '
        'marketplace di PriceService', () async {
      final c = createTestContainer();
      final values = <DeckCompletion>[];
      final sub = c
          .read(deckCompletionServiceProvider)
          .watchDeckCompletion(DemoData.atraxaDeckId)
          .listen(values.add);
      await pumpEventQueue();
      final first = values.last;
      expect(first.missingCount, 6);
      // CardTrader = +4% nel fake prezzi.
      expect(
        first.costByMarketplace[Marketplace.cardtrader]! >
            first.costByMarketplace[Marketplace.cardmarket]!,
        isTrue,
      );
      expect(
        first.missing.first.unitPrice[Marketplace.cardmarket],
        DemoData.liliana.priceEur,
      );

      await c
          .read(inventoryRepositoryProvider)
          .addItem(draft(DemoData.liliana, status: ItemStatus.toKeep));
      await pumpEventQueue();
      expect(values.last.missingCount, 5);
      expect(values.last.ownedCount, first.ownedCount + 1);
      await sub.cancel();
    });

    test(
      'piano annunci: reagisce a mazzi, commissioni e moltiplicatori',
      () async {
        final c = createTestContainer();
        final plans = <SellPlan>[];
        final sub = c
            .read(listingPlannerProvider)
            .watchPlan(PricingStrategy.market)
            .listen(plans.add);
        await pumpEventQueue();
        SellPlanLine rhystic() => plans.last.lines.firstWhere(
          (l) => l.item.cardPrint.oracleName == 'Rhystic Study',
        );
        expect(rhystic().excluded, isFalse);
        final total0 = plans.last.total;

        // Un nuovo mazzo protetto che chiede Rhystic Study la esclude.
        await c.read(deckRepositoryProvider).createDeck(
          const DeckDraft(name: 'Blu'),
          const [DeckEntryDraft(cardName: 'Rhystic Study')],
        );
        await pumpEventQueue();
        expect(rhystic().excluded, isTrue);
        expect(rhystic().excludedForDeck, 'Blu');
        expect(rhystic().reservedQuantity, 1);
        expect(plans.last.total, total0 - const Money(3850));

        // Commissioni a zero: netto = totale.
        await c
            .read(feeCalculatorProvider)
            .saveTable(
              const FeeTable(
                fees: {
                  Marketplace.cardtrader: MarketplaceFee(
                    marketplace: Marketplace.cardtrader,
                    percentBp: 0,
                  ),
                  Marketplace.cardmarket: MarketplaceFee(
                    marketplace: Marketplace.cardmarket,
                    percentBp: 0,
                  ),
                },
              ),
            );
        await pumpEventQueue();
        expect(plans.last.estimatedNet, plans.last.total);

        // Moltiplicatori: EX al 50% abbassa Smothering Tithe (EX).
        final tithe0 = plans.last.lines
            .firstWhere(
              (l) => l.item.cardPrint.oracleName == 'Smothering Tithe',
            )
            .unitPrice;
        await c
            .read(priceServiceProvider)
            .saveConditionMultipliers(
              ConditionMultipliers(
                basisPoints: Map.of(kDefaultConditionMultipliers)
                  ..[Condition.excellent] = 5000,
              ),
            );
        await pumpEventQueue();
        final tithe1 = plans.last.lines
            .firstWhere(
              (l) => l.item.cardPrint.oracleName == 'Smothering Tithe',
            )
            .unitPrice;
        expect(tithe1 < tithe0, isTrue);
        await sub.cancel();
      },
    );

    test('piano annunci: riserva parziale per i mazzi', () async {
      final inventory = FakeInventoryRepository(
        items: [
          InventoryItem(
            id: 1,
            cardPrint: DemoData.lightningBoltIt,
            language: CardLanguage.it,
            quantity: 3,
            status: ItemStatus.toSell,
            addedAt: DemoData.now,
          ),
        ],
      );
      final decks = FakeDeckRepository(
        decks: [
          Deck(
            id: 1,
            name: 'Burn',
            createdAt: DemoData.now,
            updatedAt: DemoData.now,
          ),
        ],
        entries: const [
          DeckEntry(id: 1, deckId: 1, cardName: 'Lightning Bolt'),
        ],
      );
      final c = createTestContainer(
        overrides: [
          inventoryRepositoryProvider.overrideWithValue(inventory),
          deckRepositoryProvider.overrideWithValue(decks),
        ],
      );
      final plan = await c
          .read(listingPlannerProvider)
          .watchPlan(PricingStrategy.market)
          .first;
      final line = plan.lines.single;
      expect(line.sellableQuantity, 2);
      expect(line.reservedQuantity, 1);
      expect(line.reservedForDecks, ['Burn']);
      expect(line.excludedForDeck, isNull);
      expect(line.excluded, isFalse);
      expect(line.total, const Money(240));
      expect(plan.readyCount, 2);
    });
  });

  group('helper di test', () {
    test('mergeOverrides: l\'ultimo override dello stesso provider vince', () {
      final a = FakeInventoryRepository.empty();
      final b = FakeInventoryRepository.empty();
      final merged = mergeOverrides([
        inventoryRepositoryProvider.overrideWithValue(a),
        catalogRepositoryProvider.overrideWithValue(FakeCatalogRepository()),
        inventoryRepositoryProvider.overrideWithValue(b),
      ]);
      expect(merged, hasLength(2));
      final c = createTestContainer(overrides: merged);
      expect(c.read(inventoryRepositoryProvider), same(b));
    });

    test('fakeServiceOverrides copre ogni provider di servizio', () {
      final c = createTestContainer();
      final services = <Object>[
        c.read(catalogRepositoryProvider),
        c.read(inventoryRepositoryProvider),
        c.read(backupServiceProvider),
        c.read(priceServiceProvider),
        c.read(feeCalculatorProvider),
        c.read(cardTraderClientProvider),
        c.read(cardmarketExporterProvider),
        c.read(listingPlannerProvider),
        c.read(listingRepositoryProvider),
        c.read(salesRepositoryProvider),
        c.read(deckRepositoryProvider),
        c.read(deckCompletionServiceProvider),
        c.read(deckImporterProvider),
        c.read(aiConnectionServiceProvider),
        c.read(aiDeckAdvisorProvider),
        c.read(secureStoreProvider),
        c.read(settingsStoreProvider),
        c.read(cardRecognizerProvider),
      ];
      for (final s in services) {
        expect(s.runtimeType.toString(), startsWith('Fake'), reason: '$s');
      }
      expect(fakeServiceOverrides(), hasLength(services.length - 1));
    });
  });

  test('CatalogRepository.localCardName: solo match sicuri, anche nomi '
      'stampati', () async {
    final catalog = FakeCatalogRepository();
    expect(await catalog.localCardName('Rhystic Studv'), 'Rhystic Study');
    expect(await catalog.localCardName('Fulmine'), 'Lightning Bolt');
    expect(await catalog.localCardName('Booster Night Alpha'), isNull);
    expect(await catalog.localCardName('Rh'), isNull);
  });

  test('FakeCardRecognizer: nessun evento dopo dispose', () async {
    final r = FakeCardRecognizer();
    final got = <RecognizedCard>[];
    final sub = r.recognitions.listen(got.add);
    await r.start();
    r.emitNext();
    await pumpEventQueue();
    await r.dispose();
    r.emitNext(); // non lancia
    await pumpEventQueue();
    expect(got, hasLength(1));
    await sub.cancel();
  });

  test('FakeCardRecognizer: più carte insieme, una per evento', () async {
    final r = FakeCardRecognizer();
    final got = <RecognizedCard>[];
    final sub = r.recognitions.listen(got.add);
    await r.start();
    r.emitAll([DemoData.rhysticStudy, DemoData.solRing]);
    await pumpEventQueue();
    expect(got.map((c) => c.best), [DemoData.rhysticStudy, DemoData.solRing]);
    await sub.cancel();
    await r.dispose();
  });

  test('FakeCardRecognizer: health solo sui cambiamenti, ok a stop', () async {
    final r = FakeCardRecognizer();
    final seen = <RecognizerHealth>[];
    final sub = r.healthChanges.listen(seen.add);
    await r.start();
    expect(r.health, RecognizerHealth.ok);
    r
      ..setHealth(RecognizerHealth.textRecognitionFailing)
      ..setHealth(RecognizerHealth.textRecognitionFailing);
    await pumpEventQueue();
    expect(r.health, RecognizerHealth.textRecognitionFailing);
    expect(r.health.isOk, isFalse);
    await r.stop();
    await pumpEventQueue();
    expect(r.health, RecognizerHealth.ok);
    expect(seen, [
      RecognizerHealth.textRecognitionFailing,
      RecognizerHealth.ok,
    ]);
    await r.dispose();
    r.setHealth(RecognizerHealth.noFrames); // non lancia dopo dispose
    await sub.cancel();
  });

  test(
    'FakeSettingsStore: watch emette solo i cambiamenti della chiave',
    () async {
      final s = FakeSettingsStore();
      final seen = <String?>[];
      final sub = s.watchString('a').listen(seen.add);
      await pumpEventQueue();
      await s.setString('a', '1');
      await s.setString('b', 'x');
      await s.setString('a', '1');
      await s.setString('a', null);
      await pumpEventQueue();
      expect(seen, [null, '1', null]);
      await sub.cancel();
    },
  );

  test('stream dei fake: più ascoltatori indipendenti', () async {
    final repo = FakeInventoryRepository.empty(clock: () => DemoData.now);
    final a = <int>[];
    final b = <int>[];
    final s1 = repo.watchItems().listen((l) => a.add(l.length));
    await repo.addItem(draft(DemoData.solRing));
    final s2 = repo.watchItems().listen((l) => b.add(l.length));
    await pumpEventQueue();
    await repo.addItem(draft(DemoData.shock));
    await pumpEventQueue();
    expect(a, [0, 1, 2]);
    expect(b, [1, 2]);
    await s1.cancel();
    await s2.cancel();
  });

  test('SalesRepository.recordSale è idempotente su marketplace + ordine + '
      'nome carta (come DriftSalesRepository)', () async {
    final repo = FakeSalesRepository(sales: const []);
    SaleEvent sale(String card, {String? order = 'CT-1'}) => SaleEvent(
      id: 0,
      marketplace: Marketplace.cardtrader,
      externalOrderId: order,
      cardName: card,
      soldAt: DemoData.now,
    );
    final first = await repo.recordSale(sale('Sol Ring'));
    final again = await repo.recordSale(sale('Sol Ring'));
    expect(again.id, first.id);
    final other = await repo.recordSale(sale('Rhystic Study'));
    expect(other.id, isNot(first.id));
    // Senza id d'ordine (vendita Cardmarket segnata a mano) non si deduplica.
    final m1 = await repo.recordSale(sale('Sol Ring', order: null));
    final m2 = await repo.recordSale(sale('Sol Ring', order: null));
    expect(m2.id, isNot(m1.id));
    expect(await repo.watchSales().first, hasLength(4));
  });
}
