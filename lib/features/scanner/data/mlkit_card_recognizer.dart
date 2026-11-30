import 'dart:async';
import 'dart:collection';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/domain/domain.dart';
import '../../../core/utils/text.dart';
import '../application/camera_card_recognizer.dart';
import '../application/card_clusterer.dart';
import '../application/card_evidence.dart';
import '../application/card_resolver.dart';
import '../application/ocr_frame.dart';
import '../application/ocr_parser.dart';
import '../application/orientation_scheduler.dart';
import '../application/recognizer_health.dart';
import '../application/scan_stabilizer.dart';
import '../application/title_verifier.dart';
import 'camera_frame_source.dart';
import 'input_image_converter.dart';
import 'mlkit_text_reader.dart';

/// Log dei tempi dello scanner (`adb logcat -s flutter`): una riga
/// `MTGScan[ocr]` per frame analizzato e una `MTGScan[card]` per carta
/// riconosciuta. Attivi per default in questa fase di taratura; si spengono
/// con `--dart-define=MTG_SCANNER_TIMING=false`.
const bool kScannerTimingLogs = bool.fromEnvironment(
  'MTG_SCANNER_TIMING',
  defaultValue: true,
);

/// [CardRecognizer] reale: frame della fotocamera → OCR ML Kit (latino) →
/// [CardClusterer] (una lista di righe per carta) → [OcrParser] →
/// [CardEvidenceGate] (solo carte vere) → [ScanStabilizer] (più carte
/// insieme) → [CardResolver] → [recognitions].
///
/// - **Solo carte vere**: una lettura passa allo stabilizzatore e al
///   catalogo solo con una prova forte (set esistente + numero, o la
///   struttura della carta) oppure, con il solo titolo dalla forma giusta,
///   se l'indice **locale** dei nomi lo riconosce ([LocalTitleVerifier]):
///   un testo qualunque non fa nessuna ricerca su Scryfall e non dà
///   nessun evento. "Non riconosciuta" (evento senza stampa) solo per le
///   carte con una prova forte che il catalogo non trova.
/// - **Throttling**: un solo frame in elaborazione alla volta; il frame
///   successivo parte appena l'OCR precedente finisce (più almeno
///   [minFrameInterval], 0 per default). I frame scartati non vengono
///   nemmeno convertiti.
/// - **Orientamento**: un frame senza carte viene riprovato, nei frame
///   successivi, con la rotazione dei metadati +90°/+270°/+180°
///   ([OrientationScheduler]); una sola lettura OCR per frame.
/// - **Velocità**: ogni lettura buona avvia subito la risoluzione nel
///   catalogo ([CardResolver.prefetch]; il solo titolo dal secondo frame
///   che lo legge), così all'accettazione la stampa è già pronta; le carte accettate insieme si risolvono in parallelo e
///   vengono emesse nell'ordine dello stabilizzatore, senza bloccare l'OCR.
/// - [stop] ferma lo stream **e rilascia la fotocamera** (background,
///   schermate sopra lo scanner); [start] la riapre. Le chiamate sono
///   serializzate e una carta accettata prima di [stop] non viene emessa
///   dopo; le carte rimaste inquadrate dopo un riavvio non vengono riemesse.
/// - Gli errori di un singolo frame (OCR, conversione) vengono ignorati;
///   quelli persistenti, o l'assenza di frame, cambiano [health]
///   ([RecognizerHealthMonitor]). Dopo un errore OCR persistente il
///   prossimo [start] ricrea il riconoscitore di ML Kit.
///
/// Fotocamera e OCR sono dietro [CameraFrameSource] e [OcrTextReader]:
/// la logica è testata con implementazioni finte, il codice dei plugin va
/// verificato sul dispositivo.
class MlKitCardRecognizer implements CameraCardRecognizer {
  MlKitCardRecognizer({
    required CatalogRepository catalog,
    CameraFrameSource? frameSource,
    OcrTextReader? textReader,
    OcrTextReader Function()? textReaderFactory,
    this._parser = const OcrParser(),
    this._clusterer = const CardClusterer(),
    this._gate = const CardEvidenceGate(),
    ScanStabilizer? stabilizer,
    CardResolver? resolver,
    RecognizerHealthMonitor? healthMonitor,
    OrientationScheduler? orientation,
    this.minFrameInterval = Duration.zero,
    this.healthCheckInterval = const Duration(seconds: 1),
    this.timingLogs = kScannerTimingLogs,
    DateTime Function()? clock,
  }) : _source = frameSource ?? PluginCameraFrameSource(),
       _readerFactory = textReader == null
           ? (textReaderFactory ?? MlKitTextReader.new)
           : null,
       _reader = textReader,
       _stabilizer = stabilizer ?? ScanStabilizer(),
       _resolver = resolver ?? CardResolver(catalog, clock: clock),
       _titles = LocalTitleVerifier(catalog, clock: clock),
       _monitor = healthMonitor ?? RecognizerHealthMonitor(),
       _orientation = orientation ?? OrientationScheduler(),
       _clock = clock ?? DateTime.now;

  final CameraFrameSource _source;
  final OcrTextReader Function()? _readerFactory;
  OcrTextReader? _reader;
  final OcrParser _parser;
  final CardClusterer _clusterer;
  final CardEvidenceGate _gate;
  final LocalTitleVerifier _titles;
  final ScanStabilizer _stabilizer;
  final CardResolver _resolver;
  final RecognizerHealthMonitor _monitor;
  final OrientationScheduler _orientation;
  final DateTime Function() _clock;
  final Duration minFrameInterval;
  final Duration healthCheckInterval;
  final bool timingLogs;

  final StreamController<RecognizedCard> _controller =
      StreamController<RecognizedCard>.broadcast();
  final StreamController<RecognizerHealth> _healthController =
      StreamController<RecognizerHealth>.broadcast();

  bool _running = false;
  bool _disposed = false;
  bool _busy = false;
  bool _torch = false;
  bool _recreateReader = false;
  DateTime? _lastFrameAt;
  Timer? _healthTimer;

  /// [start], [stop] e [dispose] vengono eseguiti uno dopo l'altro: uno
  /// [stop] chiesto mentre la fotocamera si sta ancora aprendo (app in
  /// background, schermata sopra lo scanner) la chiude appena aperta.
  Future<void> _lifecycle = Future<void>.value();

  /// Emissioni in ordine (le risoluzioni corrono in parallelo).
  Future<void> _emissions = Future<void>.value();

  /// Cambia a ogni [stop]: i frame in elaborazione di una sessione
  /// precedente non vengono più emessi.
  int _generation = 0;

  /// Frame scartati dal throttling (diagnostica/test).
  int droppedFrames = 0;

  /// Frame analizzati con l'OCR (diagnostica/test).
  int processedFrames = 0;

  /// Rotazioni in più usate per gli ultimi frame (diagnostica/test).
  final List<int> rotationsTried = [];

  /// Verifiche di titoli sull'indice locale dei nomi (diagnostica/test).
  int get localTitleChecks => _titles.checks;

  OcrTextReader get _textReader => _reader ??= _readerFactory!();

  @override
  Stream<RecognizedCard> get recognitions => _controller.stream;

  @override
  RecognizerHealth get health => _monitor.health;

  @override
  Stream<RecognizerHealth> get healthChanges => _healthController.stream;

  @override
  bool get isRunning => _running;

  @override
  Future<void> start() => _serialized(() async {
    if (_running || _disposed) return;
    if (_recreateReader && _readerFactory != null) {
      // "Riprova" dopo un errore OCR persistente: riconoscitore nuovo.
      _recreateReader = false;
      final old = _reader;
      _reader = null;
      // Senza aspettare: un riconoscitore bloccato potrebbe non rispondere
      // nemmeno alla chiusura, e la fotocamera non si riaprirebbe più.
      if (old != null) {
        unawaited(
          Future.sync(old.close).catchError((Object e) {
            debugPrint('MlKitCardRecognizer: chiusura OCR ($e)');
          }),
        );
      }
    }
    unawaited(_resolver.warmUp());
    await _source.open();
    // Dopo un riavvio le carte bloccate restano tali: se sono ancora
    // inquadrate non vengono emesse di nuovo.
    _stabilizer.restart();
    _orientation.reset();
    _previousReadings.clear();
    _lastFrameAt = null;
    _busy = false;
    _running = true;
    _report(_monitor.start(_clock()));
    try {
      await _source.startStream(
        wantsFrame: _wantsFrame,
        onFrame: _onFrame,
        onFrameError: _onFrameError,
      );
      _report(_monitor.streamStarted(_clock()));
      if (_torch) await _source.setTorch(enabled: true);
    } on Object {
      await _stopNow();
      rethrow;
    }
    _healthTimer?.cancel();
    _healthTimer = Timer.periodic(healthCheckInterval, (_) => checkHealth());
  });

  @override
  Future<void> stop() => _serialized(_stopNow);

  Future<void> _stopNow() async {
    _generation++;
    _healthTimer?.cancel();
    _healthTimer = null;
    _report(_monitor.stop());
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
        final reader = _reader;
        if (reader != null) {
          // Senza aspettare un riconoscitore bloccato (vedi [start]).
          unawaited(Future.sync(reader.close).catchError((Object _) {}));
        }
        await _controller.close();
        await _healthController.close();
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

  /// Controllo periodico dello stato (fotocamera che non manda frame).
  @visibleForTesting
  void checkHealth() {
    if (_running) _report(_monitor.check(_clock()));
  }

  void _report(bool changed) {
    // OCR guasto (errori o bloccato): "Riprova" ricrea il riconoscitore.
    if (_monitor.health == RecognizerHealth.textRecognitionFailing) {
      _recreateReader = true;
    }
    if (changed && !_healthController.isClosed) {
      _healthController.add(_monitor.health);
    }
  }

  bool _wantsFrame() {
    if (!_running || _disposed) return false;
    final now = _clock();
    _report(_monitor.frameArrived(now));
    final last = _lastFrameAt;
    if (_busy || (last != null && now.difference(last) < minFrameInterval)) {
      droppedFrames++;
      return false;
    }
    _busy = true;
    _lastFrameAt = now;
    return true;
  }

  void _onFrame(InputImage image) {
    if (!_running || _disposed) {
      _busy = false;
      return;
    }
    _report(_monitor.conversionSucceeded(_clock()));
    unawaited(_process(image, _lastFrameAt ?? _clock(), _generation));
  }

  int _conversionErrors = 0;

  void _onFrameError(Object error) {
    _busy = false;
    if (!_running || _disposed) return;
    _conversionErrors++;
    if (_conversionErrors == 1 || _conversionErrors % 50 == 0) {
      debugPrint(
        'MlKitCardRecognizer: frame non convertibile '
        '($_conversionErrors) $error',
      );
    }
    _report(_monitor.conversionFailed(_clock()));
  }

  Future<void> _process(InputImage image, DateTime at, int generation) async {
    bool current() => _running && generation == _generation;
    final offset = _orientation.next(settled: !_stabilizer.hasPending);
    rotationsTried.add(offset);
    if (rotationsTried.length > 32) rotationsTried.removeAt(0);
    final watch = Stopwatch()..start();
    List<AcceptedReading> accepted;
    try {
      final OcrFrame frame;
      try {
        _report(_monitor.ocrStarted(_clock()));
        frame = await _textReader.read(withExtraRotation(image, offset));
      } on Object catch (e, st) {
        if (!current()) return;
        _recordOcrError(e, st);
        return;
      }
      final ocrMs = watch.elapsedMilliseconds;
      processedFrames++;
      if (!current()) return;
      _report(_monitor.ocrSucceeded(_clock()));
      final clusters = _clusterer.cluster(frame);
      final readings = <OcrReading>[];
      var cardsSeen = 0;
      for (final c in clusters) {
        final r = _parser.parse(c.frame);
        if (ScanStabilizer.isEmptyReading(r)) continue;
        final evidence = _gate.assess(c, r, isKnownSet: _resolver.isKnownSet);
        if (evidence == CardEvidence.none) continue;
        cardsSeen++;
        if (evidence.isStrong) {
          _rememberStrong(r);
          readings.add(r);
        } else if (_titles.verified(r.title!) != null) {
          // Solo titolo, riconosciuto dall'indice locale dei nomi; finché
          // la verifica non è pronta la lettura aspetta il frame dopo.
          readings.add(r);
        }
      }
      _orientation.report(offset, found: cardsSeen > 0);
      // Risoluzione speculativa: all'accettazione la stampa è già pronta.
      final previous = _previousReadings[offset] ?? const [];
      for (final r in readings) {
        final verified = _verifiedName(r);
        if (verified != null) {
          _resolver.prefetch(r, verifiedName: verified);
        } else if (_worthPrefetching(r, previous)) {
          _resolver.prefetch(r);
        }
      }
      _previousReadings[offset] = readings;
      accepted = _stabilizer.addFrame(readings, at, view: offset);
      if (timingLogs) {
        debugPrint(
          'MTGScan[ocr] ${ocrMs}ms ocr · '
          '${watch.elapsedMilliseconds - ocrMs}ms analisi · '
          '${frame.lines.length} righe · ${readings.length} carte · '
          'rot +$offset°',
        );
      }
    } on Object catch (e, st) {
      debugPrint('MlKitCardRecognizer: frame ignorato ($e)\n$st');
      return;
    } finally {
      // Un OCR di una sessione precedente (stop + start mentre leggeva) non
      // libera il posto di quello in corso adesso: [start] lo ha già fatto.
      if (generation == _generation) _busy = false;
    }
    if (accepted.isNotEmpty) _emit(accepted, generation);
  }

  /// Letture dell'ultimo frame di ogni rotazione (per [_worthPrefetching]).
  final Map<int, List<OcrReading>> _previousReadings = {};

  /// Titoli (normalizzati) letti con una prova forte di recente: una carta
  /// accettata con uno di questi titoli si cerca come carta vera.
  final LinkedHashMap<String, bool> _strongTitles = LinkedHashMap();

  void _rememberStrong(OcrReading r) {
    final title = r.title;
    if (title == null) return;
    final key = normalizeCardName(title);
    _strongTitles
      ..remove(key)
      ..[key] = true;
    if (_strongTitles.length > 256) {
      _strongTitles.remove(_strongTitles.keys.first);
    }
  }

  /// Prova forte per una lettura (anche fusa dallo stabilizzatore): set
  /// esistente + numero, o un titolo letto con la struttura della carta.
  bool _isStrong(OcrReading r) {
    final set = r.setCode;
    final number = r.collectorNumber;
    if (set != null &&
        number != null &&
        CardEvidenceGate.isPlausibleNumber(number) &&
        _resolver.isKnownSet(set)) {
      return true;
    }
    final title = r.title;
    return title != null && _strongTitles.containsKey(normalizeCardName(title));
  }

  /// Nome verificato sull'indice locale per una lettura senza prova forte.
  String? _verifiedName(OcrReading r) {
    if (_isStrong(r)) return null;
    final title = r.title;
    return title == null ? null : _titles.verified(title);
  }

  /// Una lettura con set + numero (riga collezionista: quasi certamente una
  /// carta) si risolve subito; una con il solo titolo solo se l'ultimo
  /// frame con la stessa rotazione ha letto lo stesso titolo: un titolo
  /// letto ogni volta un po' diverso farebbe altrimenti una ricerca per
  /// nome (fuzzy su Scryfall, 2 al secondo) a ogni frame. Le letture solo
  /// titolo servono 3 frame per l'accettazione: il prefetch dal secondo è
  /// ancora in anticipo.
  static bool _worthPrefetching(OcrReading r, List<OcrReading> previous) =>
      (r.setCode != null && r.collectorNumber != null) ||
      previous.any((p) => ScanStabilizer.sameCard(p, r) == true);

  void _recordOcrError(Object e, StackTrace st) {
    _report(_monitor.ocrFailed(_clock()));
    final n = _monitor.consecutiveOcrErrors;
    if (n == 1 || n % 20 == 0) {
      debugPrint('MlKitCardRecognizer: OCR fallito ($n di fila) $e\n$st');
    }
  }

  /// Risolve in parallelo le carte accettate nello stesso frame e le
  /// emette nell'ordine dello stabilizzatore, dopo quelle precedenti.
  ///
  /// Una carta senza prova forte (solo il titolo verificato in locale) si
  /// cerca solo per quel nome e, se non si trova, non viene emessa (resta
  /// bloccata finché è inquadrata: nessun "non riconosciuta" per testo che
  /// non è una carta).
  void _emit(List<AcceptedReading> accepted, int generation) {
    final resolving = [for (final a in accepted) _resolveAccepted(a.reading)];
    final started = _clock();
    _emissions = _emissions.then((_) async {
      final results = await Future.wait(resolving);
      for (var i = 0; i < accepted.length; i++) {
        final (card, strong) = results[i];
        if (_controller.isClosed) return;
        if (card != null && !strong && card.best == null) {
          // Titolo verificato ma nessuna stampa: non è una carta da
          // segnalare.
          continue;
        }
        if (card != null && _running && generation == _generation) {
          _controller.add(card);
          if (timingLogs) {
            final now = _clock();
            debugPrint(
              'MTGScan[card] ${card.best?.oracleName ?? 'non risolta'} '
              '(${card.reading.setCode ?? '-'} '
              '${card.reading.collectorNumber ?? '-'}) in '
              '${now.difference(accepted[i].firstSeenAt).inMilliseconds}ms '
              'dal primo frame · ${accepted[i].frames} frame · risolta in '
              '${now.difference(started).inMilliseconds}ms',
            );
          }
        } else {
          // Non consegnata (scanner fermato o errore): se è ancora
          // inquadrata deve poter essere riconosciuta di nuovo.
          _stabilizer.release(accepted[i].reading);
        }
      }
    });
  }

  /// Risoluzione di una carta accettata e se aveva una prova forte.
  Future<(RecognizedCard?, bool)> _resolveAccepted(OcrReading reading) async {
    try {
      if (_isStrong(reading)) return (await _resolver.resolve(reading), true);
      final title = reading.title;
      final name = title == null ? null : await _titles.check(title);
      if (name == null) {
        return (
          RecognizedCard(reading: reading, recognizedAt: _clock()),
          false,
        );
      }
      return (await _resolver.resolve(reading, verifiedName: name), false);
    } on Object catch (e) {
      debugPrint('MlKitCardRecognizer: risoluzione fallita ($e)');
      return (null, false);
    }
  }
}
