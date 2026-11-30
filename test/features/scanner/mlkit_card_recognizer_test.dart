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
import 'fixtures/card_scenes.dart';
import 'fixtures/non_card_scenes.dart';

class _FakeFrameSource implements CameraFrameSource {
  final List<String> calls = [];
  bool Function()? _wantsFrame;
  void Function(InputImage)? _onFrame;
  void Function(Object)? _onFrameError;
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
  Future<void> startStream({
    required bool Function() wantsFrame,
    required void Function(InputImage frame) onFrame,
    required void Function(Object error) onFrameError,
  }) async {
    calls.add('start');
    _wantsFrame = wantsFrame;
    _onFrame = onFrame;
    _onFrameError = onFrameError;
  }

  @override
  Future<void> stopStream() async {
    calls.add('stopStream');
    _wantsFrame = null;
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
    _wantsFrame = null;
  }

  @override
  Widget buildPreview(BuildContext context) =>
      const SizedBox(key: ValueKey('fake-camera-preview'));

  /// Frame della fotocamera: convertito solo se il recognizer lo vuole.
  void frame() {
    if (_wantsFrame?.call() ?? false) _onFrame!(_image);
  }

  /// Frame non convertibile (formato non supportato).
  void badFrame() {
    if (_wantsFrame?.call() ?? false) _onFrameError!(UnsupportedError('x'));
  }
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

  /// Se impostato, ogni lettura aspetta un proprio completer (aggiunto
  /// qui), così le letture finiscono nell'ordine scelto dal test.
  List<Completer<void>>? perRead;

  /// Se impostato, sostituisce [script]: frame con posizioni per rotazione
  /// dei metadati (ML Kit legge solo con la rotazione giusta).
  OcrFrame Function(InputImageRotation rotation)? frames;
  final List<InputImageRotation> rotations = [];

  @override
  Future<OcrFrame> read(InputImage image) async {
    rotations.add(image.metadata!.rotation);
    final text = script[reads % script.length];
    reads++;
    if (gate != null) await gate!.future;
    final own = perRead;
    if (own != null) {
      final c = Completer<void>();
      own.add(c);
      await c.future;
    }
    if (fail) throw StateError('OCR');
    final f = frames;
    if (f != null) return f(image.metadata!.rotation);
    return OcrFrame.fromText(text);
  }

  /// Se impostato, [close] resta in sospeso (riconoscitore bloccato).
  Completer<void>? closeGate;

  @override
  Future<void> close() async {
    closed = true;
    if (closeGate != null) await closeGate!.future;
  }
}

/// Resolver che resta in sospeso finché il test non completa [gate].
class _GatedResolver extends CardResolver {
  _GatedResolver() : super(FakeCatalogRepository());

  final Completer<void> gate = Completer<void>();

  @override
  Future<RecognizedCard> resolve(
    OcrReading reading, {
    String? verifiedName,
  }) async {
    await gate.future;
    return super.resolve(reading, verifiedName: verifiedName);
  }
}

const _rhysticText = 'Rhystic Study 2U\nEnchantment\n025/271 R\nWOT • EN';

/// Una carta con posizioni, in alto a sinistra del frame.
OcrFrame grid1(List<PrintedLine> card) =>
    scene([PlacedCard(card, origin: const OcrPoint(60, 120), pxPerMm: 8)]);

int processedFramesOf(MlKitCardRecognizer r) => r.processedFrames;

/// Conta le richieste al catalogo: [remote] sono quelle che nel catalogo
/// vero possono arrivare a Scryfall (per nome fuzzy, stampe, set+numero),
/// [localChecks] le verifiche sull'indice locale dei nomi.
class _LookupCountingCatalog extends FakeCatalogRepository {
  /// Ricerche per nome (`suggestNames`, la fuzzy remota se non c'è niente
  /// in locale), senza quella di `warmUp`.
  final List<String> queries = [];
  final List<String> remote = [];
  final List<String> localChecks = [];

  @override
  Future<List<String>> suggestNames(String query, {int limit = 10}) {
    if (query != 'a') {
      queries.add(query);
      remote.add('suggestNames($query)');
    }
    return super.suggestNames(query, limit: limit);
  }

  @override
  Future<String?> localCardName(String title) {
    localChecks.add(title);
    return super.localCardName(title);
  }

  @override
  Future<CardPrint?> printBySetAndNumber(
    String setCode,
    String collectorNumber, {
    CardLanguage? language,
  }) {
    remote.add('set($setCode $collectorNumber ${language?.code})');
    return super.printBySetAndNumber(
      setCode,
      collectorNumber,
      language: language,
    );
  }

  @override
  Future<List<CardPrint>> printsOfName(String name, {CardLanguage? language}) {
    remote.add('prints($name)');
    return super.printsOfName(name, language: language);
  }

  @override
  Future<CardPrint?> bestPrintForName(String name, {CardLanguage? language}) {
    remote.add('best($name)');
    return super.bestPrintForName(name, language: language);
  }
}

class _CountingCatalog extends FakeCatalogRepository {
  int lookups = 0;

  @override
  Future<CardPrint?> printBySetAndNumber(
    String setCode,
    String collectorNumber, {
    CardLanguage? language,
  }) {
    lookups++;
    return super.printBySetAndNumber(
      setCode,
      collectorNumber,
      language: language,
    );
  }
}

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
      minFrameInterval: const Duration(milliseconds: 300),
      timingLogs: false,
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
        timingLogs: false,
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
      // Tolta e rimessa: è una seconda copia (assente per qualche frame
      // nella sua rotazione; i frame di prova di altre rotazioni non
      // contano).
      reader.script
        ..clear()
        ..add('');
      await frames(5);
      reader.script
        ..clear()
        ..add(_rhysticText);
      await frames(3);
      await pumpEventQueue();
      expect(emitted, hasLength(2));
    },
  );

  group('più carte', () {
    OcrFrame grid(List<List<PrintedLine>> cards) => scene([
      for (final (i, c) in cards.indexed)
        PlacedCard(
          c,
          origin: OcrPoint(30 + (i % 2) * 65 * 6.0, 200 + (i ~/ 2) * 90 * 6.0),
          pxPerMm: 6,
        ),
    ]);

    test('tre carte nello stesso frame → tre carte, una volta sola', () async {
      final three = grid([rhysticCard(), titheCard(), beastCard()]);
      reader.frames = (_) => three;
      await recognizer.start();
      await frames(2);
      await pumpEventQueue();
      expect(emitted.map((c) => c.best), [
        DemoData.rhysticStudy,
        DemoData.smotheringTithe,
        DemoData.beastWithin,
      ]);
      await frames(10);
      expect(emitted, hasLength(3));
    });

    test('carte che entrano una dopo l\'altra e una che esce', () async {
      reader.frames = (_) => grid([rhysticCard()]);
      await recognizer.start();
      await frames(2);
      reader.frames = (_) => grid([rhysticCard(), titheCard()]);
      await frames(3);
      await pumpEventQueue();
      expect(emitted.map((c) => c.best), [
        DemoData.rhysticStudy,
        DemoData.smotheringTithe,
      ]);
      // Rhystic esce (resta Tithe in seconda posizione), poi rientra.
      final titheOnly = scene([
        PlacedCard(titheCard(), origin: const OcrPoint(420, 200), pxPerMm: 6),
      ]);
      reader.frames = (_) => titheOnly;
      await frames(6);
      expect(emitted, hasLength(2));
      reader.frames = (_) => grid([rhysticCard(), titheCard()]);
      await frames(3);
      await pumpEventQueue();
      expect(emitted.map((c) => c.best?.oracleName), [
        'Rhystic Study',
        'Smothering Tithe',
        'Rhystic Study',
      ]);
    });

    test('due copie della stessa carta inquadrate insieme', () async {
      reader.frames = (_) => grid([rhysticCard(), rhysticCard()]);
      await recognizer.start();
      await frames(2);
      await pumpEventQueue();
      expect(emitted.map((c) => c.best), [
        DemoData.rhysticStudy,
        DemoData.rhysticStudy,
      ]);
      await frames(6);
      expect(emitted, hasLength(2));
    });
  });

  test('OCR della sessione precedente che finisce dopo il riavvio: '
      'sempre un solo OCR in corso', () async {
    reader.perRead = [];
    await recognizer.start();
    await frames(1);
    expect(reader.reads, 1);
    await recognizer.stop();
    await recognizer.start();
    await frames(1);
    expect(reader.reads, 2);
    // Finisce l'OCR vecchio mentre quello nuovo è in corso.
    reader.perRead![0].complete();
    await pumpEventQueue();
    await frames(1);
    expect(reader.reads, 2, reason: 'due OCR insieme');
    reader.perRead![1].complete();
    await pumpEventQueue();
    await frames(1);
    expect(reader.reads, 3);
    for (final c in reader.perRead!) {
      if (!c.isCompleted) c.complete();
    }
    reader.perRead = null;
  });

  group('orientamento', () {
    test(
      'carta dritta: nessuna rotazione di prova finché non è accettata',
      () async {
        // Come ML Kit: la carta dritta si legge solo con la rotazione giusta.
        reader.frames = (rotation) =>
            rotation == InputImageRotation.rotation90deg
            ? grid1(rhysticCard())
            : OcrFrame.empty;
        await recognizer.start();
        await frames(2);
        await pumpEventQueue();
        expect(emitted, hasLength(1));
        expect(
          reader.rotations,
          everyElement(InputImageRotation.rotation90deg),
        );
        // Poi, con tutto accettato, una prova ogni 4 frame (carte orientate
        // diversamente sul tavolo); la carta resta bloccata.
        await frames(8);
        final tried = reader.rotations.where(
          (r) => r != InputImageRotation.rotation90deg,
        );
        expect(tried.length, inInclusiveRange(1, 3));
        expect(emitted, hasLength(1));
      },
    );

    test('carta capovolta: trovata riprovando con +180° nei frame '
        'successivi, un OCR per frame', () async {
      // ML Kit legge la carta solo con la rotazione giusta (90 + 180).
      reader.frames = (rotation) =>
          rotation == InputImageRotation.rotation270deg
          ? grid1(rhysticCard())
          : OcrFrame.empty;
      await recognizer.start();
      await frames(12);
      await pumpEventQueue();
      expect(emitted.single.best, DemoData.rhysticStudy);
      expect(reader.reads, processedFramesOf(recognizer));
      expect(
        reader.rotations.toSet(),
        containsAll([
          InputImageRotation.rotation90deg,
          InputImageRotation.rotation180deg,
          InputImageRotation.rotation270deg,
        ]),
      );
      // Trovata la rotazione giusta, si resta lì.
      final before = reader.rotations.length;
      await frames(3);
      expect(
        reader.rotations.sublist(before),
        everyElement(InputImageRotation.rotation270deg),
      );
    });
  });

  group('velocità', () {
    test('senza intervallo minimo: il frame dopo parte appena finisce '
        'l\'OCR', () async {
      final r = MlKitCardRecognizer(
        catalog: FakeCatalogRepository(),
        frameSource: source,
        textReader: reader,
        timingLogs: false,
        clock: () => now,
      );
      addTearDown(r.dispose);
      reader.gate = Completer<void>();
      await r.start();
      source
        ..frame()
        ..frame()
        ..frame();
      expect(reader.reads, 1);
      expect(r.droppedFrames, 2);
      reader.gate!.complete();
      reader.gate = null;
      await pumpEventQueue();
      source.frame();
      await pumpEventQueue();
      expect(reader.reads, 2);
    });

    test('i frame scartati non vengono convertiti', () async {
      reader.gate = Completer<void>();
      await recognizer.start();
      await frames(1);
      // Durante l'OCR: badFrame non arriva a onFrameError (scartato prima).
      for (var i = 0; i < 10; i++) {
        source.badFrame();
      }
      expect(recognizer.health, RecognizerHealth.ok);
      reader.gate!.complete();
      reader.gate = null;
    });

    test('testo attorno diverso a ogni frame: nessuna ricerca per nome '
        'anticipata', () async {
      final catalog = _LookupCountingCatalog();
      final noisy = _ScriptedReader([
        'Booster Night Alpha',
        'Tavolo Verde Grande',
        'Mazzo Blu Rosso',
        'Torneo Del Sabato',
        'Scatola Nera Lucida',
        'Bustine Gioco Carte',
      ]);
      final r = MlKitCardRecognizer(
        catalog: catalog,
        frameSource: source,
        textReader: noisy,
        timingLogs: false,
        clock: () => now,
      );
      addTearDown(r.dispose);
      await r.start();
      await frames(6);
      await pumpEventQueue();
      expect(noisy.reads, 6);
      expect(catalog.queries, isEmpty);
    });

    test('titolo senza riga collezionista: verificato sull\'indice locale, '
        'nessuna ricerca per nome', () async {
      final catalog = _LookupCountingCatalog();
      final titleOnly = _ScriptedReader(['Rhystic Study\nEnchantment']);
      final r = MlKitCardRecognizer(
        catalog: catalog,
        frameSource: source,
        textReader: titleOnly,
        timingLogs: false,
        clock: () => now,
      );
      addTearDown(r.dispose);
      final got = <RecognizedCard>[];
      final s = r.recognitions.listen(got.add);
      addTearDown(s.cancel);
      await r.start();
      await frames(1);
      await pumpEventQueue();
      expect(catalog.localChecks, ['Rhystic Study']);
      expect(catalog.remote, isEmpty);
      await frames(3);
      await pumpEventQueue();
      expect(got.single.best, DemoData.rhysticStudy);
      expect(catalog.queries, isEmpty);
      expect(catalog.remote, everyElement(startsWith('prints(Rhystic Study')));
      expect(catalog.localChecks, ['Rhystic Study']);
    });

    test('la stampa viene cercata già dalla prima lettura', () async {
      final catalog = _CountingCatalog();
      final r = MlKitCardRecognizer(
        catalog: catalog,
        frameSource: source,
        textReader: reader,
        timingLogs: false,
        clock: () => now,
      );
      addTearDown(r.dispose);
      await r.start();
      await frames(1);
      await pumpEventQueue();
      expect(catalog.lookups, greaterThan(0));
    });
  });

  group('solo carte vere', () {
    late _LookupCountingCatalog catalog;
    late MlKitCardRecognizer r;
    late List<RecognizedCard> got;

    /// [n] frame (uno ogni 400 ms) con [frame] letto in ogni rotazione.
    Future<void> run(
      OcrFrame frame, {
      int n = 8,
      _LookupCountingCatalog? using,
    }) async {
      catalog = using ?? _LookupCountingCatalog();
      reader.frames = (_) => frame;
      r = MlKitCardRecognizer(
        catalog: catalog,
        frameSource: source,
        textReader: reader,
        stabilizer: ScanStabilizer(cooldown: Duration.zero),
        timingLogs: false,
        clock: () => now,
      );
      got = [];
      final s = r.recognitions.listen(got.add);
      addTearDown(s.cancel);
      addTearDown(r.dispose);
      await r.start();
      await frames(n);
      await pumpEventQueue();
    }

    for (final MapEntry(key: name, value: frame) in nonCardScenes().entries) {
      test('$name: nessuna ricerca nel catalogo, nessun evento', () async {
        await run(frame);
        expect(reader.reads, greaterThanOrEqualTo(8));
        expect(got, isEmpty);
        expect(catalog.remote, isEmpty);
        expect(catalog.queries, isEmpty);
      });
    }

    test('scatola di cereali: il marchio senza riga del tipo non si '
        'controlla nemmeno sull\'indice locale', () async {
      await run(cerealBox());
      expect(catalog.localChecks, isEmpty);
      expect(got, isEmpty);
      expect(catalog.remote, isEmpty);
    });

    test('titolo sconosciuto con la forma giusta: un controllo locale ogni '
        '2 s al massimo', () async {
      await run(grid1(m15Card(title: 'Quixotic Wanderer')));
      expect(catalog.localChecks.toSet(), {'Quixotic Wanderer'});
      // 8 frame = 3,2 s.
      expect(catalog.localChecks.length, lessThanOrEqualTo(2));
      expect(got, isEmpty);
      expect(catalog.remote, isEmpty);
    });

    test('rivista con il nome esatto di una carta (nell\'indice) e una foto '
        'sotto: nessun controllo, nessun evento', () async {
      await run(magazinePage());
      expect(catalog.localChecks, isEmpty);
      expect(got, isEmpty);
    });

    test('carta giapponese: set + numero con la lingua letta, nessuna '
        'ricerca per nome', () async {
      await run(japaneseCard());
      expect(got.single.best, DemoData.rhysticStudy);
      expect(got.single.reading.language, CardLanguage.ja);
      expect(catalog.queries, isEmpty);
      expect(catalog.localChecks, isEmpty);
      expect(catalog.remote, contains('set(wot 25 ja)'));
    });

    test('carta con il solo titolo leggibile: riconosciuta con l\'indice '
        'locale, senza ricerche fuzzy', () async {
      await run(grid1(m15Card(title: 'Rhystic Study')));
      expect(got.single.best, DemoData.rhysticStudy);
      expect(catalog.queries, isEmpty);
      expect(catalog.localChecks.toSet(), {'Rhystic Study'});
      expect(catalog.remote, everyElement(startsWith('prints(Rhystic Study')));
    });

    test('titolo verificato in locale ma nessuna stampa (catalogo '
        'offline): nessun evento, nessuna ricerca fuzzy', () async {
      await run(
        grid1(m15Card(title: 'Rhystic Study')),
        using: _NoPrintsCatalog(),
      );
      expect(catalog.localChecks, contains('Rhystic Study'));
      expect(got, isEmpty);
      expect(catalog.queries, isEmpty);
      expect(catalog.remote, everyElement(startsWith('prints(Rhystic Study')));
    });

    test('titolo con la forma giusta ma sconosciuto all\'indice locale: '
        'nessun "non riconosciuta"', () async {
      await run(grid1(m15Card(title: 'Quixotic Wanderer')));
      expect(got, isEmpty);
      expect(catalog.remote, isEmpty);
    });

    test('struttura della carta vista ma carta non trovata: "non '
        'riconosciuta"', () async {
      await run(
        grid1(
          m15Card(
            title: 'Quixotic Wanderer',
            type: 'Creature — Human Scout',
            numberLine: '025/271 R',
            setLine: 'XYZ • EN',
          ),
        ),
      );
      expect(got, hasLength(1));
      expect(got.single.best, isNull);
      expect(got.single.reading.title, 'Quixotic Wanderer');
    });

    test('più carte e testo attorno: solo le carte', () async {
      await run(
        scene(
          [
            PlacedCard(
              rhysticCard(),
              origin: const OcrPoint(60, 200),
              pxPerMm: 5,
            ),
            PlacedCard(
              titheCard(),
              origin: const OcrPoint(1000, 300),
              pxPerMm: 5,
              angle: 90,
            ),
            PlacedCard(
              beastCard(),
              origin: const OcrPoint(400, 1700),
              pxPerMm: 5,
              angle: 180,
            ),
          ],
          noise: [
            ...cerealBox().lines.map(
              (l) => noiseLine(l.text, l.left! + 1300, l.top! + 900, h: 40),
            ),
            noiseLine('Llanowar Elves', 40, 40, h: 30),
            noiseLine('€ 1,20', 40, 80, h: 30),
          ],
        ),
      );
      expect(got.map((c) => c.best?.oracleName).toSet(), {
        'Rhystic Study',
        'Smothering Tithe',
        'Beast Within',
      });
      expect(got, hasLength(3));
      expect(catalog.queries, isEmpty);
    });
  });

  group('stato del riconoscimento', () {
    late List<RecognizerHealth> changes;
    StreamSubscription<RecognizerHealth>? hs;

    setUp(() {
      changes = [];
      hs = recognizer.healthChanges.listen(changes.add);
    });
    tearDown(() => hs?.cancel());

    test('errori OCR ripetuti → avviso; poi si riprende da solo', () async {
      reader.fail = true;
      await recognizer.start();
      await frames(4);
      expect(recognizer.health, RecognizerHealth.ok);
      await frames(1);
      expect(recognizer.health, RecognizerHealth.textRecognitionFailing);
      reader.fail = false;
      await frames(1);
      expect(recognizer.health, RecognizerHealth.ok);
      expect(changes, [
        RecognizerHealth.textRecognitionFailing,
        RecognizerHealth.ok,
      ]);
    });

    test('errori isolati: nessun avviso', () async {
      await recognizer.start();
      for (var i = 0; i < 20; i++) {
        reader.fail = i.isEven;
        await frames(1);
      }
      expect(changes, isEmpty);
    });

    test('pochi errori ma nessuna lettura per secondi → avviso', () async {
      reader.fail = true;
      await recognizer.start();
      await frames(2, step: const Duration(seconds: 2));
      expect(recognizer.health, RecognizerHealth.textRecognitionFailing);
    });

    test('frame non convertibili → avviso di formato', () async {
      await recognizer.start();
      for (var i = 0; i < 5; i++) {
        now = now.add(const Duration(milliseconds: 400));
        source.badFrame();
      }
      expect(recognizer.health, RecognizerHealth.unsupportedFrames);
      await frames(1);
      expect(recognizer.health, RecognizerHealth.ok);
    });

    test('nessun frame dalla fotocamera → avviso; sparisce col primo '
        'frame', () async {
      await recognizer.start();
      now = now.add(const Duration(seconds: 2));
      recognizer.checkHealth();
      expect(recognizer.health, RecognizerHealth.ok);
      now = now.add(const Duration(seconds: 2));
      recognizer.checkHealth();
      expect(recognizer.health, RecognizerHealth.noFrames);
      await frames(1);
      expect(recognizer.health, RecognizerHealth.ok);
    });

    test('stop riporta ok', () async {
      reader.fail = true;
      await recognizer.start();
      await frames(5);
      expect(recognizer.health.isOk, isFalse);
      await recognizer.stop();
      expect(recognizer.health, RecognizerHealth.ok);
    });

    test('OCR bloccato (nessuna risposta) → avviso; Riprova ricrea il '
        'riconoscitore e riparte', () async {
      final created = <_ScriptedReader>[];
      final r = MlKitCardRecognizer(
        catalog: FakeCatalogRepository(),
        frameSource: source,
        textReaderFactory: () {
          final rd = _ScriptedReader([_rhysticText]);
          // Il primo non risponde mai, nemmeno alla chiusura.
          if (created.isEmpty) {
            rd
              ..gate = Completer<void>()
              ..closeGate = Completer<void>();
          }
          created.add(rd);
          return rd;
        },
        minFrameInterval: const Duration(milliseconds: 300),
        timingLogs: false,
        clock: () => now,
      );
      addTearDown(r.dispose);
      final got = <RecognizedCard>[];
      final s = r.recognitions.listen(got.add);
      addTearDown(s.cancel);
      await r.start();
      await frames(10);
      expect(created.single.reads, 1);
      expect(r.health, RecognizerHealth.ok);
      await frames(10);
      r.checkHealth();
      expect(r.health, RecognizerHealth.textRecognitionFailing);
      await r.stop();
      await r.start();
      expect(created.first.closed, isTrue);
      await frames(2);
      await pumpEventQueue();
      expect(created, hasLength(2));
      expect(r.health, RecognizerHealth.ok);
      expect(got, hasLength(1));
    });

    test(
      'Riprova (stop + start) dopo errori OCR: riconoscitore nuovo',
      () async {
        final created = <_ScriptedReader>[];
        final r = MlKitCardRecognizer(
          catalog: FakeCatalogRepository(),
          frameSource: source,
          textReaderFactory: () {
            final rd = _ScriptedReader([_rhysticText])..fail = created.isEmpty;
            created.add(rd);
            return rd;
          },
          minFrameInterval: const Duration(milliseconds: 300),
          timingLogs: false,
          clock: () => now,
        );
        addTearDown(r.dispose);
        final got = <RecognizedCard>[];
        final s = r.recognitions.listen(got.add);
        addTearDown(s.cancel);
        await r.start();
        await frames(5);
        expect(r.health, RecognizerHealth.textRecognitionFailing);
        await r.stop();
        await r.start();
        expect(created.first.closed, isTrue);
        await frames(2);
        await pumpEventQueue();
        expect(created, hasLength(2));
        expect(r.health, RecognizerHealth.ok);
        expect(got, hasLength(1));
      },
    );
  });
}

/// Nessuna stampa per nome (catalogo offline): l'indice locale dei nomi
/// risponde lo stesso.
class _NoPrintsCatalog extends _LookupCountingCatalog {
  @override
  Future<List<CardPrint>> printsOfName(
    String name, {
    CardLanguage? language,
  }) async {
    remote.add('prints($name)');
    return const [];
  }
}
