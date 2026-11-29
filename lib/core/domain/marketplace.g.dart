// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'marketplace.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Listing _$ListingFromJson(Map<String, dynamic> json) => _Listing(
  id: (json['id'] as num).toInt(),
  inventoryItemId: (json['inventoryItemId'] as num).toInt(),
  marketplace: $enumDecode(_$MarketplaceEnumMap, json['marketplace']),
  price: Money.fromJson((json['price'] as num).toInt()),
  quantity: (json['quantity'] as num?)?.toInt() ?? 1,
  status:
      $enumDecodeNullable(_$ListingStatusEnumMap, json['status']) ??
      ListingStatus.draft,
  externalId: json['externalId'] as String?,
  errorMessage: json['errorMessage'] as String?,
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$ListingToJson(_Listing instance) => <String, dynamic>{
  'id': instance.id,
  'inventoryItemId': instance.inventoryItemId,
  'marketplace': _$MarketplaceEnumMap[instance.marketplace]!,
  'price': instance.price.toJson(),
  'quantity': instance.quantity,
  'status': _$ListingStatusEnumMap[instance.status]!,
  'externalId': instance.externalId,
  'errorMessage': instance.errorMessage,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
};

const _$MarketplaceEnumMap = {
  Marketplace.cardtrader: 'cardtrader',
  Marketplace.cardmarket: 'cardmarket',
};

const _$ListingStatusEnumMap = {
  ListingStatus.draft: 'draft',
  ListingStatus.published: 'published',
  ListingStatus.sold: 'sold',
  ListingStatus.removed: 'removed',
  ListingStatus.failed: 'failed',
};

_ListingRequest _$ListingRequestFromJson(Map<String, dynamic> json) =>
    _ListingRequest(
      inventoryItemId: (json['inventoryItemId'] as num).toInt(),
      cardPrint: CardPrint.fromJson(json['cardPrint'] as Map<String, dynamic>),
      language: $enumDecode(_$CardLanguageEnumMap, json['language']),
      foil: json['foil'] as bool? ?? false,
      condition: $enumDecode(_$ConditionEnumMap, json['condition']),
      quantity: (json['quantity'] as num).toInt(),
      price: Money.fromJson((json['price'] as num).toInt()),
    );

Map<String, dynamic> _$ListingRequestToJson(_ListingRequest instance) =>
    <String, dynamic>{
      'inventoryItemId': instance.inventoryItemId,
      'cardPrint': instance.cardPrint.toJson(),
      'language': _$CardLanguageEnumMap[instance.language]!,
      'foil': instance.foil,
      'condition': _$ConditionEnumMap[instance.condition]!,
      'quantity': instance.quantity,
      'price': instance.price.toJson(),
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

_ListingResult _$ListingResultFromJson(Map<String, dynamic> json) =>
    _ListingResult(
      request: ListingRequest.fromJson(json['request'] as Map<String, dynamic>),
      success: json['success'] as bool,
      externalId: json['externalId'] as String?,
      errorMessage: json['errorMessage'] as String?,
    );

Map<String, dynamic> _$ListingResultToJson(_ListingResult instance) =>
    <String, dynamic>{
      'request': instance.request.toJson(),
      'success': instance.success,
      'externalId': instance.externalId,
      'errorMessage': instance.errorMessage,
    };

_ListingPreview _$ListingPreviewFromJson(Map<String, dynamic> json) =>
    _ListingPreview(
      marketplace: $enumDecode(_$MarketplaceEnumMap, json['marketplace']),
      requests: (json['requests'] as List<dynamic>)
          .map((e) => ListingRequest.fromJson(e as Map<String, dynamic>))
          .toList(),
      payload: json['payload'] as String,
      warnings:
          (json['warnings'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
    );

Map<String, dynamic> _$ListingPreviewToJson(_ListingPreview instance) =>
    <String, dynamic>{
      'marketplace': _$MarketplaceEnumMap[instance.marketplace]!,
      'requests': instance.requests.map((e) => e.toJson()).toList(),
      'payload': instance.payload,
      'warnings': instance.warnings,
    };

_ExportFile _$ExportFileFromJson(Map<String, dynamic> json) => _ExportFile(
  fileName: json['fileName'] as String,
  mimeType: json['mimeType'] as String,
  content: json['content'] as String,
  rowCount: (json['rowCount'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$ExportFileToJson(_ExportFile instance) =>
    <String, dynamic>{
      'fileName': instance.fileName,
      'mimeType': instance.mimeType,
      'content': instance.content,
      'rowCount': instance.rowCount,
    };

_SellPlanLine _$SellPlanLineFromJson(Map<String, dynamic> json) =>
    _SellPlanLine(
      item: InventoryItem.fromJson(json['item'] as Map<String, dynamic>),
      unitPrice: Money.fromJson((json['unitPrice'] as num).toInt()),
      sellableQuantity: (json['sellableQuantity'] as num).toInt(),
      reservedQuantity: (json['reservedQuantity'] as num?)?.toInt() ?? 0,
      reservedForDecks:
          (json['reservedForDecks'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      customPrice: json['customPrice'] as bool? ?? false,
      excludedForDeck: json['excludedForDeck'] as String?,
    );

Map<String, dynamic> _$SellPlanLineToJson(_SellPlanLine instance) =>
    <String, dynamic>{
      'item': instance.item.toJson(),
      'unitPrice': instance.unitPrice.toJson(),
      'sellableQuantity': instance.sellableQuantity,
      'reservedQuantity': instance.reservedQuantity,
      'reservedForDecks': instance.reservedForDecks,
      'customPrice': instance.customPrice,
      'excludedForDeck': instance.excludedForDeck,
    };

_SellPlan _$SellPlanFromJson(Map<String, dynamic> json) => _SellPlan(
  strategy: $enumDecode(_$PricingStrategyEnumMap, json['strategy']),
  lines:
      (json['lines'] as List<dynamic>?)
          ?.map((e) => SellPlanLine.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <SellPlanLine>[],
  bulkLines:
      (json['bulkLines'] as List<dynamic>?)
          ?.map((e) => SellPlanLine.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <SellPlanLine>[],
  bulkThreshold: json['bulkThreshold'] == null
      ? const Money(10)
      : Money.fromJson((json['bulkThreshold'] as num).toInt()),
  total: Money.fromJson((json['total'] as num).toInt()),
  estimatedNet: Money.fromJson((json['estimatedNet'] as num).toInt()),
);

Map<String, dynamic> _$SellPlanToJson(_SellPlan instance) => <String, dynamic>{
  'strategy': _$PricingStrategyEnumMap[instance.strategy]!,
  'lines': instance.lines.map((e) => e.toJson()).toList(),
  'bulkLines': instance.bulkLines.map((e) => e.toJson()).toList(),
  'bulkThreshold': instance.bulkThreshold.toJson(),
  'total': instance.total.toJson(),
  'estimatedNet': instance.estimatedNet.toJson(),
};

const _$PricingStrategyEnumMap = {
  PricingStrategy.quick: 'quick',
  PricingStrategy.market: 'market',
  PricingStrategy.max: 'max',
};

_SaleEvent _$SaleEventFromJson(Map<String, dynamic> json) => _SaleEvent(
  id: (json['id'] as num).toInt(),
  marketplace: $enumDecode(_$MarketplaceEnumMap, json['marketplace']),
  externalOrderId: json['externalOrderId'] as String?,
  inventoryItemId: (json['inventoryItemId'] as num?)?.toInt(),
  cardName: json['cardName'] as String,
  quantity: (json['quantity'] as num?)?.toInt() ?? 1,
  unitPrice: json['unitPrice'] == null
      ? null
      : Money.fromJson((json['unitPrice'] as num).toInt()),
  soldAt: DateTime.parse(json['soldAt'] as String),
  resolved: json['resolved'] as bool? ?? false,
);

Map<String, dynamic> _$SaleEventToJson(_SaleEvent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'marketplace': _$MarketplaceEnumMap[instance.marketplace]!,
      'externalOrderId': instance.externalOrderId,
      'inventoryItemId': instance.inventoryItemId,
      'cardName': instance.cardName,
      'quantity': instance.quantity,
      'unitPrice': instance.unitPrice?.toJson(),
      'soldAt': instance.soldAt.toIso8601String(),
      'resolved': instance.resolved,
    };

_MarketplaceOrder _$MarketplaceOrderFromJson(Map<String, dynamic> json) =>
    _MarketplaceOrder(
      externalId: json['externalId'] as String,
      marketplace: $enumDecode(_$MarketplaceEnumMap, json['marketplace']),
      createdAt: DateTime.parse(json['createdAt'] as String),
      lines:
          (json['lines'] as List<dynamic>?)
              ?.map((e) => OrderLine.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <OrderLine>[],
    );

Map<String, dynamic> _$MarketplaceOrderToJson(_MarketplaceOrder instance) =>
    <String, dynamic>{
      'externalId': instance.externalId,
      'marketplace': _$MarketplaceEnumMap[instance.marketplace]!,
      'createdAt': instance.createdAt.toIso8601String(),
      'lines': instance.lines.map((e) => e.toJson()).toList(),
    };

_OrderLine _$OrderLineFromJson(Map<String, dynamic> json) => _OrderLine(
  cardName: json['cardName'] as String,
  scryfallId: json['scryfallId'] as String?,
  blueprintId: (json['blueprintId'] as num?)?.toInt(),
  externalProductId: json['externalProductId'] as String?,
  quantity: (json['quantity'] as num?)?.toInt() ?? 1,
  unitPrice: json['unitPrice'] == null
      ? null
      : Money.fromJson((json['unitPrice'] as num).toInt()),
);

Map<String, dynamic> _$OrderLineToJson(_OrderLine instance) =>
    <String, dynamic>{
      'cardName': instance.cardName,
      'scryfallId': instance.scryfallId,
      'blueprintId': instance.blueprintId,
      'externalProductId': instance.externalProductId,
      'quantity': instance.quantity,
      'unitPrice': instance.unitPrice?.toJson(),
    };

_CardTraderAccount _$CardTraderAccountFromJson(Map<String, dynamic> json) =>
    _CardTraderAccount(
      id: (json['id'] as num).toInt(),
      username: json['username'] as String,
      email: json['email'] as String?,
    );

Map<String, dynamic> _$CardTraderAccountToJson(_CardTraderAccount instance) =>
    <String, dynamic>{
      'id': instance.id,
      'username': instance.username,
      'email': instance.email,
    };
