import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/marketplace/application/listing_planner.dart';
import 'package:mtg_scanner/features/marketplace/application/stream_first.dart';

import '../../fakes/fakes.dart';

/// Planner reale sopra i fake delle altre aree (WP-C, WP-D, WP-F).
ReactiveListingPlanner plannerOn({
  FakeInventoryRepository? inventory,
  FakeDeckRepository? decks,
  FakePriceService? prices,
  FakeFeeCalculator? fees,
}) => ReactiveListingPlanner(
  inventory: inventory ?? FakeInventoryRepository(clock: () => DemoData.now),
  prices: prices ?? FakePriceService(clock: () => DemoData.now),
  decks: decks ?? FakeDeckRepository(clock: () => DemoData.now),
  fees: fees ?? FakeFeeCalculator(),
);

InventoryItem item(
  int id,
  CardPrint p, {
  int quantity = 1,
  ItemStatus status = ItemStatus.toSell,
  int minutesAgo = 0,
  int? deckId,
  Money? askingPrice,
  Set<Marketplace> sellOn = kDefaultSellOn,
  Condition condition = Condition.nearMint,
}) => InventoryItem(
  id: id,
  cardPrint: p,
  language: p.lang,
  quantity: quantity,
  status: status,
  deckId: deckId,
  askingPrice: askingPrice,
  sellOn: sellOn,
  condition: condition,
  addedAt: DemoData.now.subtract(Duration(minutes: minutesAgo)),
);

Deck deck(int id, String name) =>
    Deck(id: id, name: name, createdAt: DemoData.now, updatedAt: DemoData.now);

void main() {
  test('stessa semantica del fake sui dati demo, per ogni strategia', () async {
    for (final strategy in PricingStrategy.values) {
      final inventory = FakeInventoryRepository(clock: () => DemoData.now);
      final decks = FakeDeckRepository(clock: () => DemoData.now);
      final prices = FakePriceService(clock: () => DemoData.now);
      final fees = FakeFeeCalculator();
      final real = await firstValue(
        ReactiveListingPlanner(
          inventory: inventory,
          prices: prices,
          decks: decks,
          fees: fees,
        ).watchPlan(strategy),
      );
      final fake = await firstValue(
        FakeListingPlanner(
          inventory: inventory,
          prices: prices,
          decks: decks,
          fees: fees,
        ).watchPlan(strategy),
      );
      expect(real, fake, reason: strategy.name);
    }
  });

  test('dati demo: righe, esclusioni dei mazzi, lotto bulk e totali', () async {
    final plan = await firstValue(
      plannerOn().watchPlan(PricingStrategy.market),
    );
    SellPlanLine line(String name) =>
        plan.lines.firstWhere((l) => l.item.cardPrint.oracleName == name);

    expect(line('Rhystic Study').unitPrice, const Money(3850));
    expect(line('Rhystic Study').excluded, isFalse);
    // Riga inDeck: "Esclusa · Serve ad Atraxa Superfriends".
    expect(line('Cyclonic Rift').excludedForDeck, 'Atraxa Superfriends');
    expect(line('Cyclonic Rift').reservedQuantity, 1);
    expect(line('Cyclonic Rift').total, Money.zero);
    // toKeep non compare; venduta e da confermare nemmeno.
    expect(
      plan.lines.map((l) => l.item.cardPrint.oracleName),
      isNot(anyOf(contains('Lightning Greaves'), contains('Sol Ring'))),
    );
    // Lotto bulk: 10 Grizzly Bears + 8 Shock = 18 carte sotto 0,10 €.
    expect(plan.bulkCount, 18);
    expect(plan.bulkThreshold, const Money(10));
    final ready = plan.lines
        .where((l) => !l.excluded)
        .fold(0, (s, l) => s + l.sellableQuantity);
    expect(plan.readyCount, ready + 18);
    final total = Money.sum(
      [...plan.lines, ...plan.bulkLines].map((l) => l.total),
    );
    expect(plan.total, total);
    expect(plan.estimatedNet < plan.total, isTrue);
  });

  test('protezione mazzi: le copie richieste non si vendono mai', () async {
    final inventory = FakeInventoryRepository(
      items: [item(1, DemoData.rhysticStudy, quantity: 2)],
      clock: () => DemoData.now,
    );
    final decks = FakeDeckRepository(
      decks: [deck(1, 'Blu')],
      entries: const [
        DeckEntry(id: 1, deckId: 1, cardName: 'Rhystic Study', quantity: 2),
      ],
    );
    final plan = await firstValue(
      plannerOn(
        inventory: inventory,
        decks: decks,
      ).watchPlan(PricingStrategy.market),
    );
    final l = plan.lines.single;
    expect(l.excluded, isTrue);
    expect(l.excludedForDeck, 'Blu');
    expect(l.sellableQuantity, 0);
    expect(l.reservedQuantity, 2);
    expect(plan.total, Money.zero);
    expect(plan.readyCount, 0);
  });

  test(
    'riserva parziale dalle righe più vecchie; toKeep/inDeck coprono',
    () async {
      final inventory = FakeInventoryRepository(
        items: [
          item(1, DemoData.lightningBoltIt, quantity: 3, minutesAgo: 1),
          item(
            2,
            DemoData.lightningBoltIt,
            quantity: 2,
            minutesAgo: 10,
            condition: Condition.excellent,
          ),
          item(3, DemoData.goblinGuide, quantity: 4, minutesAgo: 5),
          item(4, DemoData.goblinGuide, status: ItemStatus.toKeep),
        ],
        clock: () => DemoData.now,
      );
      final decks = FakeDeckRepository(
        decks: [deck(1, 'Burn'), deck(2, 'Altro Burn')],
        entries: const [
          DeckEntry(id: 1, deckId: 1, cardName: 'Lightning Bolt', quantity: 3),
          DeckEntry(id: 2, deckId: 2, cardName: 'Lightning Bolt', quantity: 1),
          DeckEntry(id: 3, deckId: 1, cardName: 'Goblin Guide', quantity: 2),
        ],
      );
      final plan = await firstValue(
        plannerOn(
          inventory: inventory,
          decks: decks,
        ).watchPlan(PricingStrategy.market),
      );
      SellPlanLine byId(int id) =>
          [...plan.lines, ...plan.bulkLines].firstWhere((l) => l.item.id == id);
      // Richieste: max(3, 1) = 3 Lightning Bolt. La riga 2 (più vecchia)
      // trattiene 2 copie, la riga 1 la terza.
      expect(byId(2).reservedQuantity, 2);
      expect(byId(2).excluded, isTrue);
      expect(byId(2).excludedForDeck, 'Burn');
      expect(byId(1).reservedQuantity, 1);
      expect(byId(1).sellableQuantity, 2);
      expect(byId(1).reservedForDecks, ['Burn', 'Altro Burn']);
      expect(byId(1).excludedForDeck, isNull);
      expect(byId(1).total, const Money(240));
      // Goblin Guide: 2 richieste, 1 già toKeep → 1 trattenuta su 4.
      expect(byId(3).reservedQuantity, 1);
      expect(byId(3).sellableQuantity, 3);
      expect(plan.lines.any((l) => l.item.id == 4), isFalse);
    },
  );

  test('lotto bulk: stato bulk o prezzo unitario sotto 0,10 €', () async {
    final cheap = DemoData.grizzlyBears; // 0,05 €
    final inventory = FakeInventoryRepository(
      items: [
        item(1, cheap, quantity: 4),
        item(2, DemoData.rhysticStudy, status: ItemStatus.bulk),
        item(3, DemoData.solRing),
        item(4, cheap, askingPrice: const Money(50)),
      ],
      clock: () => DemoData.now,
    );
    final plan = await firstValue(
      plannerOn(
        inventory: inventory,
        decks: FakeDeckRepository(decks: const [], entries: const []),
      ).watchPlan(PricingStrategy.market),
    );
    expect(plan.bulkLines.map((l) => l.item.id), unorderedEquals([1, 2]));
    expect(plan.lines.map((l) => l.item.id), unorderedEquals([3, 4]));
    expect(plan.bulkCount, 5);
    expect(plan.lines.firstWhere((l) => l.item.id == 4).customPrice, isTrue);
    // Le carte del lotto contano nel totale.
    expect(
      plan.total,
      Money.sum([
        for (final l in [...plan.lines, ...plan.bulkLines]) l.total,
      ]),
    );

    // Soglia configurabile.
    final higher = await firstValue(
      ReactiveListingPlanner(
        inventory: inventory,
        prices: FakePriceService(clock: () => DemoData.now),
        decks: FakeDeckRepository(decks: const [], entries: const []),
        fees: FakeFeeCalculator(),
        bulkThreshold: const Money(200),
      ).watchPlan(PricingStrategy.market),
    );
    expect(higher.bulkLines.map((l) => l.item.id), contains(3));
  });

  test(
    'cambio strategia: Rapida < Mercato < Massimo, prezzo personale fisso',
    () async {
      final inventory = FakeInventoryRepository(
        items: [
          item(1, DemoData.rhysticStudy),
          item(2, DemoData.smotheringTithe, askingPrice: const Money(2000)),
        ],
        clock: () => DemoData.now,
      );
      final planner = plannerOn(
        inventory: inventory,
        decks: FakeDeckRepository(decks: const [], entries: const []),
      );
      Future<SellPlan> plan(PricingStrategy s) =>
          firstValue(planner.watchPlan(s));
      final quick = await plan(PricingStrategy.quick);
      final market = await plan(PricingStrategy.market);
      final max = await plan(PricingStrategy.max);
      Money price(SellPlan p, int id) =>
          p.lines.firstWhere((l) => l.item.id == id).unitPrice;
      expect(price(quick, 1) < price(market, 1), isTrue);
      expect(price(market, 1) < price(max, 1), isTrue);
      expect(quick.strategy, PricingStrategy.quick);
      for (final p in [quick, market, max]) {
        expect(price(p, 2), const Money(2000));
      }
    },
  );

  test('netto: miglior marketplace della riga (sellOn)', () async {
    final inventory = FakeInventoryRepository(
      items: [
        item(1, DemoData.rhysticStudy),
        item(
          2,
          DemoData.rhysticStudy,
          minutesAgo: 1,
          sellOn: const {Marketplace.cardtrader},
        ),
      ],
      clock: () => DemoData.now,
    );
    final plan = await firstValue(
      plannerOn(
        inventory: inventory,
        decks: FakeDeckRepository(decks: const [], entries: const []),
      ).watchPlan(PricingStrategy.market),
    );
    // 38,50 € → netto 36,05 € (Cardmarket, migliore) e 35,40 € (solo
    // CardTrader) con le commissioni di default.
    expect(plan.estimatedNet, const Money(3605 + 3540));
    expect(plan.total, const Money(7700));
  });

  test('reattivo: inventario, mazzi, commissioni e moltiplicatori', () async {
    final c = createTestContainer(
      overrides: [
        listingPlannerProvider.overrideWith(
          (ref) => ReactiveListingPlanner(
            inventory: ref.watch(inventoryRepositoryProvider),
            prices: ref.watch(priceServiceProvider),
            decks: ref.watch(deckRepositoryProvider),
            fees: ref.watch(feeCalculatorProvider),
          ),
        ),
      ],
    );
    final plans = <SellPlan>[];
    final sub = c
        .read(listingPlannerProvider)
        .watchPlan(PricingStrategy.market)
        .listen(plans.add);
    addTearDown(sub.cancel);
    await pumpEventQueue();
    SellPlanLine rhystic() => plans.last.lines.firstWhere(
      (l) => l.item.cardPrint.oracleName == 'Rhystic Study',
    );
    final total0 = plans.last.total;
    expect(rhystic().excluded, isFalse);

    await c.read(deckRepositoryProvider).createDeck(
      const DeckDraft(name: 'Blu'),
      const [DeckEntryDraft(cardName: 'Rhystic Study')],
    );
    await pumpEventQueue();
    expect(rhystic().excludedForDeck, 'Blu');
    expect(plans.last.total, total0 - const Money(3850));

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

    Money tithe() => plans.last.lines
        .firstWhere((l) => l.item.cardPrint.oracleName == 'Smothering Tithe')
        .unitPrice;
    final tithe0 = tithe();
    await c
        .read(priceServiceProvider)
        .saveConditionMultipliers(
          ConditionMultipliers(
            basisPoints: Map.of(kDefaultConditionMultipliers)
              ..[Condition.excellent] = 5000,
          ),
        );
    await pumpEventQueue();
    expect(tithe() < tithe0, isTrue);

    final before = plans.length;
    await c
        .read(inventoryRepositoryProvider)
        .addItem(
          InventoryItemDraft(
            cardPrint: DemoData.solRing,
            language: CardLanguage.en,
            status: ItemStatus.toSell,
          ),
        );
    await pumpEventQueue();
    expect(plans.length, greaterThan(before));
    expect(
      plans.last.lines.any((l) => l.item.cardPrint.oracleName == 'Sol Ring'),
      isTrue,
    );
  });
}
