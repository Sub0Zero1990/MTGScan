import '../../../core/domain/domain.dart';

/// Decide lo stato del riconoscimento ([RecognizerHealth]) dagli eventi
/// dei frame. Gli errori isolati non contano: serve un problema
/// persistente, e lo stato torna `ok` appena un frame va a buon fine.
///
/// - `noFrames`: nessun frame dalla fotocamera per [noFramesAfter];
/// - `unsupportedFrames`: [errorThreshold] frame di fila non convertibili;
/// - `textRecognitionFailing`: [errorThreshold] errori OCR di fila, oppure
///   almeno due di fila e nessuna lettura riuscita da [failingAfter],
///   oppure una lettura in corso da più di [ocrTimeout] (OCR bloccato: non
///   risponde né con un risultato né con un errore).
///
/// Puro Dart: il tempo arriva dal chiamante.
class RecognizerHealthMonitor {
  RecognizerHealthMonitor({
    this.errorThreshold = 5,
    this.failingAfter = const Duration(seconds: 3),
    this.noFramesAfter = const Duration(seconds: 3),
    this.ocrTimeout = const Duration(seconds: 6),
  });

  final int errorThreshold;
  final Duration failingAfter;
  final Duration noFramesAfter;
  final Duration ocrTimeout;

  RecognizerHealth _health = RecognizerHealth.ok;
  bool _running = false;
  DateTime? _startedAt;
  DateTime? _lastFrameAt;
  DateTime? _lastOcrSuccessAt;
  DateTime? _ocrStartedAt;
  int _conversionErrors = 0;
  int _ocrErrors = 0;

  RecognizerHealth get health => _health;

  /// Errori OCR consecutivi (diagnostica).
  int get consecutiveOcrErrors => _ocrErrors;

  /// Avvio dello stream: si riparte da zero.
  bool start(DateTime at) {
    _running = true;
    _startedAt = at;
    _lastFrameAt = null;
    _lastOcrSuccessAt = null;
    _ocrStartedAt = null;
    _conversionErrors = 0;
    _ocrErrors = 0;
    return _set(RecognizerHealth.ok);
  }

  /// Lo stream è partito (la fotocamera può metterci un po'): l'attesa del
  /// primo frame per `noFrames` conta da qui, se non ne è ancora arrivato
  /// nessuno.
  bool streamStarted(DateTime at) {
    if (_running && _lastFrameAt == null) _startedAt = at;
    return _evaluate(at);
  }

  /// Recognizer fermo: sempre `ok`.
  bool stop() {
    _running = false;
    _ocrStartedAt = null;
    return _set(RecognizerHealth.ok);
  }

  /// Un frame è arrivato dalla fotocamera (anche se poi scartato).
  bool frameArrived(DateTime at) {
    _lastFrameAt = at;
    return _evaluate(at);
  }

  bool conversionSucceeded(DateTime at) {
    _conversionErrors = 0;
    return _evaluate(at);
  }

  bool conversionFailed(DateTime at) {
    _conversionErrors++;
    return _evaluate(at);
  }

  /// Una lettura OCR è partita (finisce con [ocrSucceeded] o [ocrFailed]).
  bool ocrStarted(DateTime at) {
    _ocrStartedAt = at;
    return _evaluate(at);
  }

  bool ocrSucceeded(DateTime at) {
    _ocrStartedAt = null;
    _ocrErrors = 0;
    _lastOcrSuccessAt = at;
    return _evaluate(at);
  }

  bool ocrFailed(DateTime at) {
    _ocrStartedAt = null;
    _ocrErrors++;
    return _evaluate(at);
  }

  /// Controllo periodico (nessun frame per un po'). Restituisce `true` se
  /// lo stato è cambiato.
  bool check(DateTime at) => _evaluate(at);

  bool _evaluate(DateTime at) {
    if (!_running) return _set(RecognizerHealth.ok);
    final lastFrame = _lastFrameAt ?? _startedAt;
    if (lastFrame != null && at.difference(lastFrame) >= noFramesAfter) {
      return _set(RecognizerHealth.noFrames);
    }
    if (_conversionErrors >= errorThreshold) {
      return _set(RecognizerHealth.unsupportedFrames);
    }
    final lastGood = _lastOcrSuccessAt ?? _startedAt;
    final stale = lastGood != null && at.difference(lastGood) >= failingAfter;
    final ocrStartedAt = _ocrStartedAt;
    final hung =
        ocrStartedAt != null && at.difference(ocrStartedAt) >= ocrTimeout;
    if (_ocrErrors >= errorThreshold || (_ocrErrors >= 2 && stale) || hung) {
      return _set(RecognizerHealth.textRecognitionFailing);
    }
    return _set(RecognizerHealth.ok);
  }

  bool _set(RecognizerHealth h) {
    if (h == _health) return false;
    _health = h;
    return true;
  }
}
