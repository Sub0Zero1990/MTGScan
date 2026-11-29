import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/scanner/application/camera_card_recognizer.dart';
import 'package:mtg_scanner/features/scanner/application/card_resolver.dart';
import 'package:mtg_scanner/features/scanner/application/ocr_frame.dart';
import 'package:mtg_scanner/features/scanner/application/scan_stabilizer.dart';
import 'package:mtg_scanner/features/scanner/data/camera_frame_source.dart';
import 'package:mtg_scanner/features/scanner/data/mlkit_card_recognizer.dart';
import 'package:mtg_scanner/features/scanner/data/mlkit_text_reader.dart';

import '../../fakes/fakes.dart';

class _FakeFrameSource implements CameraFrameSource {
  final List<String> calls = [];
  void Function(InputImage)? _onFrame;
  bool torch = false;

  /// Con [openGate] l'apertura resta in sospeso finché il test non la
  /// completa (fotocamera lenta a inizializzarsi).
  Completer<void>? openGate;
  bool opened = false;

  @override
  Future<void> open() async {
    calls.add('open');
    if (openGate != null) await openGate!.future;
    opened = true;
  }

  @override
  Future<void> startStream(void Function(InputImage frame) onFrame) async {
    calls.add('start');
    _onFrame = onFrame;
  }

  @override
  Future<void> stopStream() async {
    calls.add('stopStream');
    _onFrame = null;
  }

  @override
  Future<void> setTorch({required bool enabled}) async {
    calls.add('torch:$enabled');
    torch = enabled;
  }

  @override
  Future<void> close() async {
    calls.add('close');
    opened = false;
    _onFrame = null;
  }

  @override
  Widget buildPreview(BuildContext context) =>
      const SizedBox(key: ValueKey('fake-camera-preview'));

  void frame() => _onFrame?.call(_image);
}

final _image = InputImage.fromBytes(
  bytes: Uint8List(4),
  metadata: InputImageMetadata(
    size: const Size(2, 2),
    rotation: InputImageRotation.rotation90deg,
    format: InputImageFormat.nv21,
    bytesPerRow: 2,
  ),
);

/// Restituisce a rotazione i testi in [script]; con [gate] ogni lettura
/// resta in sospeso finché il test non la completa.
class _ScriptedReader implements OcrTextReader {
  _ScriptedReader(this.script);

  final List<String> script;
  int reads = 0;
  bool closed = false;
  Completer<void>? gate;
  bool fail = false;

  @override
  Future<OcrFrame> read(InputImage image) async {
    final text = script[reads % script.length];
    reads++;
    if (gate != null) await gate!.future;
    if (fail) throw StateError('OCR');
    return OcrFrame.fromText(text);
  }

  @override
  Future<void> close() async => closed = true;
}

/// Resolver che resta in sospeso finché il test non completa [gate].
class _GatedResolver extends CardResolver {
  _GatedResolver() : super(FakeCatalogRepository());

  final Completer<void> gate = Completer<void>();

  @override
  Future<RecognizedCard> resolve(OcrReading reading) async {
    await gate.future;
    return super.resolve(reading);
  }
}

const _rhysticText = 'Rhystic Study 2U\nEnchantment\n025/271 R\nWOT • EN';

void main() {
  late _FakeFrameSource source;
  late _ScriptedReader reader;
  late DateTime now;
  late MlKitCardRecognizer recognizer;
  late List<RecognizedCard> emitted;
  StreamSubscription<RecognizedCard>? sub;

  setUp(() {
    source = _FakeFrameSource();
    reader = _ScriptedReader([_rhysticText]);
    now = DateTime(2026, 11, 20, 18);
    recognizer = MlKitCardRecognizer(
      catalog: FakeCatalogRepository(),
      frameSource: source,
      textReader: reader,
      stabilizer: ScanStabilizer(cooldown: Duration.zero),
      clock: () => now,
    );
    emitted = [];
    sub = recognizer.recognitions.listen(emitted.add);
  });

  tearDown(() async {
    await sub?.cancel();
    await recognizer.dispose();
  });

  /// Un frame ogni 400 ms (sopra l'intervallo minimo di 300 ms).
  Future<void> frames(
    int n, {
    Duration step = const Duration(milliseconds: 400),
  }) async {
    for (var i = 0; i < n; i++) {
      now = now.add(step);
      source.frame();
      await pumpEventQueue();
    }
  }

  test('è un CameraCardRecognizer con l\'anteprima della sorgente', () {
    expect(recognizer, isA<CameraCardRecognizer>());
  });

  test(
    'start apre la fotocamera e avvia lo stream; stop la rilascia',
    () async {
      expect(recognizer.isRunning, isFalse);
      await recognizer.start();
      expect(recognizer.isRunning, isTrue);
      expect(source.calls, ['open', 'start']);
      await recognizer.start(); // idempotente
      expect(source.calls, ['open', 'start']);
      await recognizer.stop();
      expect(recognizer.isRunning, isFalse);
      expect(source.calls, ['open', 'start', 'stopStream', 'close']);
    },
  );

  test('2 frame concordi (lettura forte) → una carta risolta, poi niente '
      'doppioni', () async {
    await recognizer.start();
    await frames(1);
    expect(emitted, isEmpty);
    await frames(1);
    await pumpEventQueue();
    expect(emitted, hasLength(1));
    expect(emitted.single.best, DemoData.rhysticStudy);
    expect(emitted.single.reading.collectorNumber, '25');
    await frames(10);
    expect(emitted, hasLength(1));
  });

  test('throttling: i frame troppo ravvicinati vengono scartati', () async {
    await recognizer.start();
    await frames(5, step: const Duration(milliseconds: 100));
    // Il primo viene analizzato, i successivi entro 300 ms no.
    expect(reader.reads, 2);
    expect(recognizer.droppedFrames, 3);
  });

  test('throttling: un frame alla volta mentre l\'OCR lavora', () async {
    reader.gate = Completer<void>();
    await recognizer.start();
    await frames(4);
    expect(reader.reads, 1);
    expect(recognizer.droppedFrames, 3);
    reader.gate!.complete();
    reader.gate = null;
    await pumpEventQueue();
    await frames(1);
    expect(reader.reads, 2);
  });

  test('un errore OCR su un frame non ferma lo scanner', () async {
    reader.fail = true;
    await recognizer.start();
    await frames(3);
    expect(emitted, isEmpty);
    reader.fail = false;
    await frames(3);
    await pumpEventQueue();
    expect(emitted, hasLength(1));
  });

  test('nessuna carta dopo stop', () async {
    await recognizer.start();
    await frames(1);
    await recognizer.stop();
    await frames(3);
    expect(emitted, isEmpty);
  });

  test('torcia: ricordata e riapplicata al riavvio', () async {
    await recognizer.setTorch(enabled: true);
    expect(source.calls, isEmpty);
    await recognizer.start();
    expect(source.torch, isTrue);
    await recognizer.setTorch(enabled: false);
    expect(source.torch, isFalse);
  });

  test('dispose chiude OCR e stream', () async {
    await recognizer.start();
    await recognizer.dispose();
    expect(reader.closed, isTrue);
    expect(source.calls.last, 'close');
    await recognizer.start(); // dopo dispose non riparte
    expect(recognizer.isRunning, isFalse);
  });

  test('stop durante l\'apertura: la fotocamera non resta accesa', () async {
    source.openGate = Completer<void>();
    final starting = recognizer.start();
    await pumpEventQueue();
    final stopping = recognizer.stop();
    source.openGate!.complete();
    await starting;
    await stopping;
    expect(recognizer.isRunning, isFalse);
    expect(source.opened, isFalse);
  });

  test('dispose durante l\'apertura: la fotocamera viene rilasciata', () async {
    source.openGate = Completer<void>();
    final starting = recognizer.start();
    await pumpEventQueue();
    final disposing = recognizer.dispose();
    source.openGate!.complete();
    await starting;
    await disposing;
    expect(recognizer.isRunning, isFalse);
    expect(source.opened, isFalse);
  });

  test(
    'una carta risolta dopo stop non arriva nella sessione successiva',
    () async {
      final resolver = _GatedResolver();
      final r = MlKitCardRecognizer(
        catalog: FakeCatalogRepository(),
        frameSource: source,
        textReader: reader,
        stabilizer: ScanStabilizer(cooldown: Duration.zero),
        resolver: resolver,
        clock: () => now,
      );
      final got = <RecognizedCard>[];
      final s = r.recognitions.listen(got.add);
      addTearDown(() async {
        await s.cancel();
        await r.dispose();
      });
      await r.start();
      await frames(3); // accettata, risoluzione in sospeso
      await r.stop();
      await r.start();
      resolver.gate.complete();
      await pumpEventQueue();
      expect(got, isEmpty);
      // Non consegnata: se è ancora inquadrata viene riconosciuta di nuovo.
      await frames(3);
      await pumpEventQueue();
      expect(got, hasLength(1));
    },
  );

  test(
    'dopo un riavvio la carta ancora inquadrata non viene emessa di nuovo',
    () async {
      await recognizer.start();
      await frames(3);
      await pumpEventQueue();
      expect(emitted, hasLength(1));
      // Es. ritorno da Conferma carta o dal background.
      await recognizer.stop();
      await recognizer.start();
      await frames(6);
      expect(emitted, hasLength(1));
      // Tolta e rimessa: è una seconda copia.
      reader.script
        ..clear()
        ..add('');
      await frames(3);
      reader.script
        ..clear()
        ..add(_rhysticText);
      await frames(3);
      await pumpEventQueue();
      expect(emitted, hasLength(2));
    },
  );
}
