import '../domain/domain.dart';

/// Connessione OpenRouter (OAuth PKCE, chiave in [SecureStore]).
/// Owner: **WP-G**.
abstract interface class AiConnectionService {
  Stream<AiConnectionStatus> watchStatus();

  Future<AiConnectionStatus> status();

  /// Avvia il flusso OAuth PKCE. Lancia un'eccezione se annullato.
  Future<void> connect();

  Future<void> disconnect();

  /// `/api/v1/models`, con un modello marcato `recommended`.
  Future<List<AiModelInfo>> models();

  /// `null` = modello consigliato.
  Future<void> selectModel(String? modelId);
}

/// Idee di mazzo generate dall'IA. All'IA si inviano solo nomi e quantità.
/// Owner: **WP-G**.
abstract interface class AiDeckAdvisor {
  /// Idee con nomi validati sul catalogo e completamento calcolato in locale.
  Future<List<DeckIdea>> suggestIdeas(DeckIdeaRequest request);
}
