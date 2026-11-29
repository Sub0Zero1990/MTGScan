import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/scanner/application/orientation_scheduler.dart';
import 'package:mtg_scanner/features/scanner/application/recognizer_health.dart';
import 'package:mtg_scanner/features/scanner/data/input_image_converter.dart';

void main() {
  group('OrientationScheduler', () {
    test('senza carte: dritta un frame sì e uno no, poi le altre', () {
      final s = OrientationScheduler();
      final seq = [for (var i = 0; i < 6; i++) s.next()];
      expect(seq, [0, 90, 0, 270, 0, 180]);
    });

    test('una rotazione che trova carte resta in uso', () {
      final s = OrientationScheduler();
      s
        ..next()
        ..report(0, found: false);
      expect(s.next(), 90);
      s.report(90, found: true);
      for (var i = 0; i < 5; i++) {
        final o = s.next();
        expect(o, 90);
        s.report(o, found: true);
      }
    });

    test('dimentica una rotazione che non trova più niente', () {
      final s = OrientationScheduler(memory: 2);
      s
        ..next()
        ..report(0, found: true);
      s
        ..next()
        ..report(0, found: false);
      s
        ..next()
        ..report(0, found: false);
      final seq = [for (var i = 0; i < 4; i++) s.next()];
      expect(seq.toSet(), containsAll([0, 90]));
    });

    test('con tutto accettato prova ogni tanto le altre rotazioni', () {
      final s = OrientationScheduler(probeEvery: 4);
      final seq = <int>[];
      for (var i = 0; i < 8; i++) {
        final o = s.next(settled: true);
        seq.add(o);
        s.report(o, found: o == 0);
      }
      expect(seq.where((o) => o != 0), hasLength(2));
      // In attesa di accettazioni: nessuna prova.
      final busy = <int>[];
      for (var i = 0; i < 8; i++) {
        final o = s.next();
        busy.add(o);
        s.report(o, found: o == 0);
      }
      expect(busy, everyElement(0));
    });

    test('qualcosa sempre in attesa (testo attorno letto a tratti): dopo un '
        'po\' prova lo stesso le altre rotazioni', () {
      final s = OrientationScheduler(probeEvery: 4, stuckAfter: 12);
      final seq = <int>[];
      for (var i = 0; i < 40; i++) {
        final o = s.next();
        seq.add(o);
        s.report(o, found: o == 0);
      }
      // I primi frame in attesa senza prove (una carta che sta per essere
      // accettata non rallenta), poi una prova ogni 4.
      expect(seq.take(12), everyElement(0));
      expect(seq.where((o) => o != 0).toSet(), {90, 270, 180});
    });
  });

  group('RecognizerHealthMonitor', () {
    final t0 = DateTime(2026, 11, 29, 10);
    Duration ms(int v) => Duration(milliseconds: v);

    test('OCR che non risponde per 6 s → textRecognitionFailing', () {
      final m = RecognizerHealthMonitor()..start(t0);
      m
        ..frameArrived(t0.add(ms(100)))
        ..ocrStarted(t0.add(ms(100)));
      // OCR lento ma non bloccato: nessun avviso.
      for (var i = 1; i <= 5; i++) {
        m.frameArrived(t0.add(Duration(seconds: i)));
        expect(m.health, RecognizerHealth.ok);
      }
      m.frameArrived(t0.add(ms(6200)));
      expect(m.health, RecognizerHealth.textRecognitionFailing);
      // Finalmente risponde: si riprende.
      m.ocrSucceeded(t0.add(ms(6300)));
      expect(m.health, RecognizerHealth.ok);
    });

    test('stream lento ad avviarsi: i 3 s contano dal suo avvio', () {
      final m = RecognizerHealthMonitor()..start(t0);
      m.streamStarted(t0.add(ms(2500)));
      expect(m.check(t0.add(ms(4000))), isFalse);
      expect(m.health, RecognizerHealth.ok);
      expect(m.check(t0.add(ms(5500))), isTrue);
      expect(m.health, RecognizerHealth.noFrames);
      // Con un frame già arrivato durante l'avvio non cambia niente.
      final m2 = RecognizerHealthMonitor()..start(t0);
      m2
        ..frameArrived(t0.add(ms(100)))
        ..streamStarted(t0.add(ms(2500)));
      expect(m2.check(t0.add(ms(3200))), isTrue);
      expect(m2.health, RecognizerHealth.noFrames);
    });

    test('nessun frame per 3 s → noFrames, poi ok al primo frame', () {
      final m = RecognizerHealthMonitor()..start(t0);
      expect(m.check(t0.add(ms(2900))), isFalse);
      expect(m.check(t0.add(ms(3000))), isTrue);
      expect(m.health, RecognizerHealth.noFrames);
      expect(m.frameArrived(t0.add(ms(3100))), isTrue);
      expect(m.health, RecognizerHealth.ok);
    });

    test('5 errori OCR di fila → avviso; un successo lo toglie', () {
      final m = RecognizerHealthMonitor()..start(t0);
      for (var i = 1; i <= 4; i++) {
        m
          ..frameArrived(t0.add(ms(100 * i)))
          ..ocrFailed(t0.add(ms(100 * i)));
      }
      expect(m.health, RecognizerHealth.ok);
      m.ocrFailed(t0.add(ms(500)));
      expect(m.health, RecognizerHealth.textRecognitionFailing);
      m.ocrSucceeded(t0.add(ms(600)));
      expect(m.health, RecognizerHealth.ok);
    });

    test('formato non convertibile ha la precedenza sugli errori OCR', () {
      final m = RecognizerHealthMonitor()..start(t0);
      for (var i = 0; i < 5; i++) {
        m
          ..frameArrived(t0)
          ..conversionFailed(t0);
      }
      expect(m.health, RecognizerHealth.unsupportedFrames);
      m.conversionSucceeded(t0);
      expect(m.health, RecognizerHealth.ok);
    });

    test('fermo: sempre ok', () {
      final m = RecognizerHealthMonitor()..start(t0);
      m.check(t0.add(const Duration(seconds: 10)));
      expect(m.health, RecognizerHealth.noFrames);
      m.stop();
      expect(m.health, RecognizerHealth.ok);
      expect(m.check(t0.add(const Duration(seconds: 20))), isFalse);
    });
  });

  test('withExtraRotation: stessa memoria, rotazione aumentata', () {
    final bytes = Uint8List(6);
    final image = InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: const Size(2, 2),
        rotation: InputImageRotation.rotation90deg,
        format: InputImageFormat.nv21,
        bytesPerRow: 2,
      ),
    );
    expect(identical(withExtraRotation(image, 0), image), isTrue);
    final r = withExtraRotation(image, 180);
    expect(r.metadata!.rotation, InputImageRotation.rotation270deg);
    expect(identical(r.bytes, bytes), isTrue);
    expect(r.metadata!.size, const Size(2, 2));
    expect(r.metadata!.format, InputImageFormat.nv21);
    expect(
      withExtraRotation(image, 270).metadata!.rotation,
      InputImageRotation.rotation0deg,
    );
  });
}
