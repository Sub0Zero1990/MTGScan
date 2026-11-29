import '../domain/domain.dart';
import '../utils/text.dart' show cardNameKey;

/// Mazzi e liste. Owner: **WP-F**.
abstract interface class DeckRepository {
  Stream<List<Deck>> watchDecks();

  Future<List<Deck>> getDecks();

  Stream<Deck?> watchDeck(int id);

  Future<Deck?> getDeck(int id);

  Stream<List<DeckEntry>> watchEntries(int deckId);

  Future<List<DeckEntry>> getEntries(int deckId);

  Future<Deck> createDeck(DeckDraft draft, List<DeckEntryDraft> entries);

  Future<void> updateDeck(Deck deck);

  /// Sostituisce l'intera lista del mazzo.
  Future<void> replaceEntries(int deckId, List<DeckEntryDraft> entries);

  Future<void> deleteDeck(int id);

  /// Copie richieste dai mazzi **protetti** (sezioni commander + mainboard),
  /// con chiave [cardNameKey] del nome. Se più mazzi chiedono la stessa
  /// carta vale il **massimo** tra i mazzi (le copie si spostano tra mazzi),
  /// e [DeckRequirement.deckNames] li elenca tutti.
  /// Base della regola "le copie richieste dai mazzi non si pubblicano".
  Future<Map<String, DeckRequirement>> protectedRequirements();

  /// Come [protectedRequirements], ma reattivo: emette subito e a ogni
  /// modifica di mazzi **o liste** (anche [replaceEntries]). Usato dal piano
  /// annunci (WP-E) e dall'info "N carte restano fuori dagli annunci".
  Stream<Map<String, DeckRequirement>> watchProtectedRequirements();
}

/// Copie di una carta richieste dai mazzi protetti.
class DeckRequirement {
  const DeckRequirement({
    required this.cardName,
    required this.quantity,
    required this.deckNames,
  });

  final String cardName;
  final int quantity;

  /// Mazzi che la richiedono (per "Serve ad Atraxa Superfriends").
  final List<String> deckNames;

  @override
  bool operator ==(Object other) =>
      other is DeckRequirement &&
      other.cardName == cardName &&
      other.quantity == quantity &&
      _listEquals(other.deckNames, deckNames);

  @override
  int get hashCode =>
      Object.hash(cardName, quantity, Object.hashAll(deckNames));

  static bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Calcolo del completamento (possedute vs richieste, mancanti, costo).
/// Owner: **WP-F**. Usato anche da WP-G (idee IA) e WP-H (to-do Home).
abstract interface class DeckCompletionService {
  /// Completamento di un mazzo salvato; si aggiorna con inventario e lista.
  Stream<DeckCompletion> watchDeckCompletion(int deckId);

  /// Completamento di una lista arbitraria (idee IA, anteprima import).
  Future<DeckCompletion> completionFor(List<DeckEntryDraft> entries);
}

/// Import liste mazzo. Owner: **WP-F**.
abstract interface class DeckImporter {
  /// Parser tollerante di liste testuali (MTGA, Moxfield, `1 Name (SET) 123 *F*`).
  DeckImportResult parseText(String text);

  /// Import best-effort da link (Moxfield). Lancia [DeckImportException]
  /// con `suggestPaste = true` se il link non è leggibile.
  Future<DeckImportResult> importFromUrl(Uri url);

  /// `true` se il testo sembra un link supportato.
  bool isSupportedUrl(String text);
}

class DeckImportException implements Exception {
  const DeckImportException(this.message, {this.suggestPaste = true});

  final String message;

  /// Mostrare "incolla la lista" come alternativa.
  final bool suggestPaste;

  @override
  String toString() => 'DeckImportException: $message';
}
