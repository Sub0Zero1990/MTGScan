import 'dart:async';

import 'package:drift/drift.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/db/app_database.dart';
import '../../../core/domain/domain.dart';
import '../../../core/utils/streams.dart';
import '../../../core/utils/text.dart';
import 'deck_inventory_sync.dart';
import 'decks_dao.dart';

/// [DeckRepository] su Drift (tabelle `decks`, `deck_entries`).
///
/// Stessa semantica di `FakeDeckRepository` (vedi
/// `test/core/fakes/fakes_behaviour_test.dart`). La sincronizzazione dello
/// stato `inDeck` è in `DeckInventorySync`; l'unica eccezione è
/// [deleteDeck]: se è passato [inventory], prima di eliminare il mazzo ne
/// libera le copie (→ Da tenere), così nessun chiamante può lasciare righe
/// `inDeck` senza mazzo (la FK `deck_id` è `ON DELETE SET NULL`).
class DriftDeckRepository implements DeckRepository {
  DriftDeckRepository({
    required AppDatabase db,
    DateTime Function()? clock,
    this.inventory,
  }) : _db = db,
       _dao = DecksDao(db),
       _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DecksDao _dao;
  final DateTime Function() _clock;

  /// Inventario da cui liberare le copie in [deleteDeck] (facoltativo).
  final InventoryRepository? inventory;

  @override
  Stream<List<Deck>> watchDecks() =>
      _dao.watchAllDecks().map((rows) => rows.map(DecksDao.toDeck).toList());

  @override
  Future<List<Deck>> getDecks() async =>
      (await _dao.allDecks()).map(DecksDao.toDeck).toList();

  @override
  Stream<Deck?> watchDeck(int id) =>
      _dao.watchDeckRow(id).map((r) => r == null ? null : DecksDao.toDeck(r));

  @override
  Future<Deck?> getDeck(int id) async {
    final r = await _dao.deckRow(id);
    return r == null ? null : DecksDao.toDeck(r);
  }

  @override
  Stream<List<DeckEntry>> watchEntries(int deckId) => _dao
      .watchEntryRows(deckId)
      .map((rows) => rows.map(DecksDao.toEntry).toList());

  @override
  Future<List<DeckEntry>> getEntries(int deckId) async =>
      (await _dao.entryRows(deckId)).map(DecksDao.toEntry).toList();

  @override
  Future<Deck> createDeck(DeckDraft draft, List<DeckEntryDraft> entries) {
    final now = _clock();
    return _db.transaction(() async {
      final id = await _dao.insertDeck(
        DecksCompanion.insert(
          name: draft.name,
          format: draft.format,
          colors: Value(draft.colors),
          commanderNames: Value(draft.commanderNames),
          source: draft.source,
          sourceUrl: Value(draft.sourceUrl),
          bracket: Value(draft.bracket),
          protectCards: Value(draft.protectCards),
          createdAt: now,
          updatedAt: now,
        ),
      );
      await _dao.insertEntries(id, entries);
      return DecksDao.toDeck((await _dao.deckRow(id))!);
    });
  }

  @override
  Future<void> updateDeck(Deck deck) async {
    if (await _dao.deckRow(deck.id) == null) return;
    await _dao.writeDeck(DecksDao.toRow(deck.copyWith(updatedAt: _clock())));
  }

  @override
  Future<void> replaceEntries(int deckId, List<DeckEntryDraft> entries) =>
      _db.transaction(() async {
        await _dao.deleteEntries(deckId);
        await _dao.insertEntries(deckId, entries);
      });

  @override
  Future<void> deleteDeck(int id) async {
    final inv = inventory;
    if (inv != null) {
      await DeckInventorySync(inventory: inv, decks: this).release(id);
    }
    // `deck_entries` in CASCADE (PRAGMA foreign_keys = ON).
    await _dao.removeDeck(id);
  }

  @override
  Future<Map<String, DeckRequirement>> protectedRequirements() async =>
      requirementsOf(
        (await _dao.allDecks()).map(DecksDao.toDeck).toList(),
        (await _dao.allEntryRows()).map(DecksDao.toEntry).toList(),
      );

  @override
  Stream<Map<String, DeckRequirement>> watchProtectedRequirements() =>
      combineLatestList<Object>(
        [
          watchDecks(),
          _dao.watchAllEntryRows().map(
            (rows) => rows.map(DecksDao.toEntry).toList(),
          ),
        ],
      ).map((v) => requirementsOf(v[0] as List<Deck>, v[1] as List<DeckEntry>));

  /// Copie richieste dai mazzi protetti (commander + mainboard), chiave
  /// [cardNameKey]; con più mazzi vale il massimo e `deckNames` li elenca
  /// nell'ordine dei mazzi.
  static Map<String, DeckRequirement> requirementsOf(
    List<Deck> decks,
    List<DeckEntry> entries,
  ) {
    final byDeck = <int, List<DeckEntry>>{};
    for (final e in entries) {
      (byDeck[e.deckId] ??= []).add(e);
    }
    final out = <String, DeckRequirement>{};
    for (final deck in decks.where((d) => d.protectCards)) {
      final perDeck = <String, int>{};
      final names = <String, String>{};
      for (final e in byDeck[deck.id] ?? const <DeckEntry>[]) {
        if (e.section != DeckSection.commander &&
            e.section != DeckSection.mainboard) {
          continue;
        }
        final k = cardNameKey(e.cardName);
        perDeck[k] = (perDeck[k] ?? 0) + e.quantity;
        names[k] = e.cardName;
      }
      for (final MapEntry(key: k, value: qty) in perDeck.entries) {
        final prev = out[k];
        out[k] = DeckRequirement(
          cardName: names[k]!,
          quantity: prev == null || qty > prev.quantity ? qty : prev.quantity,
          deckNames: [...?prev?.deckNames, deck.name],
        );
      }
    }
    return out;
  }
}
