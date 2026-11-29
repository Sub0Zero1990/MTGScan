import '../domain/domain.dart';

/// Riconoscimento carte dalla fotocamera (OCR ML Kit). Owner: **WP-B**.
///
/// Ciclo di vita: [start] → ascolto di [recognitions] → [stop] / [dispose].
/// L'anteprima della fotocamera è responsabilità dell'implementazione
/// (WP-B la espone dal proprio codice di presentazione).
abstract interface class CardRecognizer {
  /// Carte riconosciute e stabilizzate (N frame concordi). Una nuova carta
  /// viene emessa solo dopo un cambio di frame.
  Stream<RecognizedCard> get recognitions;

  bool get isRunning;

  Future<void> start();

  Future<void> stop();

  /// Flash/torcia.
  Future<void> setTorch({required bool enabled});

  Future<void> dispose();
}
