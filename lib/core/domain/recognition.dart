import 'package:freezed_annotation/freezed_annotation.dart';

import 'card_print.dart';
import 'enums.dart';

part 'recognition.freezed.dart';
part 'recognition.g.dart';

/// Testo estratto dall'OCR di un frame (output di `OcrParser`, WP-B).
@freezed
abstract class OcrReading with _$OcrReading {
  const factory OcrReading({
    String? title,
    String? setCode,
    String? collectorNumber,
    CardLanguage? language,
    @Default(false) bool foilHint,
    @Default('') String rawText,
  }) = _OcrReading;

  factory OcrReading.fromJson(Map<String, dynamic> json) =>
      _$OcrReadingFromJson(json);
}

/// Carta riconosciuta e stabilizzata, pronta per la UI dello scanner.
@freezed
abstract class RecognizedCard with _$RecognizedCard {
  const factory RecognizedCard({
    required OcrReading reading,

    /// Stampa migliore (prima candidata), `null` se non risolta.
    CardPrint? best,

    /// Stampe candidate (chip "WOT · 25", "J22 · 82"…).
    @Default(<CardPrint>[]) List<CardPrint> candidates,

    /// 0..1
    @Default(0) double confidence,
    required DateTime recognizedAt,
  }) = _RecognizedCard;

  factory RecognizedCard.fromJson(Map<String, dynamic> json) =>
      _$RecognizedCardFromJson(json);
}

/// Stato del riconoscimento del testo di un `CardRecognizer` avviato.
///
/// Gli errori isolati (un frame illeggibile) non cambiano lo stato: solo
/// quelli persistenti, che lo scanner mostra come avviso ("Riconoscimento
/// del testo non disponibile" + Riprova).
enum RecognizerHealth {
  /// Tutto a posto (o recognizer fermo).
  ok,

  /// L'OCR fallisce su tutti i frame da un po'.
  textRecognitionFailing,

  /// I frame della fotocamera non si possono convertire per l'OCR
  /// (formato non supportato).
  unsupportedFrames,

  /// La fotocamera non invia frame.
  noFrames;

  bool get isOk => this == ok;
}
