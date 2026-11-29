import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/db/app_database.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/utils/text.dart';
import 'package:mtg_scanner/features/decks/data/deck_inventory_sync.dart';
import 'package:mtg_scanner/features/decks/data/drift_deck_repository.dart';

import '../../fakes/fakes.dart';

void main() {
  late AppDatabase db;
  late DriftDeckRepository repo;
  var now = DateTime(2026, 11, 20, 18);

  setUp(() {
    db = createTestDatabase();
    now = DateTime(2026, 11, 20, 18);
    repo = DriftDeckRepository(db: db, clock: () => now);
  });
  tearDown(() => db.close());

  test('CRUD: crea, legge, aggiorna, sostituisce la lista, elimina', () async {
    final deck = await repo.createDeck(
      DeckDraft(
        name: 'Atraxa',
        colors: MtgColor.parseSymbols('WUBG'),
        commanderNames: const ["Atraxa, Praetors' Voice"],
        source: DeckSource.moxfield,
        sourceUrl: 'https://www.moxfield.com/decks/x',
        bracket: 3,
      ),
      const [
        DeckEntryDraft(
          cardName: "Atraxa, Praetors' Voice",
          section: DeckSection.commander,
        ),
        DeckEntryDraft(
          cardName: 'Sol Ring',
          scryfallId: 'id-1',
          setCode: 'cmm',
          collectorNumber: '410',
          foil: true,
        ),
      ],
    );
    expect(deck.id, greaterThan(0));
    expect(deck.createdAt, now);
    final read = (await repo.getDeck(deck.id))!;
    expect(read, deck);
    expect(read.colors, MtgColor.parseSymbols('WUBG'));
    expect(read.commanderNames, ["Atraxa, Praetors' Voice"]);
    expect(read.bracket, 3);
    expect(read.protectCards, isTrue);

    final entries = await repo.getEntries(deck.id);
    expect(entries, hasLength(2));
    expect(entries.last.foil, isTrue);
    expect(entries.last.collectorNumber, '410');
    expect(entries.first.section, DeckSection.commander);

    now = now.add(const Duration(hours: 1));
    await repo.updateDeck(deck.copyWith(name: 'Atraxa 2', bracket: 4));
    final updated = (await repo.getDeck(deck.id))!;
    expect(updated.name, 'Atraxa 2');
    expect(updated.updatedAt, now);
    expect(updated.createdAt, deck.createdAt);

    await repo.replaceEntries(deck.id, const [
      DeckEntryDraft(cardName: 'Counterspell', quantity: 2),
    ]);
    expect((await repo.getEntries(deck.id)).single.quantity, 2);

    await repo.deleteDeck(deck.id);
    expect(await repo.getDeck(deck.id), isNull);
    expect(await repo.getDecks(), isEmpty);
    // CASCADE sulle voci.
    expect(await db.select(db.deckEntries).get(), isEmpty);
  });

  test('updateDeck su un mazzo inesistente non crea nulla', () async {
    await repo.updateDeck(
      Deck(id: 99, name: 'X', createdAt: now, updatedAt: now),
    );
    expect(await repo.getDecks(), isEmpty);
  });

  test('stream: watchDecks / watchDeck / watchEntries emettono subito e a '
      'ogni modifica', () async {
    final decks = <List<Deck>>[];
    final s1 = repo.watchDecks().listen(decks.add);
    await pumpEventQueue();
    expect(decks.last, isEmpty);

    final deck = await repo.createDeck(const DeckDraft(name: 'A'), const [
      DeckEntryDraft(cardName: 'Sol Ring'),
    ]);
    await pumpEventQueue();
    expect(decks.last.single.name, 'A');

    final single = <Deck?>[];
    final entries = <List<DeckEntry>>[];
    final s2 = repo.watchDeck(deck.id).listen(single.add);
    final s3 = repo.watchEntries(deck.id).listen(entries.add);
    await pumpEventQueue();
    expect(single.last?.name, 'A');
    expect(entries.last.single.cardName, 'Sol Ring');

    await repo.replaceEntries(deck.id, const [
      DeckEntryDraft(cardName: 'Arcane Signet'),
    ]);
    await pumpEventQueue();
    expect(entries.last.single.cardName, 'Arcane Signet');

    await repo.deleteDeck(deck.id);
    await pumpEventQueue();
    expect(single.last, isNull);
    expect(entries.last, isEmpty);
    await s1.cancel();
    await s2.cancel();
    await s3.cancel();
  });

  // Stessa specifica di test/core/fakes/fakes_behaviour_test.dart.
  test('watchProtectedRequirements segue liste e protezione', () async {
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
      DeckEntryDraft(
        cardName: 'Swords to Plowshares',
        section: DeckSection.sideboard,
      ),
      DeckEntryDraft(cardName: 'Brainstorm', section: DeckSection.maybeboard),
    ]);
    await pumpEventQueue();
    expect(seen.last['sol ring']!.quantity, 2);
    // Side e maybe non sono richieste.
    expect(seen.last.keys, ['sol ring']);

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

  test('requisiti per prima faccia delle carte a due facce', () async {
    await repo.createDeck(const DeckDraft(name: 'A'), const [
      DeckEntryDraft(cardName: 'Delver of Secrets'),
      DeckEntryDraft(cardName: 'Fire // Ice', quantity: 2),
    ]);
    final req = await repo.protectedRequirements();
    expect(
      req.containsKey(cardNameKey('Delver of Secrets // Insectile Aberration')),
      isTrue,
    );
    expect(req[cardNameKey('Fire')]!.quantity, 2);
  });

  test('stessi requisiti del fake sui dati demo', () async {
    final fake = FakeDeckRepository();
    for (final d in DemoData.decks) {
      await repo.createDeck(DeckDraft(name: d.name, format: d.format), [
        for (final e in DemoData.deckEntries.where((e) => e.deckId == d.id))
          DeckEntryDraft(
            cardName: e.cardName,
            quantity: e.quantity,
            section: e.section,
          ),
      ]);
    }
    expect(
      await repo.protectedRequirements(),
      await fake.protectedRequirements(),
    );
  });

  test('deleteDeck libera le copie "In mazzo" (→ Da tenere) prima di '
      'eliminare il mazzo', () async {
    final inventory = FakeInventoryRepository(
      items: [
        InventoryItem(
          id: 1,
          cardPrint: DemoData.solRing,
          language: DemoData.solRing.lang,
          quantity: 2,
          status: ItemStatus.toKeep,
          addedAt: DemoData.now,
        ),
        InventoryItem(
          id: 2,
          cardPrint: DemoData.arcaneSignet,
          language: DemoData.arcaneSignet.lang,
          status: ItemStatus.toSell,
          addedAt: DemoData.now,
        ),
      ],
    );
    final safe = DriftDeckRepository(
      db: db,
      clock: () => now,
      inventory: inventory,
    );
    final deck = await safe.createDeck(const DeckDraft(name: 'A'), const [
      DeckEntryDraft(cardName: 'Sol Ring', quantity: 2),
      DeckEntryDraft(cardName: 'Arcane Signet'),
    ]);
    await DeckInventorySync(
      inventory: inventory,
      decks: safe,
    ).syncDeck(deck.id);
    expect(inventory.items.first.status, ItemStatus.inDeck);

    await safe.deleteDeck(deck.id);
    expect(await safe.getDeck(deck.id), isNull);
    expect(
      inventory.items.where((i) => i.status == ItemStatus.inDeck),
      isEmpty,
    );
    expect(
      inventory.items.firstWhere((i) => i.id == 1).status,
      ItemStatus.toKeep,
    );
    expect(inventory.items.firstWhere((i) => i.id == 1).quantity, 2);
    // Da vendere non si tocca.
    expect(
      inventory.items.firstWhere((i) => i.id == 2).status,
      ItemStatus.toSell,
    );
  });
}
