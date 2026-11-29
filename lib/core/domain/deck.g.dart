// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'deck.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Deck _$DeckFromJson(Map<String, dynamic> json) => _Deck(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  format:
      $enumDecodeNullable(_$DeckFormatEnumMap, json['format']) ??
      DeckFormat.commander,
  colors:
      (json['colors'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$MtgColorEnumMap, e))
          .toList() ??
      const <MtgColor>[],
  commanderNames:
      (json['commanderNames'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  source:
      $enumDecodeNullable(_$DeckSourceEnumMap, json['source']) ??
      DeckSource.manual,
  sourceUrl: json['sourceUrl'] as String?,
  bracket: (json['bracket'] as num?)?.toInt(),
  protectCards: json['protectCards'] as bool? ?? true,
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$DeckToJson(_Deck instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'format': _$DeckFormatEnumMap[instance.format]!,
  'colors': instance.colors.map((e) => _$MtgColorEnumMap[e]!).toList(),
  'commanderNames': instance.commanderNames,
  'source': _$DeckSourceEnumMap[instance.source]!,
  'sourceUrl': instance.sourceUrl,
  'bracket': instance.bracket,
  'protectCards': instance.protectCards,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
};

const _$DeckFormatEnumMap = {
  DeckFormat.commander: 'commander',
  DeckFormat.modern: 'modern',
  DeckFormat.standard: 'standard',
  DeckFormat.pioneer: 'pioneer',
  DeckFormat.legacy: 'legacy',
  DeckFormat.vintage: 'vintage',
  DeckFormat.pauper: 'pauper',
  DeckFormat.brawl: 'brawl',
  DeckFormat.other: 'other',
};

const _$MtgColorEnumMap = {
  MtgColor.white: 'W',
  MtgColor.blue: 'U',
  MtgColor.black: 'B',
  MtgColor.red: 'R',
  MtgColor.green: 'G',
};

const _$DeckSourceEnumMap = {
  DeckSource.manual: 'manual',
  DeckSource.text: 'text',
  DeckSource.moxfield: 'moxfield',
  DeckSource.ai: 'ai',
};

_DeckDraft _$DeckDraftFromJson(Map<String, dynamic> json) => _DeckDraft(
  name: json['name'] as String,
  format:
      $enumDecodeNullable(_$DeckFormatEnumMap, json['format']) ??
      DeckFormat.commander,
  colors:
      (json['colors'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$MtgColorEnumMap, e))
          .toList() ??
      const <MtgColor>[],
  commanderNames:
      (json['commanderNames'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  source:
      $enumDecodeNullable(_$DeckSourceEnumMap, json['source']) ??
      DeckSource.manual,
  sourceUrl: json['sourceUrl'] as String?,
  bracket: (json['bracket'] as num?)?.toInt(),
  protectCards: json['protectCards'] as bool? ?? true,
);

Map<String, dynamic> _$DeckDraftToJson(_DeckDraft instance) =>
    <String, dynamic>{
      'name': instance.name,
      'format': _$DeckFormatEnumMap[instance.format]!,
      'colors': instance.colors.map((e) => _$MtgColorEnumMap[e]!).toList(),
      'commanderNames': instance.commanderNames,
      'source': _$DeckSourceEnumMap[instance.source]!,
      'sourceUrl': instance.sourceUrl,
      'bracket': instance.bracket,
      'protectCards': instance.protectCards,
    };

_DeckEntry _$DeckEntryFromJson(Map<String, dynamic> json) => _DeckEntry(
  id: (json['id'] as num).toInt(),
  deckId: (json['deckId'] as num).toInt(),
  cardName: json['cardName'] as String,
  quantity: (json['quantity'] as num?)?.toInt() ?? 1,
  section:
      $enumDecodeNullable(_$DeckSectionEnumMap, json['section']) ??
      DeckSection.mainboard,
  scryfallId: json['scryfallId'] as String?,
  setCode: json['setCode'] as String?,
  collectorNumber: json['collectorNumber'] as String?,
  foil: json['foil'] as bool? ?? false,
);

Map<String, dynamic> _$DeckEntryToJson(_DeckEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'deckId': instance.deckId,
      'cardName': instance.cardName,
      'quantity': instance.quantity,
      'section': _$DeckSectionEnumMap[instance.section]!,
      'scryfallId': instance.scryfallId,
      'setCode': instance.setCode,
      'collectorNumber': instance.collectorNumber,
      'foil': instance.foil,
    };

const _$DeckSectionEnumMap = {
  DeckSection.commander: 'commander',
  DeckSection.mainboard: 'mainboard',
  DeckSection.sideboard: 'sideboard',
  DeckSection.maybeboard: 'maybeboard',
};

_DeckEntryDraft _$DeckEntryDraftFromJson(Map<String, dynamic> json) =>
    _DeckEntryDraft(
      cardName: json['cardName'] as String,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      section:
          $enumDecodeNullable(_$DeckSectionEnumMap, json['section']) ??
          DeckSection.mainboard,
      scryfallId: json['scryfallId'] as String?,
      setCode: json['setCode'] as String?,
      collectorNumber: json['collectorNumber'] as String?,
      foil: json['foil'] as bool? ?? false,
    );

Map<String, dynamic> _$DeckEntryDraftToJson(_DeckEntryDraft instance) =>
    <String, dynamic>{
      'cardName': instance.cardName,
      'quantity': instance.quantity,
      'section': _$DeckSectionEnumMap[instance.section]!,
      'scryfallId': instance.scryfallId,
      'setCode': instance.setCode,
      'collectorNumber': instance.collectorNumber,
      'foil': instance.foil,
    };

_MissingCard _$MissingCardFromJson(Map<String, dynamic> json) => _MissingCard(
  cardName: json['cardName'] as String,
  quantity: (json['quantity'] as num).toInt(),
  cardPrint: json['cardPrint'] == null
      ? null
      : CardPrint.fromJson(json['cardPrint'] as Map<String, dynamic>),
  unitPrice:
      (json['unitPrice'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(
          $enumDecode(_$MarketplaceEnumMap, k),
          Money.fromJson((e as num).toInt()),
        ),
      ) ??
      const <Marketplace, Money>{},
);

Map<String, dynamic> _$MissingCardToJson(_MissingCard instance) =>
    <String, dynamic>{
      'cardName': instance.cardName,
      'quantity': instance.quantity,
      'cardPrint': instance.cardPrint?.toJson(),
      'unitPrice': instance.unitPrice.map(
        (k, e) => MapEntry(_$MarketplaceEnumMap[k]!, e.toJson()),
      ),
    };

const _$MarketplaceEnumMap = {
  Marketplace.cardtrader: 'cardtrader',
  Marketplace.cardmarket: 'cardmarket',
};

_DeckCompletion _$DeckCompletionFromJson(Map<String, dynamic> json) =>
    _DeckCompletion(
      deckId: (json['deckId'] as num?)?.toInt(),
      requiredCount: (json['requiredCount'] as num).toInt(),
      ownedCount: (json['ownedCount'] as num).toInt(),
      missing:
          (json['missing'] as List<dynamic>?)
              ?.map((e) => MissingCard.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <MissingCard>[],
      costByMarketplace:
          (json['costByMarketplace'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(
              $enumDecode(_$MarketplaceEnumMap, k),
              Money.fromJson((e as num).toInt()),
            ),
          ) ??
          const <Marketplace, Money>{},
      ownedButListed: (json['ownedButListed'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$DeckCompletionToJson(_DeckCompletion instance) =>
    <String, dynamic>{
      'deckId': instance.deckId,
      'requiredCount': instance.requiredCount,
      'ownedCount': instance.ownedCount,
      'missing': instance.missing.map((e) => e.toJson()).toList(),
      'costByMarketplace': instance.costByMarketplace.map(
        (k, e) => MapEntry(_$MarketplaceEnumMap[k]!, e.toJson()),
      ),
      'ownedButListed': instance.ownedButListed,
    };

_DeckImportResult _$DeckImportResultFromJson(Map<String, dynamic> json) =>
    _DeckImportResult(
      name: json['name'] as String?,
      format: $enumDecodeNullable(_$DeckFormatEnumMap, json['format']),
      entries:
          (json['entries'] as List<dynamic>?)
              ?.map((e) => DeckEntryDraft.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <DeckEntryDraft>[],
      unparsedLines:
          (json['unparsedLines'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      source:
          $enumDecodeNullable(_$DeckSourceEnumMap, json['source']) ??
          DeckSource.text,
      sourceUrl: json['sourceUrl'] as String?,
    );

Map<String, dynamic> _$DeckImportResultToJson(_DeckImportResult instance) =>
    <String, dynamic>{
      'name': instance.name,
      'format': _$DeckFormatEnumMap[instance.format],
      'entries': instance.entries.map((e) => e.toJson()).toList(),
      'unparsedLines': instance.unparsedLines,
      'source': _$DeckSourceEnumMap[instance.source]!,
      'sourceUrl': instance.sourceUrl,
    };
