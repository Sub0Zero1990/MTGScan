// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AiModelInfo _$AiModelInfoFromJson(Map<String, dynamic> json) => _AiModelInfo(
  id: json['id'] as String,
  name: json['name'] as String,
  contextLength: (json['contextLength'] as num?)?.toInt(),
  recommended: json['recommended'] as bool? ?? false,
);

Map<String, dynamic> _$AiModelInfoToJson(_AiModelInfo instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'contextLength': instance.contextLength,
      'recommended': instance.recommended,
    };

_AiConnectionStatus _$AiConnectionStatusFromJson(Map<String, dynamic> json) =>
    _AiConnectionStatus(
      connected: json['connected'] as bool? ?? false,
      modelId: json['modelId'] as String?,
    );

Map<String, dynamic> _$AiConnectionStatusToJson(_AiConnectionStatus instance) =>
    <String, dynamic>{
      'connected': instance.connected,
      'modelId': instance.modelId,
    };

_DeckIdeaRequest _$DeckIdeaRequestFromJson(Map<String, dynamic> json) =>
    _DeckIdeaRequest(
      format:
          $enumDecodeNullable(_$DeckFormatEnumMap, json['format']) ??
          DeckFormat.commander,
      maxCostToComplete: json['maxCostToComplete'] == null
          ? null
          : Money.fromJson((json['maxCostToComplete'] as num).toInt()),
      prompt: json['prompt'] as String?,
      count: (json['count'] as num?)?.toInt() ?? 3,
    );

Map<String, dynamic> _$DeckIdeaRequestToJson(_DeckIdeaRequest instance) =>
    <String, dynamic>{
      'format': _$DeckFormatEnumMap[instance.format]!,
      'maxCostToComplete': instance.maxCostToComplete?.toJson(),
      'prompt': instance.prompt,
      'count': instance.count,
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

_DeckIdea _$DeckIdeaFromJson(Map<String, dynamic> json) => _DeckIdea(
  id: json['id'] as String,
  title: json['title'] as String,
  commanderName: json['commanderName'] as String?,
  format:
      $enumDecodeNullable(_$DeckFormatEnumMap, json['format']) ??
      DeckFormat.commander,
  colors:
      (json['colors'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$MtgColorEnumMap, e))
          .toList() ??
      const <MtgColor>[],
  theme: json['theme'] as String,
  note: json['note'] as String?,
  cards:
      (json['cards'] as List<dynamic>?)
          ?.map((e) => DeckEntryDraft.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <DeckEntryDraft>[],
  completion: DeckCompletion.fromJson(
    json['completion'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$DeckIdeaToJson(_DeckIdea instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'commanderName': instance.commanderName,
  'format': _$DeckFormatEnumMap[instance.format]!,
  'colors': instance.colors.map((e) => _$MtgColorEnumMap[e]!).toList(),
  'theme': instance.theme,
  'note': instance.note,
  'cards': instance.cards.map((e) => e.toJson()).toList(),
  'completion': instance.completion.toJson(),
};

const _$MtgColorEnumMap = {
  MtgColor.white: 'W',
  MtgColor.blue: 'U',
  MtgColor.black: 'B',
  MtgColor.red: 'R',
  MtgColor.green: 'G',
};
