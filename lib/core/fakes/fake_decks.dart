import 'dart:async';

import 'package:collection/collection.dart';

import '../contracts/contracts.dart';
import '../domain/domain.dart';
import '../utils/streams.dart';
import '../utils/text.dart';
import 'demo_data.dart';

/// Mazzi in memoria (seed: Atraxa Superfriends, Mono-Red Burn, Krenko).
class FakeDeckRepository implements DeckRepository {
  FakeDeckRepository({
    List<Deck>? decks,
    List<DeckEntry>? entries,
    DateTime Function()? clock,
  }) : _decks = ValueStore(List.of(decks ?? DemoData.decks)),
       _entries = ValueStore(List.of(entries ?? DemoData.deckEntries)),
       _clock = clock ?? DateTime.now {
    _nextDeckId = _decks.value.fold(0, (m, d) => d.id > m ? d.id : m) + 1;
    _nextEntryId = _entries.value.fold(0, (m, e) => e.id > m ? e.id : m) + 1;
  }

  final ValueStore<List<Deck>> _decks;
  final ValueStore<List<DeckEntry>> _entries;
  final DateTime Function() _clock;
  late int _nextDeckId;
  late int _nextEntryId;

  @override
  Stream<List<Deck>> watchDecks() => _decks.watch();

  @override
  Future<List<Deck>> getDecks() async => _decks.value;

  @override
  Stream<Deck?> watchDeck(int id) =>
      _decks.watch().map((all) => all.firstWhereOrNull((d) => d.id == id));

  @override
  Future<Deck?> getDeck(int id) async =>
      _decks.value.firstWhereOrNull((d) => d.id == id);

  @override
  Stream<List<DeckEntry>> watchEntries(int deckId) => _entries.watch().map(
    (all) => all.where((e) => e.deckId == deckId).toList(),
  );

  @override
  Future<List<DeckEntry>> getEntries(int deckId) async =>
      _entries.value.where((e) => e.deckId == deckId).toList();

  List<DeckEntry> _toEntries(int deckId, List<DeckEntryDraft> drafts) => [
    for (final d in drafts)
      DeckEntry(
        id: _nextEntryId++,
        deckId: deckId,
        cardName: d.cardName,
        quantity: d.quantity,
        section: d.section,
        scryfallId: d.scryfallId,
        setCode: d.setCode,
        collectorNumber: d.collectorNumber,
        foil: d.foil,
      ),
  ];

  @override
  Future<Deck> createDeck(DeckDraft draft, List<DeckEntryDraft> entries) async {
    final now = _clock();
    final deck = Deck(
      id: _nextDeckId++,
      name: draft.name,
      format: draft.format,
      colors: draft.colors,
      commanderNames: draft.commanderNames,
      source: draft.source,
      sourceUrl: draft.sourceUrl,
      bracket: draft.bracket,
      protectCards: draft.protectCards,
      createdAt: now,
      updatedAt: now,
    );
    _decks.value = [..._decks.value, deck];
    _entries.value = [..._entries.value, ..._toEntries(deck.id, entries)];
    return deck;
  }

  @override
  Future<void> updateDeck(Deck deck) async {
    _decks.value = [
      for (final d in _decks.value)
        d.id == deck.id ? deck.copyWith(updatedAt: _clock()) : d,
    ];
  }

  @override
  Future<void> replaceEntries(int deckId, List<DeckEntryDraft> entries) async {
    _entries.value = [
      ..._entries.value.where((e) => e.deckId != deckId),
      ..._toEntries(deckId, entries),
    ];
  }

  @override
  Future<void> deleteDeck(int id) async {
    _decks.value = _decks.value.where((d) => d.id != id).toList();
    _entries.value = _entries.value.where((e) => e.deckId != id).toList();
  }

  @override
  Future<Map<String, DeckRequirement>> protectedRequirements() async =>
      _requirements(_decks.value, _entries.value);

  @override
  Stream<Map<String, DeckRequirement>> watchProtectedRequirements() =>
      combineLatestList<Object>([
        _decks.watch(),
        _entries.watch(),
      ]).map((v) => _requirements(v[0] as List<Deck>, v[1] as List<DeckEntry>));

  static Map<String, DeckRequirement> _requirements(
    List<Deck> decks,
    List<DeckEntry> entries,
  ) {
    final out = <String, DeckRequirement>{};
    for (final deck in decks.where((d) => d.protectCards)) {
      final perDeck = <String, int>{};
      final names = <String, String>{};
      for (final e in entries.where(
        (e) =>
            e.deckId == deck.id &&
            (e.section == DeckSection.commander ||
                e.section == DeckSection.mainboard),
      )) {
        final k = cardNameKey(e.cardName);
        perDeck[k] = (perDeck[k] ?? 0) + e.quantity;
        names[k] = e.cardName;
      }
      for (final MapEntry(key: k, value: qty) in perDeck.entries) {
        final prev = out[k];
        // Più mazzi: servono le copie del mazzo che ne chiede di più
        // (le copie possono spostarsi tra mazzi).
        out[k] = DeckRequirement(
          cardName: names[k]!,
          quantity: prev == null
              ? qty
              : (prev.quantity > qty ? prev.quantity : qty),
          deckNames: [...?prev?.deckNames, deck.name],
        );
      }
    }
    return out;
  }
}

/// Completamento calcolato dalle interfacce (inventario, catalogo, prezzi).
///
/// Si aggiorna quando cambiano la lista del mazzo **o** l'inventario.
/// Costo per marketplace = `PriceSnapshot.marketplacePrices` (NM, non foil)
/// della stampa risolta dal catalogo × copie mancanti.
class FakeDeckCompletionService implements DeckCompletionService {
  FakeDeckCompletionService({
    required this.decks,
    required this.inventory,
    required this.catalog,
    required this.prices,
  });

  final DeckRepository decks;
  final InventoryRepository inventory;
  final CatalogRepository catalog;
  final PriceService prices;

  @override
  Stream<DeckCompletion> watchDeckCompletion(int deckId) =>
      combineLatestList<Object>([
        decks.watchEntries(deckId),
        inventory.watchItems(),
      ]).asyncMap(
        (v) async => (await completionFor([
          for (final e in v[0] as List<DeckEntry>)
            DeckEntryDraft(
              cardName: e.cardName,
              quantity: e.quantity,
              section: e.section,
            ),
        ])).copyWith(deckId: deckId),
      );

  @override
  Future<DeckCompletion> completionFor(List<DeckEntryDraft> entries) async {
    final owned = await inventory.ownedCountsByName();
    final listed = await inventory.ownedCountsByName(
      statuses: {ItemStatus.toSell},
    );
    final required = <String, int>{};
    final names = <String, String>{};
    for (final e in entries.where(
      (e) =>
          e.section == DeckSection.commander ||
          e.section == DeckSection.mainboard,
    )) {
      final k = cardNameKey(e.cardName);
      required[k] = (required[k] ?? 0) + e.quantity;
      names[k] = e.cardName;
    }
    var ownedCount = 0;
    var ownedButListed = 0;
    final missing = <MissingCard>[];
    final cost = <Marketplace, Money>{};
    final prints = await catalog.resolveNames(names.values);
    for (final MapEntry(key: k, value: need) in required.entries) {
      final have = (owned[k] ?? 0).clamp(0, need);
      ownedCount += have;
      ownedButListed += (listed[k] ?? 0).clamp(0, have);
      final lacking = need - have;
      if (lacking > 0) {
        final p = prints[names[k]!];
        final unit = p == null
            ? const <Marketplace, Money>{}
            : (await prices.snapshot(p)).marketplacePrices;
        for (final MapEntry(key: m, value: price) in unit.entries) {
          cost[m] = (cost[m] ?? Money.zero) + price * lacking;
        }
        missing.add(
          MissingCard(
            cardName: names[k]!,
            quantity: lacking,
            cardPrint: p,
            unitPrice: unit,
          ),
        );
      }
    }
    missing.sort(
      (a, b) => (b.unitPrice[Marketplace.cardmarket] ?? Money.zero).compareTo(
        a.unitPrice[Marketplace.cardmarket] ?? Money.zero,
      ),
    );
    return DeckCompletion(
      requiredCount: required.values.fold(0, (s, q) => s + q),
      ownedCount: ownedCount,
      missing: missing,
      costByMarketplace: cost,
      ownedButListed: ownedButListed,
    );
  }
}

/// Parser minimale: `4 Lightning Bolt`, `1x Sol Ring`, intestazioni
/// `Commander`/`Sideboard`. WP-F implementa quello tollerante.
class FakeDeckImporter implements DeckImporter {
  static final RegExp _line = RegExp(r'^(\d+)\s*x?\s+(.+?)\s*$');

  @override
  DeckImportResult parseText(String text) {
    var section = DeckSection.mainboard;
    final entries = <DeckEntryDraft>[];
    final unparsed = <String>[];
    for (final raw in text.split('\n')) {
      final line = raw.trim();
      if (line.isEmpty) continue;
      final lower = line.toLowerCase();
      if (lower.startsWith('commander')) {
        section = DeckSection.commander;
        continue;
      }
      if (lower.startsWith('sideboard')) {
        section = DeckSection.sideboard;
        continue;
      }
      if (lower.startsWith('deck') || lower.startsWith('mainboard')) {
        section = DeckSection.mainboard;
        continue;
      }
      final m = _line.firstMatch(line);
      if (m == null) {
        unparsed.add(line);
        continue;
      }
      entries.add(
        DeckEntryDraft(
          cardName: m.group(2)!,
          quantity: int.parse(m.group(1)!),
          section: section,
        ),
      );
    }
    return DeckImportResult(entries: entries, unparsedLines: unparsed);
  }

  @override
  bool isSupportedUrl(String text) =>
      text.trim().startsWith('https://www.moxfield.com/decks/') ||
      text.trim().startsWith('https://moxfield.com/decks/');

  @override
  Future<DeckImportResult> importFromUrl(Uri url) async =>
      throw const DeckImportException(
        'Import da link non disponibile nella demo: incolla la lista.',
      );
}
