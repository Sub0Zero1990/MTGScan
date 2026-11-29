// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pricing.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PriceQuote _$PriceQuoteFromJson(Map<String, dynamic> json) => _PriceQuote(
  source: $enumDecode(_$PriceSourceEnumMap, json['source']),
  scryfallId: json['scryfallId'] as String?,
  cardmarketId: (json['cardmarketId'] as num?)?.toInt(),
  foil: json['foil'] as bool? ?? false,
  low: json['low'] == null
      ? null
      : Money.fromJson((json['low'] as num).toInt()),
  trend: json['trend'] == null
      ? null
      : Money.fromJson((json['trend'] as num).toInt()),
  avgRecent: json['avgRecent'] == null
      ? null
      : Money.fromJson((json['avgRecent'] as num).toInt()),
  avg1: json['avg1'] == null
      ? null
      : Money.fromJson((json['avg1'] as num).toInt()),
  avg7: json['avg7'] == null
      ? null
      : Money.fromJson((json['avg7'] as num).toInt()),
  avg30: json['avg30'] == null
      ? null
      : Money.fromJson((json['avg30'] as num).toInt()),
  fetchedAt: DateTime.parse(json['fetchedAt'] as String),
);

Map<String, dynamic> _$PriceQuoteToJson(_PriceQuote instance) =>
    <String, dynamic>{
      'source': _$PriceSourceEnumMap[instance.source]!,
      'scryfallId': instance.scryfallId,
      'cardmarketId': instance.cardmarketId,
      'foil': instance.foil,
      'low': instance.low?.toJson(),
      'trend': instance.trend?.toJson(),
      'avgRecent': instance.avgRecent?.toJson(),
      'avg1': instance.avg1?.toJson(),
      'avg7': instance.avg7?.toJson(),
      'avg30': instance.avg30?.toJson(),
      'fetchedAt': instance.fetchedAt.toIso8601String(),
    };

const _$PriceSourceEnumMap = {
  PriceSource.scryfall: 'scryfall',
  PriceSource.cardmarketGuide: 'cardmarketGuide',
  PriceSource.cardtrader: 'cardtrader',
  PriceSource.manual: 'manual',
};

_PriceSnapshot _$PriceSnapshotFromJson(Map<String, dynamic> json) =>
    _PriceSnapshot(
      scryfallId: json['scryfallId'] as String,
      foil: json['foil'] as bool? ?? false,
      condition:
          $enumDecodeNullable(_$ConditionEnumMap, json['condition']) ??
          Condition.nearMint,
      low: json['low'] == null
          ? null
          : Money.fromJson((json['low'] as num).toInt()),
      trend: json['trend'] == null
          ? null
          : Money.fromJson((json['trend'] as num).toInt()),
      avgRecent: json['avgRecent'] == null
          ? null
          : Money.fromJson((json['avgRecent'] as num).toInt()),
      marketplacePrices:
          (json['marketplacePrices'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(
              $enumDecode(_$MarketplaceEnumMap, k),
              Money.fromJson((e as num).toInt()),
            ),
          ) ??
          const <Marketplace, Money>{},
      quotes:
          (json['quotes'] as List<dynamic>?)
              ?.map((e) => PriceQuote.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <PriceQuote>[],
      fetchedAt: DateTime.parse(json['fetchedAt'] as String),
    );

Map<String, dynamic> _$PriceSnapshotToJson(_PriceSnapshot instance) =>
    <String, dynamic>{
      'scryfallId': instance.scryfallId,
      'foil': instance.foil,
      'condition': _$ConditionEnumMap[instance.condition]!,
      'low': instance.low?.toJson(),
      'trend': instance.trend?.toJson(),
      'avgRecent': instance.avgRecent?.toJson(),
      'marketplacePrices': instance.marketplacePrices.map(
        (k, e) => MapEntry(_$MarketplaceEnumMap[k]!, e.toJson()),
      ),
      'quotes': instance.quotes.map((e) => e.toJson()).toList(),
      'fetchedAt': instance.fetchedAt.toIso8601String(),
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

const _$MarketplaceEnumMap = {
  Marketplace.cardtrader: 'cardtrader',
  Marketplace.cardmarket: 'cardmarket',
};

_ConditionMultipliers _$ConditionMultipliersFromJson(
  Map<String, dynamic> json,
) => _ConditionMultipliers(
  basisPoints:
      (json['basisPoints'] as Map<String, dynamic>?)?.map(
        (k, e) =>
            MapEntry($enumDecode(_$ConditionEnumMap, k), (e as num).toInt()),
      ) ??
      kDefaultConditionMultipliers,
);

Map<String, dynamic> _$ConditionMultipliersToJson(
  _ConditionMultipliers instance,
) => <String, dynamic>{
  'basisPoints': instance.basisPoints.map(
    (k, e) => MapEntry(_$ConditionEnumMap[k]!, e),
  ),
};

_MarketplaceFee _$MarketplaceFeeFromJson(Map<String, dynamic> json) =>
    _MarketplaceFee(
      marketplace: $enumDecode(_$MarketplaceEnumMap, json['marketplace']),
      percentBp: (json['percentBp'] as num).toInt(),
      fixed: json['fixed'] == null
          ? Money.zero
          : Money.fromJson((json['fixed'] as num).toInt()),
      minFee: json['minFee'] == null
          ? Money.zero
          : Money.fromJson((json['minFee'] as num).toInt()),
    );

Map<String, dynamic> _$MarketplaceFeeToJson(_MarketplaceFee instance) =>
    <String, dynamic>{
      'marketplace': _$MarketplaceEnumMap[instance.marketplace]!,
      'percentBp': instance.percentBp,
      'fixed': instance.fixed.toJson(),
      'minFee': instance.minFee.toJson(),
    };

_FeeTable _$FeeTableFromJson(Map<String, dynamic> json) => _FeeTable(
  fees: (json['fees'] as Map<String, dynamic>).map(
    (k, e) => MapEntry(
      $enumDecode(_$MarketplaceEnumMap, k),
      MarketplaceFee.fromJson(e as Map<String, dynamic>),
    ),
  ),
);

Map<String, dynamic> _$FeeTableToJson(_FeeTable instance) => <String, dynamic>{
  'fees': instance.fees.map(
    (k, e) => MapEntry(_$MarketplaceEnumMap[k]!, e.toJson()),
  ),
};

_FeeEstimate _$FeeEstimateFromJson(Map<String, dynamic> json) => _FeeEstimate(
  marketplace: $enumDecode(_$MarketplaceEnumMap, json['marketplace']),
  gross: Money.fromJson((json['gross'] as num).toInt()),
  fee: Money.fromJson((json['fee'] as num).toInt()),
  net: Money.fromJson((json['net'] as num).toInt()),
);

Map<String, dynamic> _$FeeEstimateToJson(_FeeEstimate instance) =>
    <String, dynamic>{
      'marketplace': _$MarketplaceEnumMap[instance.marketplace]!,
      'gross': instance.gross.toJson(),
      'fee': instance.fee.toJson(),
      'net': instance.net.toJson(),
    };
