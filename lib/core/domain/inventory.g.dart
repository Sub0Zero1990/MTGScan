// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StorageLocation _$StorageLocationFromJson(Map<String, dynamic> json) =>
    _StorageLocation(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      kind:
          $enumDecodeNullable(_$StorageLocationKindEnumMap, json['kind']) ??
          StorageLocationKind.binder,
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$StorageLocationToJson(_StorageLocation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'kind': _$StorageLocationKindEnumMap[instance.kind]!,
      'sortOrder': instance.sortOrder,
    };

const _$StorageLocationKindEnumMap = {
  StorageLocationKind.binder: 'binder',
  StorageLocationKind.box: 'box',
  StorageLocationKind.deck: 'deck',
  StorageLocationKind.other: 'other',
};

_InventoryItem _$InventoryItemFromJson(Map<String, dynamic> json) =>
    _InventoryItem(
      id: (json['id'] as num).toInt(),
      cardPrint: CardPrint.fromJson(json['cardPrint'] as Map<String, dynamic>),
      language: $enumDecode(_$CardLanguageEnumMap, json['language']),
      foil: json['foil'] as bool? ?? false,
      condition:
          $enumDecodeNullable(_$ConditionEnumMap, json['condition']) ??
          Condition.nearMint,
      location: json['location'] == null
          ? null
          : StorageLocation.fromJson(json['location'] as Map<String, dynamic>),
      page: (json['page'] as num?)?.toInt(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      status: $enumDecode(_$ItemStatusEnumMap, json['status']),
      askingPrice: json['askingPrice'] == null
          ? null
          : Money.fromJson((json['askingPrice'] as num).toInt()),
      sellOn:
          (json['sellOn'] as List<dynamic>?)
              ?.map((e) => $enumDecode(_$MarketplaceEnumMap, e))
              .toSet() ??
          kDefaultSellOn,
      deckId: (json['deckId'] as num?)?.toInt(),
      notes: json['notes'] as String?,
      addedAt: DateTime.parse(json['addedAt'] as String),
    );

Map<String, dynamic> _$InventoryItemToJson(_InventoryItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'cardPrint': instance.cardPrint.toJson(),
      'language': _$CardLanguageEnumMap[instance.language]!,
      'foil': instance.foil,
      'condition': _$ConditionEnumMap[instance.condition]!,
      'location': instance.location?.toJson(),
      'page': instance.page,
      'quantity': instance.quantity,
      'status': _$ItemStatusEnumMap[instance.status]!,
      'askingPrice': instance.askingPrice?.toJson(),
      'sellOn': instance.sellOn.map((e) => _$MarketplaceEnumMap[e]!).toList(),
      'deckId': instance.deckId,
      'notes': instance.notes,
      'addedAt': instance.addedAt.toIso8601String(),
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

const _$ConditionEnumMap = {
  Condition.mint: 'MT',
  Condition.nearMint: 'NM',
  Condition.excellent: 'EX',
  Condition.good: 'GD',
  Condition.lightPlayed: 'LP',
  Condition.played: 'PL',
  Condition.poor: 'PO',
};

const _$ItemStatusEnumMap = {
  ItemStatus.toSell: 'toSell',
  ItemStatus.toKeep: 'toKeep',
  ItemStatus.inDeck: 'inDeck',
  ItemStatus.pendingConfirm: 'pendingConfirm',
  ItemStatus.bulk: 'bulk',
  ItemStatus.sold: 'sold',
};

const _$MarketplaceEnumMap = {
  Marketplace.cardtrader: 'cardtrader',
  Marketplace.cardmarket: 'cardmarket',
};

_InventoryItemDraft _$InventoryItemDraftFromJson(Map<String, dynamic> json) =>
    _InventoryItemDraft(
      cardPrint: CardPrint.fromJson(json['cardPrint'] as Map<String, dynamic>),
      language: $enumDecode(_$CardLanguageEnumMap, json['language']),
      foil: json['foil'] as bool? ?? false,
      condition:
          $enumDecodeNullable(_$ConditionEnumMap, json['condition']) ??
          Condition.nearMint,
      locationId: (json['locationId'] as num?)?.toInt(),
      page: (json['page'] as num?)?.toInt(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      status: $enumDecode(_$ItemStatusEnumMap, json['status']),
      askingPrice: json['askingPrice'] == null
          ? null
          : Money.fromJson((json['askingPrice'] as num).toInt()),
      sellOn:
          (json['sellOn'] as List<dynamic>?)
              ?.map((e) => $enumDecode(_$MarketplaceEnumMap, e))
              .toSet() ??
          kDefaultSellOn,
      deckId: (json['deckId'] as num?)?.toInt(),
      notes: json['notes'] as String?,
      addedAt: json['addedAt'] == null
          ? null
          : DateTime.parse(json['addedAt'] as String),
    );

Map<String, dynamic> _$InventoryItemDraftToJson(_InventoryItemDraft instance) =>
    <String, dynamic>{
      'cardPrint': instance.cardPrint.toJson(),
      'language': _$CardLanguageEnumMap[instance.language]!,
      'foil': instance.foil,
      'condition': _$ConditionEnumMap[instance.condition]!,
      'locationId': instance.locationId,
      'page': instance.page,
      'quantity': instance.quantity,
      'status': _$ItemStatusEnumMap[instance.status]!,
      'askingPrice': instance.askingPrice?.toJson(),
      'sellOn': instance.sellOn.map((e) => _$MarketplaceEnumMap[e]!).toList(),
      'deckId': instance.deckId,
      'notes': instance.notes,
      'addedAt': instance.addedAt?.toIso8601String(),
    };
