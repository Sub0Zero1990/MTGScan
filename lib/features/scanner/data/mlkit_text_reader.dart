import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../application/ocr_frame.dart';

/// Legge il testo di un frame (ML Kit Text Recognition v2, script latino).
abstract interface class OcrTextReader {
  Future<OcrFrame> read(InputImage image);

  Future<void> close();
}

/// Implementazione reale con `google_mlkit_text_recognition` (on-device,
/// modello latino incluso nell'app). **Da verificare sul dispositivo.**
class MlKitTextReader implements OcrTextReader {
  MlKitTextReader() : _recognizer = TextRecognizer();

  final TextRecognizer _recognizer;

  @override
  Future<OcrFrame> read(InputImage image) async =>
      ocrFrameFromRecognizedText(await _recognizer.processImage(image));

  @override
  Future<void> close() => _recognizer.close();
}

/// Righe di ML Kit → [OcrFrame]: rettangolo (per ordinarle dall'alto in
/// basso), angoli nel verso del testo e angolo di rotazione (per separare
/// più carte e leggerle in qualunque orientamento).
OcrFrame ocrFrameFromRecognizedText(RecognizedText text) => OcrFrame([
  for (final block in text.blocks)
    for (final line in block.lines) ocrLineFromTextLine(line),
]);

/// Una riga di ML Kit → [OcrLine].
OcrLine ocrLineFromTextLine(TextLine line) => OcrLine(
  line.text,
  top: line.boundingBox.top,
  left: line.boundingBox.left,
  height: line.boundingBox.height,
  width: line.boundingBox.width,
  corners: line.cornerPoints.length == 4
      ? [
          for (final p in line.cornerPoints)
            OcrPoint(p.x.toDouble(), p.y.toDouble()),
        ]
      : null,
  angle: line.angle,
);
