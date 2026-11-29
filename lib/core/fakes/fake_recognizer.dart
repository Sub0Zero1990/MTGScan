import 'dart:async';

import '../contracts/contracts.dart';
import '../domain/domain.dart';
import 'demo_data.dart';

/// Recognizer finto: con [autoPlayInterval] emette a rotazione le carte di
/// [script] finché è avviato; nei test si usa [emit] per pilotarlo.
class FakeCardRecognizer implements CardRecognizer {
  FakeCardRecognizer({this.autoPlayInterval, List<CardPrint>? script})
    : _script =
          script ??
          [
            DemoData.rhysticStudy,
            DemoData.lightningBoltIt,
            DemoData.smotheringTithe,
            DemoData.beastWithin,
          ];

  final Duration? autoPlayInterval;
  final List<CardPrint> _script;
  final StreamController<RecognizedCard> _controller =
      StreamController<RecognizedCard>.broadcast();
  final StreamController<RecognizerHealth> _health =
      StreamController<RecognizerHealth>.broadcast();
  RecognizerHealth _currentHealth = RecognizerHealth.ok;
  Timer? _timer;
  int _next = 0;
  bool _running = false;

  /// Stato della torcia (per i test).
  bool torchEnabled = false;

  @override
  Stream<RecognizedCard> get recognitions => _controller.stream;

  @override
  bool get isRunning => _running;

  @override
  RecognizerHealth get health => _currentHealth;

  @override
  Stream<RecognizerHealth> get healthChanges => _health.stream;

  /// Simula un problema persistente (o la ripresa) del riconoscimento.
  void setHealth(RecognizerHealth health) {
    if (health == _currentHealth) return;
    _currentHealth = health;
    if (!_health.isClosed) _health.add(health);
  }

  @override
  Future<void> start() async {
    _running = true;
    final interval = autoPlayInterval;
    if (interval != null) {
      _timer?.cancel();
      _timer = Timer.periodic(interval, (_) => emitNext());
    }
  }

  @override
  Future<void> stop() async {
    _running = false;
    _timer?.cancel();
    _timer = null;
    setHealth(RecognizerHealth.ok);
  }

  @override
  Future<void> setTorch({required bool enabled}) async {
    torchEnabled = enabled;
  }

  @override
  Future<void> dispose() async {
    await stop();
    await _controller.close();
    await _health.close();
  }

  /// Emette più carte insieme (carte inquadrate nello stesso frame).
  void emitAll(Iterable<CardPrint> cards) {
    for (final c in cards) {
      emit(recognitionFor(c));
    }
  }

  /// Emette la prossima carta dello script.
  void emitNext() {
    if (_script.isEmpty) return;
    final card = _script[_next % _script.length];
    _next++;
    emit(recognitionFor(card));
  }

  void emit(RecognizedCard card) {
    if (!_controller.isClosed) _controller.add(card);
  }

  /// Costruisce un [RecognizedCard] plausibile per una stampa.
  static RecognizedCard recognitionFor(
    CardPrint card, {
    List<CardPrint>? candidates,
  }) => RecognizedCard(
    reading: OcrReading(
      title: card.displayName,
      setCode: card.setCode,
      collectorNumber: card.collectorNumber,
      language: card.lang,
      rawText:
          '${card.displayName}\n${card.collectorNumber} '
          '${card.setLabel} • ${card.lang.shortLabel}',
    ),
    best: card,
    candidates: candidates ?? [card],
    confidence: 0.95,
    recognizedAt: DateTime.now(),
  );
}
