import '../domain/domain.dart';

/// Riconoscimento carte dalla fotocamera (OCR ML Kit). Owner: **WP-B**.
///
/// Ciclo di vita: [start] → ascolto di [recognitions] → [stop] / [dispose].
/// L'anteprima della fotocamera è responsabilità dell'implementazione
/// (WP-B la espone dal proprio codice di presentazione).
abstract interface class CardRecognizer {
  /// Carte riconosciute e stabilizzate, **una per evento**, anche più carte
  /// inquadrate insieme (in qualunque punto e orientamento): ogni carta
  /// viene emessa una volta quando diventa stabile (N frame concordi) e
  /// non di nuovo finché resta inquadrata; tolta e rimessa è una nuova
  /// copia. Due copie della stessa carta inquadrate insieme sono due
  /// eventi. Le carte stabilizzate nello stesso frame arrivano una dopo
  /// l'altra. Solo carte vere: le scritte che non sono carte (scatole,
  /// libri, cartellini) non producono eventi né ricerche; un evento senza
  /// `best` è una carta vista con certezza ma non trovata nel catalogo.
  Stream<RecognizedCard> get recognitions;

  /// Stato del riconoscimento del testo mentre il recognizer è avviato
  /// (`ok` da fermo). Cambia solo per problemi persistenti e torna `ok` da
  /// solo quando i frame vengono di nuovo letti, oppure a [stop].
  RecognizerHealth get health;

  /// Cambiamenti di [health] (broadcast, solo quando cambia).
  Stream<RecognizerHealth> get healthChanges;

  bool get isRunning;

  Future<void> start();

  Future<void> stop();

  /// Flash/torcia.
  Future<void> setTorch({required bool enabled});

  Future<void> dispose();
}
