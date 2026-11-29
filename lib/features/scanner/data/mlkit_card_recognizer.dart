import 'dart:async';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/domain/domain.dart';
import '../application/camera_card_recognizer.dart';
import '../application/card_resolver.dart';
import '../application/ocr_parser.dart';
import '../application/scan_stabilizer.dart';
import 'camera_frame_source.dart';
import 'mlkit_text_reader.dart';

/// [CardRecognizer] reale: frame della fotocamera → OCR ML Kit (latino) →
/// [OcrParser] → [ScanStabilizer] → [CardResolver] → [recognitions].
///
/// - **Throttling**: al massimo un frame in elaborazione alla volta (gli
///   altri vengono scartati) e almeno [minFrameInterval] tra due frame
///   analizzati, per non scaldare il telefono.
/// - [stop] ferma lo stream **e rilascia la fotocamera** (background,
///   schermate sopra lo scanner); [start] la riapre. Le chiamate sono
///   serializzate e una carta accettata prima di [stop] non viene emessa
///   dopo; la carta rimasta inquadrata dopo un riavvio non viene riemessa.
/// - Gli errori di un singolo frame (OCR, catalogo) vengono ignorati.
///
/// Fotocamera e OCR sono dietro [CameraFrameSource] e [OcrTextReader]:
/// la logica è testata con implementazioni finte, il codice dei plugin va
/// verificato sul dispositivo.
class MlKitCardRecognizer implements CameraCardRecognizer {
  MlKitCardRecognizer({
    required CatalogRepository catalog,
    CameraFrameSource? frameSource,
    OcrTextReader? textReader,
    this._parser = const OcrParser(),
    ScanStabilizer? stabilizer,
    CardResolver? resolver,
    this.minFrameInterval = const Duration(milliseconds: 300),
    DateTime Function()? clock,
  }) : _source = frameSource ?? PluginCameraFrameSource(),
       _readerFactory = textReader == null ? MlKitTextReader.new : null,
       _reader = textReader,
       _stabilizer = stabilizer ?? ScanStabilizer(),
       _resolver = resolver ?? CardResolver(catalog, clock: clock),
       _clock = clock ?? DateTime.now;

  final CameraFrameSource _source;
  final OcrTextReader Function()? _readerFactory;
  OcrTextReader? _reader;
  final OcrParser _parser;
  final ScanStabilizer _stabilizer;
  final CardResolver _resolver;
  final DateTime Function() _clock;
  final Duration minFrameInterval;

  final StreamController<RecognizedCard> _controller =
      StreamController<RecognizedCard>.broadcast();

  bool _running = false;
  bool _disposed = false;
  bool _busy = false;
  bool _torch = false;
  DateTime? _lastFrameAt;

  /// [start], [stop] e [dispose] vengono eseguiti uno dopo l'altro: uno
  /// [stop] chiesto mentre la fotocamera si sta ancora aprendo (app in
  /// background, schermata sopra lo scanner) la chiude appena aperta.
  Future<void> _lifecycle = Future<void>.value();

  /// Cambia a ogni [stop]: i frame in elaborazione di una sessione
  /// precedente non vengono più emessi.
  int _generation = 0;

  /// Frame scartati dal throttling (diagnostica/test).
  int droppedFrames = 0;

  /// Frame analizzati con l'OCR (diagnostica/test).
  int processedFrames = 0;

  OcrTextReader get _textReader => _reader ??= _readerFactory!();

  @override
  Stream<RecognizedCard> get recognitions => _controller.stream;

  @override
  bool get isRunning => _running;

  @override
  Future<void> start() => _serialized(() async {
    if (_running || _disposed) return;
    await _source.open();
    // Dopo un riavvio la carta bloccata resta tale: se è ancora inquadrata
    // non viene emessa di nuovo.
    _stabilizer.restart();
    _lastFrameAt = null;
    _running = true;
    try {
      await _source.startStream(_onFrame);
      if (_torch) await _source.setTorch(enabled: true);
    } on Object {
      await _stopNow();
      rethrow;
    }
  });

  @override
  Future<void> stop() => _serialized(_stopNow);

  Future<void> _stopNow() async {
    _generation++;
    if (!_running) return;
    _running = false;
    await _source.stopStream();
    await _source.close();
  }

  @override
  Future<void> setTorch({required bool enabled}) async {
    _torch = enabled;
    if (_running) await _source.setTorch(enabled: enabled);
  }

  @override
  Future<void> dispose() {
    if (_disposed) return _lifecycle;
    // Subito: uno start ancora in coda non riapre la fotocamera.
    _disposed = true;
    return _serialized(() async {
      try {
        await _stopNow();
      } finally {
        await _source.close();
        await _reader?.close();
        await _controller.close();
      }
    });
  }

  Future<void> _serialized(Future<void> Function() action) {
    final result = _lifecycle.then((_) => action());
    _lifecycle = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  @override
  Widget buildPreview(BuildContext context) => _source.buildPreview(context);

  void _onFrame(InputImage image) {
    if (!_running || _disposed) return;
    final now = _clock();
    final last = _lastFrameAt;
    if (_busy || (last != null && now.difference(last) < minFrameInterval)) {
      droppedFrames++;
      return;
    }
    _busy = true;
    _lastFrameAt = now;
    unawaited(_process(image, now, _generation));
  }

  Future<void> _process(InputImage image, DateTime at, int generation) async {
    bool current() => _running && generation == _generation;
    try {
      final frame = await _textReader.read(image);
      processedFrames++;
      if (!current()) return;
      final accepted = _stabilizer.add(_parser.parse(frame), at);
      if (accepted == null) return;
      final card = await _resolver.resolve(accepted);
      if (_controller.isClosed) return;
      if (current()) {
        _controller.add(card);
      } else {
        // Scanner fermato durante la risoluzione: la carta non è stata
        // consegnata, quindi al riavvio deve poter essere riconosciuta.
        _stabilizer.release();
      }
    } on Object catch (e, st) {
      // Un frame illeggibile non deve fermare lo scanner.
      debugPrint('MlKitCardRecognizer: frame ignorato ($e)\n$st');
    } finally {
      _busy = false;
    }
  }
}
