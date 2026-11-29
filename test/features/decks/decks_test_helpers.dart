import 'package:dio/dio.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/decks/application/decks_providers.dart';
import 'package:mtg_scanner/features/decks/data/inventory_deck_completion_service.dart';
import 'package:mtg_scanner/features/decks/data/text_deck_importer.dart';

import '../../fakes/fakes.dart';

/// Testi condivisi registrati dal finto share sheet.
class SharedTexts {
  final List<(String, String?)> items = [];
}

/// Override per provare i servizi reali di WP-F sopra i fake degli altri
/// package (inventario, catalogo, prezzi, repository mazzi in memoria).
List<Override> realDeckOverrides({
  SharedTexts? shared,
  void Function(DioAdapter adapter)? http,
}) => [
  deckCompletionServiceProvider.overrideWith(
    (ref) => InventoryDeckCompletionService(
      decks: ref.watch(deckRepositoryProvider),
      inventory: ref.watch(inventoryRepositoryProvider),
      catalog: ref.watch(catalogRepositoryProvider),
      prices: ref.watch(priceServiceProvider),
    ),
  ),
  deckImporterOverride(http: http),
  textSharerProvider.overrideWithValue(
    (text, {subject}) async => shared?.items.add((text, subject)),
  ),
];

/// Importer reale con HTTP finto (nessuna rete nei test).
Override deckImporterOverride({void Function(DioAdapter adapter)? http}) =>
    deckImporterProvider.overrideWith((ref) {
      final dio = Dio();
      http?.call(DioAdapter(dio: dio));
      return TextDeckImporter(dio: dio);
    });

/// Dati che riproducono il mockup (p. 8–9): Atraxa 92/100 con 8 mancanti,
/// Mono-Red Burn (Modern) con 4 mancanti, Krenko completo.
class MockupScenario {
  MockupScenario._(this.prints, this.decks, this.entries, this.items);

  factory MockupScenario() {
    const legal = {
      'commander': 'legal',
      'modern': 'legal',
      'legacy': 'legal',
      'vintage': 'legal',
    };
    CardPrint legalize(CardPrint p) => p.copyWith(legalities: legal);
    CardPrint filler(String name, int cents) => CardPrint(
      scryfallId: 'mock-${name.toLowerCase().replaceAll(' ', '-')}',
      oracleName: name,
      setCode: 'cmm',
      setName: 'Commander Masters',
      collectorNumber: '1',
      typeLine: 'Artifact',
      priceEur: Money(cents),
      legalities: legal,
    );

    final fillers = [for (var i = 1; i <= 98; i++) filler('Filler $i', 50)];
    final cheapMissing = [filler('Spare A', 10), filler('Spare B', 5)];
    final prints = [
      ...DemoData.prints.map(legalize),
      ...fillers,
      ...cheapMissing,
    ];

    var entryId = 0;
    DeckEntry e(
      int deck,
      String name, {
      int qty = 1,
      DeckSection section = DeckSection.mainboard,
    }) => DeckEntry(
      id: ++entryId,
      deckId: deck,
      cardName: name,
      quantity: qty,
      section: section,
    );

    final now = DemoData.now;
    final decks = [
      Deck(
        id: 1,
        name: 'Atraxa Superfriends',
        colors: MtgColor.parseSymbols('WUBG'),
        commanderNames: const ["Atraxa, Praetors' Voice"],
        source: DeckSource.moxfield,
        bracket: 3,
        createdAt: now,
        updatedAt: now,
      ),
      Deck(
        id: 2,
        name: 'Mono-Red Burn',
        format: DeckFormat.modern,
        colors: const [MtgColor.red],
        source: DeckSource.moxfield,
        createdAt: now,
        updatedAt: now,
      ),
      Deck(
        id: 3,
        name: 'Krenko Goblins',
        colors: const [MtgColor.red],
        commanderNames: const ['Krenko, Mob Boss'],
        source: DeckSource.moxfield,
        bracket: 2,
        createdAt: now,
        updatedAt: now,
      ),
    ];
    final entries = [
      e(1, "Atraxa, Praetors' Voice", section: DeckSection.commander),
      for (final n in [
        'Cyclonic Rift',
        'Toxic Deluge',
        'Counterspell',
        'Arcane Signet',
        'Liliana, Dreadhorde General',
        'Deepglow Skate',
        'The Chain Veil',
        "Karn's Bastion",
        'Grateful Apparition',
        'Evolution Sage',
        'Spare A',
        'Spare B',
      ])
        e(1, n),
      for (var i = 1; i <= 87; i++) e(1, 'Filler $i'),
      e(2, 'Goblin Guide', qty: 4),
      e(2, 'Monastery Swiftspear', qty: 4),
      e(2, 'Lightning Bolt', qty: 3),
      for (var i = 1; i <= 49; i++) e(2, 'Filler $i'),
      e(2, 'Shock', qty: 4, section: DeckSection.sideboard),
      e(3, 'Krenko, Mob Boss', section: DeckSection.commander),
      e(3, 'Goblin Warchief'),
      for (var i = 1; i <= 98; i++) e(3, 'Filler $i'),
    ];

    var itemId = 0;
    InventoryItem item(CardPrint p, ItemStatus s, {int qty = 1, int? deckId}) =>
        InventoryItem(
          id: ++itemId,
          cardPrint: p,
          language: p.lang,
          quantity: qty,
          status: s,
          deckId: deckId,
          addedAt: now.subtract(Duration(minutes: itemId)),
        );
    CardPrint p(String name) => prints.firstWhere((x) => x.oracleName == name);
    final items = [
      item(p("Atraxa, Praetors' Voice"), ItemStatus.inDeck, deckId: 1),
      item(p('Cyclonic Rift'), ItemStatus.inDeck, deckId: 1),
      item(p('Toxic Deluge'), ItemStatus.inDeck, deckId: 1),
      item(p('Counterspell'), ItemStatus.toKeep),
      item(p('Arcane Signet'), ItemStatus.toSell),
      item(p('Goblin Guide'), ItemStatus.inDeck, qty: 4, deckId: 2),
      item(p('Lightning Bolt'), ItemStatus.toSell, qty: 3),
      item(p('Krenko, Mob Boss'), ItemStatus.inDeck, deckId: 3),
      item(p('Goblin Warchief'), ItemStatus.inDeck, deckId: 3),
      for (final f in fillers) item(f, ItemStatus.toKeep),
      item(p('Rhystic Study'), ItemStatus.toSell),
      item(p('Smothering Tithe'), ItemStatus.toKeep),
      item(p('Lightning Greaves'), ItemStatus.toKeep),
    ];
    return MockupScenario._(prints, decks, entries, items);
  }

  final List<CardPrint> prints;
  final List<Deck> decks;
  final List<DeckEntry> entries;
  final List<InventoryItem> items;

  List<Override> overrides({SharedTexts? shared, int ideas = 3}) => [
    catalogRepositoryProvider.overrideWith(
      (ref) => FakeCatalogRepository(prints: prints),
    ),
    inventoryRepositoryProvider.overrideWith(
      (ref) => FakeInventoryRepository(
        items: items,
        clock: ref.watch(clockProvider),
      ),
    ),
    deckRepositoryProvider.overrideWith(
      (ref) => FakeDeckRepository(
        decks: decks,
        entries: entries,
        clock: ref.watch(clockProvider),
      ),
    ),
    ...realDeckOverrides(shared: shared),
    deckIdeasCountProvider.overrideWith((ref) async => ideas),
  ];
}
