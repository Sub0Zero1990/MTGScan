import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/domain/domain.dart';

part 'decks_dao.g.dart';

/// Accesso alle tabelle `decks` e `deck_entries` (WP-F).
@DriftAccessor(tables: [Decks, DeckEntries])
class DecksDao extends DatabaseAccessor<AppDatabase> with _$DecksDaoMixin {
  DecksDao(super.attachedDatabase);

  // ------------------------------------------------------------------ Mazzi

  Stream<List<DeckRow>> watchAllDecks() =>
      (select(decks)..orderBy([(d) => OrderingTerm.asc(d.id)])).watch();

  Future<List<DeckRow>> allDecks() =>
      (select(decks)..orderBy([(d) => OrderingTerm.asc(d.id)])).get();

  Stream<DeckRow?> watchDeckRow(int id) =>
      (select(decks)..where((d) => d.id.equals(id))).watchSingleOrNull();

  Future<DeckRow?> deckRow(int id) =>
      (select(decks)..where((d) => d.id.equals(id))).getSingleOrNull();

  Future<int> insertDeck(DecksCompanion deck) => into(decks).insert(deck);

  Future<void> writeDeck(DeckRow row) => update(decks).replace(row);

  Future<int> removeDeck(int id) =>
      (delete(decks)..where((d) => d.id.equals(id))).go();

  // ------------------------------------------------------------------ Liste

  Stream<List<DeckEntryRow>> watchEntryRows(int deckId) =>
      (select(deckEntries)
            ..where((e) => e.deckId.equals(deckId))
            ..orderBy([(e) => OrderingTerm.asc(e.id)]))
          .watch();

  Future<List<DeckEntryRow>> entryRows(int deckId) =>
      (select(deckEntries)
            ..where((e) => e.deckId.equals(deckId))
            ..orderBy([(e) => OrderingTerm.asc(e.id)]))
          .get();

  Stream<List<DeckEntryRow>> watchAllEntryRows() =>
      (select(deckEntries)..orderBy([(e) => OrderingTerm.asc(e.id)])).watch();

  Future<List<DeckEntryRow>> allEntryRows() =>
      (select(deckEntries)..orderBy([(e) => OrderingTerm.asc(e.id)])).get();

  Future<void> insertEntries(int deckId, List<DeckEntryDraft> drafts) => batch(
    (b) => b.insertAll(deckEntries, [
      for (final d in drafts)
        DeckEntriesCompanion.insert(
          deckId: deckId,
          cardName: d.cardName,
          quantity: Value(d.quantity),
          section: d.section,
          scryfallId: Value(d.scryfallId),
          setCode: Value(d.setCode),
          collectorNumber: Value(d.collectorNumber),
          foil: Value(d.foil),
        ),
    ]),
  );

  Future<int> deleteEntries(int deckId) =>
      (delete(deckEntries)..where((e) => e.deckId.equals(deckId))).go();

  // ------------------------------------------------------------- Conversioni

  static Deck toDeck(DeckRow r) => Deck(
    id: r.id,
    name: r.name,
    format: r.format,
    colors: r.colors,
    commanderNames: r.commanderNames,
    source: r.source,
    sourceUrl: r.sourceUrl,
    bracket: r.bracket,
    protectCards: r.protectCards,
    createdAt: r.createdAt,
    updatedAt: r.updatedAt,
  );

  static DeckRow toRow(Deck d) => DeckRow(
    id: d.id,
    name: d.name,
    format: d.format,
    colors: d.colors,
    commanderNames: d.commanderNames,
    source: d.source,
    sourceUrl: d.sourceUrl,
    bracket: d.bracket,
    protectCards: d.protectCards,
    createdAt: d.createdAt,
    updatedAt: d.updatedAt,
  );

  static DeckEntry toEntry(DeckEntryRow r) => DeckEntry(
    id: r.id,
    deckId: r.deckId,
    cardName: r.cardName,
    quantity: r.quantity,
    section: r.section,
    scryfallId: r.scryfallId,
    setCode: r.setCode,
    collectorNumber: r.collectorNumber,
    foil: r.foil,
  );
}
