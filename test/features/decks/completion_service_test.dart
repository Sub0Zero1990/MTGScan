import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/decks/data/inventory_deck_completion_service.dart';
import 'package:mtg_scanner/features/decks/domain/wantlist.dart';

import '../../fakes/fakes.dart';

InventoryItem _item(
  int id,
  CardPrint p,
  ItemStatus status, {
  int qty = 1,
  int? deckId,
}) => InventoryItem(
  id: id,
  cardPrint: p,
  language: p.lang,
  quantity: qty,
  status: status,
  deckId: deckId,
  addedAt: DemoData.now,
);

/// Prezzi fissi per marketplace (CardTrader può mancare: ripiego su trend).
class _FixedPrices extends FakePriceService {
  _FixedPrices(this.byId) : super(clock: () => DemoData.now);

  final Map<String, Map<Marketplace, Money>> byId;

  @override
  Future<PriceSnapshot> snapshot(
    CardPrint card, {
    bool foil = false,
    Condition condition = Condition.nearMint,
  }) async {
    final m = byId[card.scryfallId] ?? const {};
    return PriceSnapshot(
      scryfallId: card.scryfallId,
      trend: card.priceEur,
      marketplacePrices: m,
      fetchedAt: DemoData.now,
    );
  }
}

void main() {
  InventoryDeckCompletionService service({
    List<InventoryItem>? items,
    FakeDeckRepository? decks,
    PriceService? prices,
  }) => InventoryDeckCompletionService(
    decks: decks ?? FakeDeckRepository(decks: const [], entries: const []),
    inventory: FakeInventoryRepository(items: items ?? const []),
    catalog: FakeCatalogRepository(),
    prices: prices ?? FakePriceService(clock: () => DemoData.now),
  );

  test('possesso per nome a prescindere dalla stampa e dalla lingua', () async {
    final c =
        await service(
          items: [
            _item(1, DemoData.rhysticStudyJ22, ItemStatus.toSell),
            _item(2, DemoData.lightningBoltIt, ItemStatus.toKeep, qty: 3),
            _item(3, DemoData.solRing, ItemStatus.sold),
          ],
        ).completionFor(const [
          DeckEntryDraft(cardName: 'Rhystic Study'),
          DeckEntryDraft(cardName: 'lightning bolt', quantity: 4),
          DeckEntryDraft(cardName: 'Sol Ring'),
          DeckEntryDraft(
            cardName: 'Counterspell',
            section: DeckSection.sideboard,
          ),
        ]);
    expect(c.requiredCount, 6);
    expect(c.ownedCount, 4);
    expect(c.ownedButListed, 1);
    expect(c.missingCount, 2);
    expect(
      {for (final m in c.missing) m.cardName: m.quantity},
      {'Lightning Bolt': 1, 'Sol Ring': 1},
    );
  });

  test('costo per marketplace, ripiego sul riferimento e "conviene"', () async {
    final prices = _FixedPrices({
      DemoData.liliana.scryfallId: {
        Marketplace.cardmarket: const Money(1180),
        Marketplace.cardtrader: const Money(1250),
      },
      // Solo Cardmarket: CardTrader ripiega sul trend (priceEur = 950).
      DemoData.deepglowSkate.scryfallId: {
        Marketplace.cardmarket: const Money(900),
      },
    });
    final c = await service(prices: prices).completionFor(const [
      DeckEntryDraft(cardName: 'Liliana, Dreadhorde General', quantity: 2),
      DeckEntryDraft(cardName: 'Deepglow Skate'),
      DeckEntryDraft(cardName: 'Carta Inventata'),
    ]);
    expect(c.costByMarketplace, {
      Marketplace.cardmarket: const Money(1180 * 2 + 900),
      Marketplace.cardtrader: const Money(1250 * 2 + 950),
    });
    expect(c.cheapestMarketplace, Marketplace.cardmarket);
    expect(c.cheapestCost, const Money(3260));
    // Ordine per prezzo decrescente; la carta sconosciuta è in fondo,
    // senza prezzi né stampa.
    expect(c.missing.map((m) => m.cardName), [
      'Liliana, Dreadhorde General',
      'Deepglow Skate',
      'Carta Inventata',
    ]);
    expect(c.missing.last.cardPrint, isNull);
    expect(c.missing.last.unitPrice, isEmpty);
    expect(c.missing.first.cardPrint, DemoData.liliana);
  });

  test('stampa indicata nella lista (id Scryfall o set + numero)', () async {
    final c = await service().completionFor([
      DeckEntryDraft(
        cardName: 'Rhystic Study',
        scryfallId: DemoData.rhysticStudyPcy.scryfallId,
      ),
      const DeckEntryDraft(
        cardName: 'Rhystic Study',
        section: DeckSection.sideboard,
      ),
      const DeckEntryDraft(
        cardName: 'Smothering Tithe',
        setCode: 'rna',
        collectorNumber: '22',
      ),
    ]);
    final rhystic = c.missing.firstWhere((m) => m.cardName == 'Rhystic Study');
    expect(rhystic.cardPrint, DemoData.rhysticStudyPcy);
    expect(
      c.missing.firstWhere((m) => m.cardName == 'Smothering Tithe').cardPrint,
      DemoData.smotheringTithe,
    );
  });

  test('watchDeckCompletion reagisce a lista, inventario e moltiplicatori; '
      'stessi numeri del fake sui dati demo', () async {
    final decks = FakeDeckRepository();
    final inventory = FakeInventoryRepository();
    final prices = FakePriceService(clock: () => DemoData.now);
    final catalog = FakeCatalogRepository();
    final real = InventoryDeckCompletionService(
      decks: decks,
      inventory: inventory,
      catalog: catalog,
      prices: prices,
    );
    final fake = FakeDeckCompletionService(
      decks: decks,
      inventory: inventory,
      catalog: catalog,
      prices: prices,
    );
    final values = <DeckCompletion>[];
    final sub = real
        .watchDeckCompletion(DemoData.atraxaDeckId)
        .listen(values.add);
    await pumpEventQueue();
    final first = values.last;
    final expected = await fake
        .watchDeckCompletion(DemoData.atraxaDeckId)
        .first;
    expect(first.deckId, DemoData.atraxaDeckId);
    expect(first.missingCount, expected.missingCount);
    expect(first.ownedCount, expected.ownedCount);
    expect(first.costByMarketplace, expected.costByMarketplace);
    expect(first.missing.first.cardName, 'Liliana, Dreadhorde General');

    await inventory.addItem(
      InventoryItemDraft(
        cardPrint: DemoData.liliana,
        language: CardLanguage.en,
        status: ItemStatus.toKeep,
      ),
    );
    await pumpEventQueue();
    expect(values.last.missingCount, first.missingCount - 1);

    await decks.replaceEntries(DemoData.atraxaDeckId, const [
      DeckEntryDraft(cardName: 'Liliana, Dreadhorde General'),
    ]);
    await pumpEventQueue();
    expect(values.last.isComplete, isTrue);
    expect(values.last.progress, 1);

    final count = values.length;
    await prices.saveConditionMultipliers(const ConditionMultipliers());
    await pumpEventQueue();
    expect(values.length, greaterThan(count));
    await sub.cancel();
  });

  group('wantlist', () {
    test('una riga "quantità nome" per carta mancante, nome oracle', () {
      final text = Wantlist.format([
        MissingCard(
          cardName: 'Liliana, Dreadhorde General',
          quantity: 1,
          cardPrint: DemoData.liliana,
        ),
        const MissingCard(cardName: 'Fire', quantity: 2),
        MissingCard(
          cardName: 'Lightning Bolt',
          quantity: 3,
          cardPrint: DemoData.lightningBoltIt,
        ),
        const MissingCard(cardName: 'Zero', quantity: 0),
      ]);
      expect(text, '1 Liliana, Dreadhorde General\n2 Fire\n3 Lightning Bolt\n');
    });

    test('lista vuota → testo vuoto', () {
      expect(Wantlist.format(const []), isEmpty);
    });

    test('la wantlist si rilegge con il parser come lista valida', () async {
      final c = await service().completionFor(const [
        DeckEntryDraft(cardName: 'Liliana, Dreadhorde General'),
        DeckEntryDraft(cardName: 'Deepglow Skate', quantity: 2),
      ]);
      final text = Wantlist.format(c.missing);
      expect(text.trim().split('\n'), [
        '1 Liliana, Dreadhorde General',
        '2 Deepglow Skate',
      ]);
    });
  });
}
