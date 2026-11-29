import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:mtg_scanner/features/scanner/application/ocr_frame.dart';
import 'package:mtg_scanner/features/scanner/data/mlkit_text_reader.dart';

void main() {
  TextLine line(String text, List<Point<int>> corners, {double? angle}) =>
      TextLine(
        text: text,
        elements: const [],
        boundingBox: const Rect.fromLTWH(100, 40, 20, 150),
        recognizedLanguages: const [],
        cornerPoints: corners,
        confidence: 0.9,
        angle: angle,
      );

  test('una riga di ML Kit conserva rettangolo, angoli e angolo', () {
    // Riga ruotata di 90°: il testo scende verso il basso.
    final l = ocrLineFromTextLine(
      line('Rhystic Study', const [
        Point(120, 40),
        Point(120, 190),
        Point(100, 190),
        Point(100, 40),
      ], angle: 90),
    );
    expect(l.text, 'Rhystic Study');
    expect(l.top, 40);
    expect(l.left, 100);
    expect(l.height, 150);
    expect(l.width, 20);
    expect(l.angle, 90);
    expect(l.corners, const [
      OcrPoint(120, 40),
      OcrPoint(120, 190),
      OcrPoint(100, 190),
      OcrPoint(100, 40),
    ]);
    expect(l.hasGeometry, isTrue);
  });

  test('senza angoli (iOS vecchi): solo il rettangolo', () {
    final l = ocrLineFromTextLine(line('Sol Ring', const []));
    expect(l.corners, isNull);
    expect(l.angle, isNull);
    expect(l.hasGeometry, isTrue);
  });

  test('blocchi e righe → OcrFrame', () {
    final text = RecognizedText(
      text: 'a\nb',
      blocks: [
        TextBlock(
          text: 'a\nb',
          lines: [line('a', const []), line('b', const [])],
          boundingBox: Rect.zero,
          recognizedLanguages: const [],
          cornerPoints: const [],
        ),
      ],
    );
    expect(ocrFrameFromRecognizedText(text).lines.map((l) => l.text), [
      'a',
      'b',
    ]);
  });
}
