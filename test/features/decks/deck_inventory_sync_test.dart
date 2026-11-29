import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/decks/application/deck_actions.dart';
import 'package:mtg_scanner/features/decks/application/deck_print_resolver.dart';
import 'package:mtg_scanner/features/decks/data/deck_inventory_sync.dart';
import 'package:mtg_scanner/features/decks/data/inventory_deck_completion_service.dart';
import 'package:mtg_scanner/features/decks/data/text_deck_importer.dart';

import '../../fakes/fakes.dart';

InventoryItem _item(
  int id,
  CardPrint p,
  ItemStatus status, {
  int qty = 1,
  int? deckId,
  int minutesAgo = 0,
}) => InventoryItem(
  id: id,
  cardPrint: p,
  language: p.lang,
  quantity: qty,
  status: status,
  deckId: deckId,
  location: DemoData.binder1,
  page: 3,
  addedAt: DemoData.now.subtract(Duration(minutes: minutesAgo)),
);

void main() {
  late FakeInventoryRepository inventory;
  late FakeDeckRepository decks;
  late DeckInventorySync sync;

  Future<int> deckWith(List<DeckEntryDraft> entries) async =>
      (await decks.createDeck(const DeckDraft(name: 'Test'), entries)).id;

  int count(ItemStatus s, {int? deckId, String name = 'Sol Ring'}) => inventory
      .items
      .where(
        (i) =>
            i.cardPrint.oracleName == name &&
            i.status == s &&
            (deckId == null || i.deckId == deckId),
      )
      .fold(0, (a, i) => a + i.quantity);

  setUp(() {
    decks = FakeDeckRepository(decks: const [], entries: const []);
  });

  test('porta in mazzo le copie "Da tenere" (parte di una riga)', () async {
    inventory = FakeInventoryRepository(
      items: [
        _item(1, DemoData.solRing, ItemStatus.toKeep, qty: 3, minutesAgo: 5),
        _item(2, DemoData.solRing, ItemStatus.toSell, qty: 2),
        _item(3, DemoData.solRing, ItemStatus.pendingConfirm),
      ],
    );
    sync = DeckInventorySync(inventory: inventory, decks: decks);
    final id = await deckWith(const [
      DeckEntryDraft(cardName: 'Sol Ring', quantity: 2),
      DeckEntryDraft(cardName: 'Sol Ring', section: DeckSection.sideboard),
    ]);
    final r = await sync.syncDeck(id);
    expect(r.assigned, 2);
    expect(count(ItemStatus.inDeck, deckId: id), 2);
    expect(count(ItemStatus.toKeep), 1);
    // Da vendere e da confermare non si toccano (le protegge il piano).
    expect(count(ItemStatus.toSell), 2);
    expect(count(ItemStatus.pendingConfirm), 1);
    // La parte spostata mantiene posizione, pagina e data.
    final moved = inventory.items.firstWhere(
      (i) => i.status == ItemStatus.inDeck,
    );
    expect(moved.location, DemoData.binder1);
    expect(moved.page, 3);

    // Idempotente.
    expect((await sync.syncDeck(id)).changed, isFalse);
  });

  test(
    'riga intera spostata con updateItem (stesso id), dalle più vecchie',
    () async {
      inventory = FakeInventoryRepository(
        items: [
          _item(1, DemoData.solRing, ItemStatus.toKeep, minutesAgo: 1),
          _item(2, DemoData.solRing, ItemStatus.toKeep, minutesAgo: 10),
        ],
      );
      sync = DeckInventorySync(inventory: inventory, decks: decks);
      final id = await deckWith(const [DeckEntryDraft(cardName: 'sol ring')]);
      await sync.syncDeck(id);
      expect(
        inventory.items.firstWhere((i) => i.id == 2).status,
        ItemStatus.inDeck,
      );
      expect(inventory.items.firstWhere((i) => i.id == 2).deckId, id);
      expect(
        inventory.items.firstWhere((i) => i.id == 1).status,
        ItemStatus.toKeep,
      );
    },
  );

  test('copie in un altro mazzo non vengono prese', () async {
    inventory = FakeInventoryRepository(
      items: [_item(1, DemoData.solRing, ItemStatus.inDeck, deckId: 99)],
    );
    sync = DeckInventorySync(inventory: inventory, decks: decks);
    final id = await deckWith(const [DeckEntryDraft(cardName: 'Sol Ring')]);
    expect((await sync.syncDeck(id)).assigned, 0);
    expect(count(ItemStatus.inDeck, deckId: 99), 1);
  });

  test('carta tolta dalla lista o mazzo eliminato: copie liberate', () async {
    inventory = FakeInventoryRepository(
      items: [_item(1, DemoData.solRing, ItemStatus.toKeep, qty: 2)],
    );
    sync = DeckInventorySync(inventory: inventory, decks: decks);
    final id = await deckWith(const [
      DeckEntryDraft(cardName: 'Sol Ring', quantity: 2),
    ]);
    await sync.syncDeck(id);
    expect(count(ItemStatus.inDeck, deckId: id), 2);

    await decks.replaceEntries(id, const [
      DeckEntryDraft(cardName: 'Sol Ring'),
    ]);
    final r = await sync.syncDeck(id);
    expect(r.released, 1);
    expect(count(ItemStatus.inDeck, deckId: id), 1);
    expect(count(ItemStatus.toKeep), 1);

    await sync.release(id);
    expect(count(ItemStatus.inDeck), 0);
    expect(count(ItemStatus.toKeep), 2);
    // Le due righe "Da tenere" identiche si sono riunite (merge).
    expect(
      inventory.items.where((i) => i.status == ItemStatus.toKeep),
      hasLength(1),
    );
  });

  group('DeckActions', () {
    late List<(String, String?)> shared;
    late DeckActions actions;

    setUp(() {
      inventory = FakeInventoryRepository(
        items: [
          _item(1, DemoData.krenko, ItemStatus.toKeep),
          _item(2, DemoData.goblinWarchief, ItemStatus.toSell),
        ],
      );
      sync = DeckInventorySync(inventory: inventory, decks: decks);
      shared = [];
      final catalog = FakeCatalogRepository();
      actions = DeckActions(
        importer: TextDeckImporter(dio: Dio()),
        decks: decks,
        completion: InventoryDeckCompletionService(
          decks: decks,
          inventory: inventory,
          catalog: catalog,
          prices: FakePriceService(clock: () => DemoData.now),
        ),
        resolver: DeckPrintResolver(catalog),
        sync: sync,
        share: (text, {subject}) async => shared.add((text, subject)),
      );
    });

    test('import: nomi risolti, non trovati esclusi, bracket e colori, '
        'sync inDeck', () async {
      final preview = await actions.prepareImport('''
Commander
1 krenko, mob boss
Deck
1 Goblin Warchief
1 Fulmine
1 Carta Inventata
''');
      expect(preview.unresolved, ['Carta Inventata']);
      expect(preview.entries.map((e) => e.cardName), [
        'Krenko, Mob Boss',
        'Goblin Warchief',
        'Lightning Bolt',
      ]);
      expect(preview.format, DeckFormat.commander);
      expect(preview.analysis.bracket?.bracket, 2);
      expect(preview.analysis.colors, [MtgColor.red]);
      expect(preview.completion.ownedCount, 2);
      expect(preview.commanderNames, ['Krenko, Mob Boss']);

      final deck = await actions.saveImport(preview, name: 'Goblin');
      expect(deck.bracket, 2);
      expect(deck.colors, [MtgColor.red]);
      expect(deck.commanderNames, ['Krenko, Mob Boss']);
      expect(deck.source, DeckSource.text);
      expect(await decks.getEntries(deck.id), hasLength(3));
      // Krenko "Da tenere" → in mazzo; Warchief "Da vendere" resta.
      expect(
        count(ItemStatus.inDeck, deckId: deck.id, name: 'Krenko, Mob Boss'),
        1,
      );
      expect(count(ItemStatus.toSell, name: 'Goblin Warchief'), 1);

      await actions.deleteDeck(deck.id);
      expect(await decks.getDeck(deck.id), isNull);
      expect(count(ItemStatus.toKeep, name: 'Krenko, Mob Boss'), 1);
    });

    test(
      'formato cambiato al salvataggio: niente bracket fuori Commander',
      () async {
        final preview = await actions.prepareImport('4 Goblin Guide');
        expect(preview.format, DeckFormat.other);
        final deck = await actions.saveImport(
          preview,
          name: 'Burn',
          format: DeckFormat.modern,
        );
        expect(deck.format, DeckFormat.modern);
        expect(deck.bracket, isNull);
      },
    );

    test(
      'wantlist condivisa con oggetto; niente da esportare se completo',
      () async {
        final deck = await decks.createDeck(
          const DeckDraft(name: 'X'),
          const [],
        );
        final ok = await actions.exportWantlist(
          deck,
          DeckCompletion(
            requiredCount: 2,
            ownedCount: 0,
            missing: [
              MissingCard(
                cardName: 'Sol Ring',
                quantity: 2,
                cardPrint: DemoData.solRing,
              ),
            ],
          ),
          subject: 'Wantlist – X',
        );
        expect(ok, isTrue);
        expect(shared.single, ('2 Sol Ring\n', 'Wantlist – X'));
        expect(
          await actions.exportWantlist(
            deck,
            const DeckCompletion(requiredCount: 1, ownedCount: 1),
            subject: 's',
          ),
          isFalse,
        );
      },
    );

    test('refreshStoredAnalysis aggiorna solo se cambia', () async {
      final preview = await actions.prepareImport(
        'Commander\n1 Krenko, Mob Boss\n1 Rhystic Study',
      );
      final deck = await actions.saveImport(preview, name: 'K');
      expect(deck.bracket, 3);
      await decks.updateDeck(deck.copyWith(bracket: 2));
      final stale = (await decks.getDeck(deck.id))!;
      await actions.refreshStoredAnalysis(stale, preview.analysis);
      expect((await decks.getDeck(deck.id))!.bracket, 3);
    });
  });
}
