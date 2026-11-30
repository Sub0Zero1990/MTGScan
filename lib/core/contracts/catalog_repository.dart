import '../domain/domain.dart';

/// Catalogo carte (Scryfall + cache locale). Owner: **WP-A**.
///
/// Tutti i metodi sono "cache first": l'implementazione reale interroga
/// Scryfall solo se la cache Drift manca o è scaduta (TTL).
abstract interface class CatalogRepository {
  /// Stampa per id Scryfall (`cards/{id}`).
  Future<CardPrint?> printById(String scryfallId);

  /// Più stampe in un colpo (`cards/collection`, batch da 75).
  Future<List<CardPrint>> printsByIds(Iterable<String> scryfallIds);

  /// Risolve set + collector number (+ lingua) → stampa
  /// (`cards/{set}/{number}/{lang}`). Usato dallo scanner.
  Future<CardPrint?> printBySetAndNumber(
    String setCode,
    String collectorNumber, {
    CardLanguage? language,
  });

  /// Tutte le stampe di un nome (`cards/search` con `unique=prints`),
  /// opzionalmente filtrate per lingua. Ordinate dalla più recente.
  Future<List<CardPrint>> printsOfName(String name, {CardLanguage? language});

  /// Ricerca fuzzy sull'indice locale dei nomi (`catalog/card-names`):
  /// restituisce i nomi oracle più simili, il migliore per primo.
  /// Accetta anche nomi stampati in lingue latine non inglesi.
  Future<List<String>> suggestNames(String query, {int limit = 10});

  /// Nome oracle per [title] (titolo letto dall'OCR) solo se l'indice
  /// **locale** dei nomi ha un match sicuro: nome quasi identico, oracle o
  /// stampato, e non ambiguo. **Mai richieste di rete**: `null` se non c'è
  /// un match sicuro o se l'indice locale non è ancora pronto. Lo scanner
  /// lo usa per verificare un titolo letto senza la struttura di una carta,
  /// così un testo qualunque non diventa una ricerca fuzzy su Scryfall.
  Future<String?> localCardName(String title);

  /// Miglior stampa "di default" per un nome (fuzzy), come
  /// `cards/named?fuzzy`. `null` se non trovata.
  Future<CardPrint?> bestPrintForName(String name, {CardLanguage? language});

  /// Risolve molti nomi oracle in una stampa ciascuno (import mazzi, IA).
  /// I nomi non trovati sono assenti dalla mappa. Chiave = nome richiesto.
  Future<Map<String, CardPrint>> resolveNames(Iterable<String> names);

  /// `true` se [name] è un nome di carta esistente (validazione output IA).
  Future<bool> isKnownCardName(String name);

  /// Elenco dei set (`sets`).
  Future<List<MtgSet>> sets();

  /// Aggiorna l'indice locale dei nomi.
  Future<void> refreshNameIndex({bool force = false});
}
