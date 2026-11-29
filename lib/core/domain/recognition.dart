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

    /// Stampe candidate (chip "WOT · 23", "J22 · 82"…).
    @Default(<CardPrint>[]) List<CardPrint> candidates,

    /// 0..1
    @Default(0) double confidence,
    required DateTime recognizedAt,
  }) = _RecognizedCard;

  factory RecognizedCard.fromJson(Map<String, dynamic> json) =>
      _$RecognizedCardFromJson(json);
}
