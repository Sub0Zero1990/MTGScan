// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recognition.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OcrReading _$OcrReadingFromJson(Map<String, dynamic> json) => _OcrReading(
  title: json['title'] as String?,
  setCode: json['setCode'] as String?,
  collectorNumber: json['collectorNumber'] as String?,
  language: $enumDecodeNullable(_$CardLanguageEnumMap, json['language']),
  foilHint: json['foilHint'] as bool? ?? false,
  rawText: json['rawText'] as String? ?? '',
);

Map<String, dynamic> _$OcrReadingToJson(_OcrReading instance) =>
    <String, dynamic>{
      'title': instance.title,
      'setCode': instance.setCode,
      'collectorNumber': instance.collectorNumber,
      'language': _$CardLanguageEnumMap[instance.language],
      'foilHint': instance.foilHint,
      'rawText': instance.rawText,
    };

const _$CardLanguageEnumMap = {
  CardLanguage.en: 'en',
  CardLanguage.it: 'it',
  CardLanguage.fr: 'fr',
  CardLanguage.de: 'de',
  CardLanguage.es: 'es',
  CardLanguage.pt: 'pt',
  CardLanguage.ja: 'ja',
  CardLanguage.ko: 'ko',
  CardLanguage.ru: 'ru',
  CardLanguage.zhs: 'zhs',
  CardLanguage.zht: 'zht',
};

_RecognizedCard _$RecognizedCardFromJson(Map<String, dynamic> json) =>
    _RecognizedCard(
      reading: OcrReading.fromJson(json['reading'] as Map<String, dynamic>),
      best: json['best'] == null
          ? null
          : CardPrint.fromJson(json['best'] as Map<String, dynamic>),
      candidates:
          (json['candidates'] as List<dynamic>?)
              ?.map((e) => CardPrint.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <CardPrint>[],
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0,
      recognizedAt: DateTime.parse(json['recognizedAt'] as String),
    );

Map<String, dynamic> _$RecognizedCardToJson(_RecognizedCard instance) =>
    <String, dynamic>{
      'reading': instance.reading.toJson(),
      'best': instance.best?.toJson(),
      'candidates': instance.candidates.map((e) => e.toJson()).toList(),
      'confidence': instance.confidence,
      'recognizedAt': instance.recognizedAt.toIso8601String(),
    };
