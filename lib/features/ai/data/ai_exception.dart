/// Tipologie di errore dell'IA, mappate su messaggi italiani nella UI
/// (`aiErrorMessage` in `presentation/ai_error_text.dart`).
enum AiErrorKind {
  /// L'utente ha chiuso la pagina di OpenRouter.
  cancelled,

  /// Nessuna chiave salvata.
  notConnected,

  /// 401: chiave revocata o non valida.
  unauthorized,

  /// 402: credito OpenRouter esaurito.
  noCredit,

  /// 429: troppe richieste.
  rateLimited,

  /// Timeout di connessione o di risposta.
  timeout,

  /// Rete assente / host non raggiungibile.
  network,

  /// Scambio del codice OAuth rifiutato (403) o callback non valida.
  authFailed,

  /// Il modello scelto non è disponibile (404 / nessun provider adatto).
  modelUnavailable,

  /// Risposta dell'IA non interpretabile (JSON malformato, vuoto, troncato).
  invalidResponse,

  /// Errore del server OpenRouter o del provider (5xx).
  server,

  /// 403 in chat: richiesta bloccata (moderazione del provider, guardrail
  /// o permessi della chiave). La chiave resta valida: **non** si cancella.
  forbidden,

  /// Richiesta rifiutata (400) per altri motivi.
  badRequest,
}

class AiException implements Exception {
  const AiException(this.kind, [this.detail]);

  final AiErrorKind kind;

  /// Dettaglio tecnico (messaggio di OpenRouter), solo per diagnosi.
  final String? detail;

  @override
  String toString() =>
      'AiException(${kind.name}${detail == null ? '' : ': $detail'})';
}
