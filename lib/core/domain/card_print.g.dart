// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'card_print.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CardPrint _$CardPrintFromJson(Map<String, dynamic> json) => _CardPrint(
  scryfallId: json['scryfallId'] as String,
  oracleId: json['oracleId'] as String?,
  oracleName: json['oracleName'] as String,
  printedName: json['printedName'] as String?,
  setCode: json['setCode'] as String,
  setName: json['setName'] as String,
  collectorNumber: json['collectorNumber'] as String,
  lang:
      $enumDecodeNullable(_$CardLanguageEnumMap, json['lang']) ??
      CardLanguage.en,
  rarity: $enumDecodeNullable(_$RarityEnumMap, json['rarity']) ?? Rarity.common,
  colors:
      (json['colors'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$MtgColorEnumMap, e))
          .toList() ??
      const <MtgColor>[],
  colorIdentity:
      (json['colorIdentity'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$MtgColorEnumMap, e))
          .toList() ??
      const <MtgColor>[],
  typeLine: json['typeLine'] as String?,
  manaCost: json['manaCost'] as String?,
  cmc: (json['cmc'] as num?)?.toDouble() ?? 0,
  cardmarketId: (json['cardmarketId'] as num?)?.toInt(),
  gameChanger: json['gameChanger'] as bool? ?? false,
  imageSmall: json['imageSmall'] as String?,
  imageNormal: json['imageNormal'] as String?,
  imageArtCrop: json['imageArtCrop'] as String?,
  priceEur: json['priceEur'] == null
      ? null
      : Money.fromJson((json['priceEur'] as num).toInt()),
  priceEurFoil: json['priceEurFoil'] == null
      ? null
      : Money.fromJson((json['priceEurFoil'] as num).toInt()),
  hasNonFoil: json['hasNonFoil'] as bool? ?? true,
  hasFoil: json['hasFoil'] as bool? ?? false,
  legalities:
      (json['legalities'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      const <String, String>{},
  releasedAt: json['releasedAt'] == null
      ? null
      : DateTime.parse(json['releasedAt'] as String),
);

Map<String, dynamic> _$CardPrintToJson(_CardPrint instance) =>
    <String, dynamic>{
      'scryfallId': instance.scryfallId,
      'oracleId': instance.oracleId,
      'oracleName': instance.oracleName,
      'printedName': instance.printedName,
      'setCode': instance.setCode,
      'setName': instance.setName,
      'collectorNumber': instance.collectorNumber,
      'lang': _$CardLanguageEnumMap[instance.lang]!,
      'rarity': _$RarityEnumMap[instance.rarity]!,
      'colors': instance.colors.map((e) => _$MtgColorEnumMap[e]!).toList(),
      'colorIdentity': instance.colorIdentity
          .map((e) => _$MtgColorEnumMap[e]!)
          .toList(),
      'typeLine': instance.typeLine,
      'manaCost': instance.manaCost,
      'cmc': instance.cmc,
      'cardmarketId': instance.cardmarketId,
      'gameChanger': instance.gameChanger,
      'imageSmall': instance.imageSmall,
      'imageNormal': instance.imageNormal,
      'imageArtCrop': instance.imageArtCrop,
      'priceEur': instance.priceEur?.toJson(),
      'priceEurFoil': instance.priceEurFoil?.toJson(),
      'hasNonFoil': instance.hasNonFoil,
      'hasFoil': instance.hasFoil,
      'legalities': instance.legalities,
      'releasedAt': instance.releasedAt?.toIso8601String(),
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

const _$RarityEnumMap = {
  Rarity.common: 'common',
  Rarity.uncommon: 'uncommon',
  Rarity.rare: 'rare',
  Rarity.mythic: 'mythic',
  Rarity.special: 'special',
  Rarity.bonus: 'bonus',
};

const _$MtgColorEnumMap = {
  MtgColor.white: 'W',
  MtgColor.blue: 'U',
  MtgColor.black: 'B',
  MtgColor.red: 'R',
  MtgColor.green: 'G',
};

_MtgSet _$MtgSetFromJson(Map<String, dynamic> json) => _MtgSet(
  code: json['code'] as String,
  name: json['name'] as String,
  releasedAt: json['releasedAt'] == null
      ? null
      : DateTime.parse(json['releasedAt'] as String),
  iconSvgUri: json['iconSvgUri'] as String?,
  cardCount: (json['cardCount'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$MtgSetToJson(_MtgSet instance) => <String, dynamic>{
  'code': instance.code,
  'name': instance.name,
  'releasedAt': instance.releasedAt?.toIso8601String(),
  'iconSvgUri': instance.iconSvgUri,
  'cardCount': instance.cardCount,
};
