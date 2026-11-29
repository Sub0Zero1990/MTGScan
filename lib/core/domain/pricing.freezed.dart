// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pricing.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PriceQuote {

 PriceSource get source; String? get scryfallId; int? get cardmarketId; bool get foil; Money? get low; Money? get trend;/// Media recente (avg7 se disponibile, altrimenti avg1/avg30).
 Money? get avgRecent; Money? get avg1; Money? get avg7; Money? get avg30; DateTime get fetchedAt;
/// Create a copy of PriceQuote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PriceQuoteCopyWith<PriceQuote> get copyWith => _$PriceQuoteCopyWithImpl<PriceQuote>(this as PriceQuote, _$identity);

  /// Serializes this PriceQuote to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PriceQuote;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PriceQuote&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.scryfallId, _this.scryfallId) || other.scryfallId == _this.scryfallId)&&(identical(other.cardmarketId, _this.cardmarketId) || other.cardmarketId == _this.cardmarketId)&&(identical(other.foil, _this.foil) || other.foil == _this.foil)&&(identical(other.low, _this.low) || other.low == _this.low)&&(identical(other.trend, _this.trend) || other.trend == _this.trend)&&(identical(other.avgRecent, _this.avgRecent) || other.avgRecent == _this.avgRecent)&&(identical(other.avg1, _this.avg1) || other.avg1 == _this.avg1)&&(identical(other.avg7, _this.avg7) || other.avg7 == _this.avg7)&&(identical(other.avg30, _this.avg30) || other.avg30 == _this.avg30)&&(identical(other.fetchedAt, _this.fetchedAt) || other.fetchedAt == _this.fetchedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PriceQuote;
  return Object.hash(runtimeType,_this.source,_this.scryfallId,_this.cardmarketId,_this.foil,_this.low,_this.trend,_this.avgRecent,_this.avg1,_this.avg7,_this.avg30,_this.fetchedAt);
}

@override
String toString() {
  final _this = this as PriceQuote;
  return 'PriceQuote(source: ${_this.source}, scryfallId: ${_this.scryfallId}, cardmarketId: ${_this.cardmarketId}, foil: ${_this.foil}, low: ${_this.low}, trend: ${_this.trend}, avgRecent: ${_this.avgRecent}, avg1: ${_this.avg1}, avg7: ${_this.avg7}, avg30: ${_this.avg30}, fetchedAt: ${_this.fetchedAt})';
}


}

/// @nodoc
abstract mixin class $PriceQuoteCopyWith<$Res>  {
  factory $PriceQuoteCopyWith(PriceQuote value, $Res Function(PriceQuote) _then) = _$PriceQuoteCopyWithImpl;
@useResult
$Res call({
 PriceSource source, String? scryfallId, int? cardmarketId, bool foil, Money? low, Money? trend, Money? avgRecent, Money? avg1, Money? avg7, Money? avg30, DateTime fetchedAt
});




}
/// @nodoc
class _$PriceQuoteCopyWithImpl<$Res>
    implements $PriceQuoteCopyWith<$Res> {
  _$PriceQuoteCopyWithImpl(this._self, this._then);

  final PriceQuote _self;
  final $Res Function(PriceQuote) _then;

/// Create a copy of PriceQuote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? source = null,Object? scryfallId = freezed,Object? cardmarketId = freezed,Object? foil = null,Object? low = freezed,Object? trend = freezed,Object? avgRecent = freezed,Object? avg1 = freezed,Object? avg7 = freezed,Object? avg30 = freezed,Object? fetchedAt = null,}) {
  return _then(PriceQuote(
source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as PriceSource,scryfallId: freezed == scryfallId ? _self.scryfallId : scryfallId // ignore: cast_nullable_to_non_nullable
as String?,cardmarketId: freezed == cardmarketId ? _self.cardmarketId : cardmarketId // ignore: cast_nullable_to_non_nullable
as int?,foil: null == foil ? _self.foil : foil // ignore: cast_nullable_to_non_nullable
as bool,low: freezed == low ? _self.low : low // ignore: cast_nullable_to_non_nullable
as Money?,trend: freezed == trend ? _self.trend : trend // ignore: cast_nullable_to_non_nullable
as Money?,avgRecent: freezed == avgRecent ? _self.avgRecent : avgRecent // ignore: cast_nullable_to_non_nullable
as Money?,avg1: freezed == avg1 ? _self.avg1 : avg1 // ignore: cast_nullable_to_non_nullable
as Money?,avg7: freezed == avg7 ? _self.avg7 : avg7 // ignore: cast_nullable_to_non_nullable
as Money?,avg30: freezed == avg30 ? _self.avg30 : avg30 // ignore: cast_nullable_to_non_nullable
as Money?,fetchedAt: null == fetchedAt ? _self.fetchedAt : fetchedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _PriceQuote implements PriceQuote {
  const _PriceQuote({required this.source, this.scryfallId, this.cardmarketId, this.foil = false, this.low, this.trend, this.avgRecent, this.avg1, this.avg7, this.avg30, required this.fetchedAt});
  factory _PriceQuote.fromJson(Map<String, dynamic> json) => _$PriceQuoteFromJson(json);

@override final  PriceSource source;
@override final  String? scryfallId;
@override final  int? cardmarketId;
@override@JsonKey() final  bool foil;
@override final  Money? low;
@override final  Money? trend;
/// Media recente (avg7 se disponibile, altrimenti avg1/avg30).
@override final  Money? avgRecent;
@override final  Money? avg1;
@override final  Money? avg7;
@override final  Money? avg30;
@override final  DateTime fetchedAt;

/// Create a copy of PriceQuote
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PriceQuoteCopyWith<_PriceQuote> get copyWith => __$PriceQuoteCopyWithImpl<_PriceQuote>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PriceQuoteToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PriceQuote&&(identical(other.source, source) || other.source == source)&&(identical(other.scryfallId, scryfallId) || other.scryfallId == scryfallId)&&(identical(other.cardmarketId, cardmarketId) || other.cardmarketId == cardmarketId)&&(identical(other.foil, foil) || other.foil == foil)&&(identical(other.low, low) || other.low == low)&&(identical(other.trend, trend) || other.trend == trend)&&(identical(other.avgRecent, avgRecent) || other.avgRecent == avgRecent)&&(identical(other.avg1, avg1) || other.avg1 == avg1)&&(identical(other.avg7, avg7) || other.avg7 == avg7)&&(identical(other.avg30, avg30) || other.avg30 == avg30)&&(identical(other.fetchedAt, fetchedAt) || other.fetchedAt == fetchedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,source,scryfallId,cardmarketId,foil,low,trend,avgRecent,avg1,avg7,avg30,fetchedAt);
}

@override
String toString() {
    return 'PriceQuote(source: $source, scryfallId: $scryfallId, cardmarketId: $cardmarketId, foil: $foil, low: $low, trend: $trend, avgRecent: $avgRecent, avg1: $avg1, avg7: $avg7, avg30: $avg30, fetchedAt: $fetchedAt)';
}


}

/// @nodoc
abstract mixin class _$PriceQuoteCopyWith<$Res> implements $PriceQuoteCopyWith<$Res> {
  factory _$PriceQuoteCopyWith(_PriceQuote value, $Res Function(_PriceQuote) _then) = __$PriceQuoteCopyWithImpl;
@override @useResult
$Res call({
 PriceSource source, String? scryfallId, int? cardmarketId, bool foil, Money? low, Money? trend, Money? avgRecent, Money? avg1, Money? avg7, Money? avg30, DateTime fetchedAt
});




}
/// @nodoc
class __$PriceQuoteCopyWithImpl<$Res>
    implements _$PriceQuoteCopyWith<$Res> {
  __$PriceQuoteCopyWithImpl(this._self, this._then);

  final _PriceQuote _self;
  final $Res Function(_PriceQuote) _then;

/// Create a copy of PriceQuote
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? source = null,Object? scryfallId = freezed,Object? cardmarketId = freezed,Object? foil = null,Object? low = freezed,Object? trend = freezed,Object? avgRecent = freezed,Object? avg1 = freezed,Object? avg7 = freezed,Object? avg30 = freezed,Object? fetchedAt = null,}) {
  return _then(_PriceQuote(
source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as PriceSource,scryfallId: freezed == scryfallId ? _self.scryfallId : scryfallId // ignore: cast_nullable_to_non_nullable
as String?,cardmarketId: freezed == cardmarketId ? _self.cardmarketId : cardmarketId // ignore: cast_nullable_to_non_nullable
as int?,foil: null == foil ? _self.foil : foil // ignore: cast_nullable_to_non_nullable
as bool,low: freezed == low ? _self.low : low // ignore: cast_nullable_to_non_nullable
as Money?,trend: freezed == trend ? _self.trend : trend // ignore: cast_nullable_to_non_nullable
as Money?,avgRecent: freezed == avgRecent ? _self.avgRecent : avgRecent // ignore: cast_nullable_to_non_nullable
as Money?,avg1: freezed == avg1 ? _self.avg1 : avg1 // ignore: cast_nullable_to_non_nullable
as Money?,avg7: freezed == avg7 ? _self.avg7 : avg7 // ignore: cast_nullable_to_non_nullable
as Money?,avg30: freezed == avg30 ? _self.avg30 : avg30 // ignore: cast_nullable_to_non_nullable
as Money?,fetchedAt: null == fetchedAt ? _self.fetchedAt : fetchedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$PriceSnapshot {

 String get scryfallId; bool get foil; Condition get condition;/// "Più basso".
 Money? get low;/// "Trend".
 Money? get trend;/// "Media recente".
 Money? get avgRecent;/// Prezzo unitario di riferimento **per marketplace**, già corretto per
/// condizione: quanto costa comprarla / a quanto si vende lì.
/// Convenzione (WP-D): Cardmarket = trend (price guide, poi Scryfall);
/// CardTrader = prezzo più basso del marketplace CardTrader
/// ([CardTraderClient.marketQuote]). Un marketplace senza dati è assente.
/// Usato da WP-F (costo per completare un mazzo per marketplace, p. 9),
/// WP-G (costo idee) e dalla schermata Prezzo.
 Map<Marketplace, Money> get marketplacePrices; List<PriceQuote> get quotes; DateTime get fetchedAt;
/// Create a copy of PriceSnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PriceSnapshotCopyWith<PriceSnapshot> get copyWith => _$PriceSnapshotCopyWithImpl<PriceSnapshot>(this as PriceSnapshot, _$identity);

  /// Serializes this PriceSnapshot to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PriceSnapshot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PriceSnapshot&&(identical(other.scryfallId, _this.scryfallId) || other.scryfallId == _this.scryfallId)&&(identical(other.foil, _this.foil) || other.foil == _this.foil)&&(identical(other.condition, _this.condition) || other.condition == _this.condition)&&(identical(other.low, _this.low) || other.low == _this.low)&&(identical(other.trend, _this.trend) || other.trend == _this.trend)&&(identical(other.avgRecent, _this.avgRecent) || other.avgRecent == _this.avgRecent)&&const DeepCollectionEquality().equals(other.marketplacePrices, _this.marketplacePrices)&&const DeepCollectionEquality().equals(other.quotes, _this.quotes)&&(identical(other.fetchedAt, _this.fetchedAt) || other.fetchedAt == _this.fetchedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PriceSnapshot;
  return Object.hash(runtimeType,_this.scryfallId,_this.foil,_this.condition,_this.low,_this.trend,_this.avgRecent,const DeepCollectionEquality().hash(_this.marketplacePrices),const DeepCollectionEquality().hash(_this.quotes),_this.fetchedAt);
}

@override
String toString() {
  final _this = this as PriceSnapshot;
  return 'PriceSnapshot(scryfallId: ${_this.scryfallId}, foil: ${_this.foil}, condition: ${_this.condition}, low: ${_this.low}, trend: ${_this.trend}, avgRecent: ${_this.avgRecent}, marketplacePrices: ${_this.marketplacePrices}, quotes: ${_this.quotes}, fetchedAt: ${_this.fetchedAt})';
}


}

/// @nodoc
abstract mixin class $PriceSnapshotCopyWith<$Res>  {
  factory $PriceSnapshotCopyWith(PriceSnapshot value, $Res Function(PriceSnapshot) _then) = _$PriceSnapshotCopyWithImpl;
@useResult
$Res call({
 String scryfallId, bool foil, Condition condition, Money? low, Money? trend, Money? avgRecent, Map<Marketplace, Money> marketplacePrices, List<PriceQuote> quotes, DateTime fetchedAt
});




}
/// @nodoc
class _$PriceSnapshotCopyWithImpl<$Res>
    implements $PriceSnapshotCopyWith<$Res> {
  _$PriceSnapshotCopyWithImpl(this._self, this._then);

  final PriceSnapshot _self;
  final $Res Function(PriceSnapshot) _then;

/// Create a copy of PriceSnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? scryfallId = null,Object? foil = null,Object? condition = null,Object? low = freezed,Object? trend = freezed,Object? avgRecent = freezed,Object? marketplacePrices = null,Object? quotes = null,Object? fetchedAt = null,}) {
  return _then(PriceSnapshot(
scryfallId: null == scryfallId ? _self.scryfallId : scryfallId // ignore: cast_nullable_to_non_nullable
as String,foil: null == foil ? _self.foil : foil // ignore: cast_nullable_to_non_nullable
as bool,condition: null == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as Condition,low: freezed == low ? _self.low : low // ignore: cast_nullable_to_non_nullable
as Money?,trend: freezed == trend ? _self.trend : trend // ignore: cast_nullable_to_non_nullable
as Money?,avgRecent: freezed == avgRecent ? _self.avgRecent : avgRecent // ignore: cast_nullable_to_non_nullable
as Money?,marketplacePrices: null == marketplacePrices ? _self.marketplacePrices : marketplacePrices // ignore: cast_nullable_to_non_nullable
as Map<Marketplace, Money>,quotes: null == quotes ? _self.quotes : quotes // ignore: cast_nullable_to_non_nullable
as List<PriceQuote>,fetchedAt: null == fetchedAt ? _self.fetchedAt : fetchedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _PriceSnapshot extends PriceSnapshot {
  const _PriceSnapshot({required this.scryfallId, this.foil = false, this.condition = Condition.nearMint, this.low, this.trend, this.avgRecent,  Map<Marketplace, Money> marketplacePrices = const <Marketplace, Money>{},  List<PriceQuote> quotes = const <PriceQuote>[], required this.fetchedAt}): _marketplacePrices = marketplacePrices,_quotes = quotes,super._();
  factory _PriceSnapshot.fromJson(Map<String, dynamic> json) => _$PriceSnapshotFromJson(json);

@override final  String scryfallId;
@override@JsonKey() final  bool foil;
@override@JsonKey() final  Condition condition;
/// "Più basso".
@override final  Money? low;
/// "Trend".
@override final  Money? trend;
/// "Media recente".
@override final  Money? avgRecent;
/// Prezzo unitario di riferimento **per marketplace**, già corretto per
/// condizione: quanto costa comprarla / a quanto si vende lì.
/// Convenzione (WP-D): Cardmarket = trend (price guide, poi Scryfall);
/// CardTrader = prezzo più basso del marketplace CardTrader
/// ([CardTraderClient.marketQuote]). Un marketplace senza dati è assente.
/// Usato da WP-F (costo per completare un mazzo per marketplace, p. 9),
/// WP-G (costo idee) e dalla schermata Prezzo.
 final  Map<Marketplace, Money> _marketplacePrices;
/// Prezzo unitario di riferimento **per marketplace**, già corretto per
/// condizione: quanto costa comprarla / a quanto si vende lì.
/// Convenzione (WP-D): Cardmarket = trend (price guide, poi Scryfall);
/// CardTrader = prezzo più basso del marketplace CardTrader
/// ([CardTraderClient.marketQuote]). Un marketplace senza dati è assente.
/// Usato da WP-F (costo per completare un mazzo per marketplace, p. 9),
/// WP-G (costo idee) e dalla schermata Prezzo.
@override@JsonKey() Map<Marketplace, Money> get marketplacePrices {
  if (_marketplacePrices is EqualUnmodifiableMapView) return _marketplacePrices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_marketplacePrices);
}

 final  List<PriceQuote> _quotes;
@override@JsonKey() List<PriceQuote> get quotes {
  if (_quotes is EqualUnmodifiableListView) return _quotes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_quotes);
}

@override final  DateTime fetchedAt;

/// Create a copy of PriceSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PriceSnapshotCopyWith<_PriceSnapshot> get copyWith => __$PriceSnapshotCopyWithImpl<_PriceSnapshot>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PriceSnapshotToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PriceSnapshot&&(identical(other.scryfallId, scryfallId) || other.scryfallId == scryfallId)&&(identical(other.foil, foil) || other.foil == foil)&&(identical(other.condition, condition) || other.condition == condition)&&(identical(other.low, low) || other.low == low)&&(identical(other.trend, trend) || other.trend == trend)&&(identical(other.avgRecent, avgRecent) || other.avgRecent == avgRecent)&&const DeepCollectionEquality().equals(other.marketplacePrices, _marketplacePrices)&&const DeepCollectionEquality().equals(other.quotes, _quotes)&&(identical(other.fetchedAt, fetchedAt) || other.fetchedAt == fetchedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,scryfallId,foil,condition,low,trend,avgRecent,const DeepCollectionEquality().hash(_marketplacePrices),const DeepCollectionEquality().hash(_quotes),fetchedAt);
}

@override
String toString() {
    return 'PriceSnapshot(scryfallId: $scryfallId, foil: $foil, condition: $condition, low: $low, trend: $trend, avgRecent: $avgRecent, marketplacePrices: $marketplacePrices, quotes: $quotes, fetchedAt: $fetchedAt)';
}


}

/// @nodoc
abstract mixin class _$PriceSnapshotCopyWith<$Res> implements $PriceSnapshotCopyWith<$Res> {
  factory _$PriceSnapshotCopyWith(_PriceSnapshot value, $Res Function(_PriceSnapshot) _then) = __$PriceSnapshotCopyWithImpl;
@override @useResult
$Res call({
 String scryfallId, bool foil, Condition condition, Money? low, Money? trend, Money? avgRecent, Map<Marketplace, Money> marketplacePrices, List<PriceQuote> quotes, DateTime fetchedAt
});




}
/// @nodoc
class __$PriceSnapshotCopyWithImpl<$Res>
    implements _$PriceSnapshotCopyWith<$Res> {
  __$PriceSnapshotCopyWithImpl(this._self, this._then);

  final _PriceSnapshot _self;
  final $Res Function(_PriceSnapshot) _then;

/// Create a copy of PriceSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? scryfallId = null,Object? foil = null,Object? condition = null,Object? low = freezed,Object? trend = freezed,Object? avgRecent = freezed,Object? marketplacePrices = null,Object? quotes = null,Object? fetchedAt = null,}) {
  return _then(_PriceSnapshot(
scryfallId: null == scryfallId ? _self.scryfallId : scryfallId // ignore: cast_nullable_to_non_nullable
as String,foil: null == foil ? _self.foil : foil // ignore: cast_nullable_to_non_nullable
as bool,condition: null == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as Condition,low: freezed == low ? _self.low : low // ignore: cast_nullable_to_non_nullable
as Money?,trend: freezed == trend ? _self.trend : trend // ignore: cast_nullable_to_non_nullable
as Money?,avgRecent: freezed == avgRecent ? _self.avgRecent : avgRecent // ignore: cast_nullable_to_non_nullable
as Money?,marketplacePrices: null == marketplacePrices ? _self._marketplacePrices : marketplacePrices // ignore: cast_nullable_to_non_nullable
as Map<Marketplace, Money>,quotes: null == quotes ? _self._quotes : quotes // ignore: cast_nullable_to_non_nullable
as List<PriceQuote>,fetchedAt: null == fetchedAt ? _self.fetchedAt : fetchedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$ConditionMultipliers {

 Map<Condition, int> get basisPoints;
/// Create a copy of ConditionMultipliers
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConditionMultipliersCopyWith<ConditionMultipliers> get copyWith => _$ConditionMultipliersCopyWithImpl<ConditionMultipliers>(this as ConditionMultipliers, _$identity);

  /// Serializes this ConditionMultipliers to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ConditionMultipliers;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConditionMultipliers&&const DeepCollectionEquality().equals(other.basisPoints, _this.basisPoints));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ConditionMultipliers;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.basisPoints));
}

@override
String toString() {
  final _this = this as ConditionMultipliers;
  return 'ConditionMultipliers(basisPoints: ${_this.basisPoints})';
}


}

/// @nodoc
abstract mixin class $ConditionMultipliersCopyWith<$Res>  {
  factory $ConditionMultipliersCopyWith(ConditionMultipliers value, $Res Function(ConditionMultipliers) _then) = _$ConditionMultipliersCopyWithImpl;
@useResult
$Res call({
 Map<Condition, int> basisPoints
});




}
/// @nodoc
class _$ConditionMultipliersCopyWithImpl<$Res>
    implements $ConditionMultipliersCopyWith<$Res> {
  _$ConditionMultipliersCopyWithImpl(this._self, this._then);

  final ConditionMultipliers _self;
  final $Res Function(ConditionMultipliers) _then;

/// Create a copy of ConditionMultipliers
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? basisPoints = null,}) {
  return _then(ConditionMultipliers(
basisPoints: null == basisPoints ? _self.basisPoints : basisPoints // ignore: cast_nullable_to_non_nullable
as Map<Condition, int>,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _ConditionMultipliers extends ConditionMultipliers {
  const _ConditionMultipliers({ Map<Condition, int> basisPoints = kDefaultConditionMultipliers}): _basisPoints = basisPoints,super._();
  factory _ConditionMultipliers.fromJson(Map<String, dynamic> json) => _$ConditionMultipliersFromJson(json);

 final  Map<Condition, int> _basisPoints;
@override@JsonKey() Map<Condition, int> get basisPoints {
  if (_basisPoints is EqualUnmodifiableMapView) return _basisPoints;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_basisPoints);
}


/// Create a copy of ConditionMultipliers
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConditionMultipliersCopyWith<_ConditionMultipliers> get copyWith => __$ConditionMultipliersCopyWithImpl<_ConditionMultipliers>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ConditionMultipliersToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConditionMultipliers&&const DeepCollectionEquality().equals(other.basisPoints, _basisPoints));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_basisPoints));
}

@override
String toString() {
    return 'ConditionMultipliers(basisPoints: $basisPoints)';
}


}

/// @nodoc
abstract mixin class _$ConditionMultipliersCopyWith<$Res> implements $ConditionMultipliersCopyWith<$Res> {
  factory _$ConditionMultipliersCopyWith(_ConditionMultipliers value, $Res Function(_ConditionMultipliers) _then) = __$ConditionMultipliersCopyWithImpl;
@override @useResult
$Res call({
 Map<Condition, int> basisPoints
});




}
/// @nodoc
class __$ConditionMultipliersCopyWithImpl<$Res>
    implements _$ConditionMultipliersCopyWith<$Res> {
  __$ConditionMultipliersCopyWithImpl(this._self, this._then);

  final _ConditionMultipliers _self;
  final $Res Function(_ConditionMultipliers) _then;

/// Create a copy of ConditionMultipliers
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? basisPoints = null,}) {
  return _then(_ConditionMultipliers(
basisPoints: null == basisPoints ? _self._basisPoints : basisPoints // ignore: cast_nullable_to_non_nullable
as Map<Condition, int>,
  ));
}


}


/// @nodoc
mixin _$MarketplaceFee {

 Marketplace get marketplace; int get percentBp; Money get fixed; Money get minFee;
/// Create a copy of MarketplaceFee
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MarketplaceFeeCopyWith<MarketplaceFee> get copyWith => _$MarketplaceFeeCopyWithImpl<MarketplaceFee>(this as MarketplaceFee, _$identity);

  /// Serializes this MarketplaceFee to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MarketplaceFee;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MarketplaceFee&&(identical(other.marketplace, _this.marketplace) || other.marketplace == _this.marketplace)&&(identical(other.percentBp, _this.percentBp) || other.percentBp == _this.percentBp)&&(identical(other.fixed, _this.fixed) || other.fixed == _this.fixed)&&(identical(other.minFee, _this.minFee) || other.minFee == _this.minFee));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MarketplaceFee;
  return Object.hash(runtimeType,_this.marketplace,_this.percentBp,_this.fixed,_this.minFee);
}

@override
String toString() {
  final _this = this as MarketplaceFee;
  return 'MarketplaceFee(marketplace: ${_this.marketplace}, percentBp: ${_this.percentBp}, fixed: ${_this.fixed}, minFee: ${_this.minFee})';
}


}

/// @nodoc
abstract mixin class $MarketplaceFeeCopyWith<$Res>  {
  factory $MarketplaceFeeCopyWith(MarketplaceFee value, $Res Function(MarketplaceFee) _then) = _$MarketplaceFeeCopyWithImpl;
@useResult
$Res call({
 Marketplace marketplace, int percentBp, Money fixed, Money minFee
});




}
/// @nodoc
class _$MarketplaceFeeCopyWithImpl<$Res>
    implements $MarketplaceFeeCopyWith<$Res> {
  _$MarketplaceFeeCopyWithImpl(this._self, this._then);

  final MarketplaceFee _self;
  final $Res Function(MarketplaceFee) _then;

/// Create a copy of MarketplaceFee
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? marketplace = null,Object? percentBp = null,Object? fixed = null,Object? minFee = null,}) {
  return _then(MarketplaceFee(
marketplace: null == marketplace ? _self.marketplace : marketplace // ignore: cast_nullable_to_non_nullable
as Marketplace,percentBp: null == percentBp ? _self.percentBp : percentBp // ignore: cast_nullable_to_non_nullable
as int,fixed: null == fixed ? _self.fixed : fixed // ignore: cast_nullable_to_non_nullable
as Money,minFee: null == minFee ? _self.minFee : minFee // ignore: cast_nullable_to_non_nullable
as Money,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _MarketplaceFee implements MarketplaceFee {
  const _MarketplaceFee({required this.marketplace, required this.percentBp, this.fixed = Money.zero, this.minFee = Money.zero});
  factory _MarketplaceFee.fromJson(Map<String, dynamic> json) => _$MarketplaceFeeFromJson(json);

@override final  Marketplace marketplace;
@override final  int percentBp;
@override@JsonKey() final  Money fixed;
@override@JsonKey() final  Money minFee;

/// Create a copy of MarketplaceFee
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MarketplaceFeeCopyWith<_MarketplaceFee> get copyWith => __$MarketplaceFeeCopyWithImpl<_MarketplaceFee>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MarketplaceFeeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MarketplaceFee&&(identical(other.marketplace, marketplace) || other.marketplace == marketplace)&&(identical(other.percentBp, percentBp) || other.percentBp == percentBp)&&(identical(other.fixed, fixed) || other.fixed == fixed)&&(identical(other.minFee, minFee) || other.minFee == minFee));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,marketplace,percentBp,fixed,minFee);
}

@override
String toString() {
    return 'MarketplaceFee(marketplace: $marketplace, percentBp: $percentBp, fixed: $fixed, minFee: $minFee)';
}


}

/// @nodoc
abstract mixin class _$MarketplaceFeeCopyWith<$Res> implements $MarketplaceFeeCopyWith<$Res> {
  factory _$MarketplaceFeeCopyWith(_MarketplaceFee value, $Res Function(_MarketplaceFee) _then) = __$MarketplaceFeeCopyWithImpl;
@override @useResult
$Res call({
 Marketplace marketplace, int percentBp, Money fixed, Money minFee
});




}
/// @nodoc
class __$MarketplaceFeeCopyWithImpl<$Res>
    implements _$MarketplaceFeeCopyWith<$Res> {
  __$MarketplaceFeeCopyWithImpl(this._self, this._then);

  final _MarketplaceFee _self;
  final $Res Function(_MarketplaceFee) _then;

/// Create a copy of MarketplaceFee
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? marketplace = null,Object? percentBp = null,Object? fixed = null,Object? minFee = null,}) {
  return _then(_MarketplaceFee(
marketplace: null == marketplace ? _self.marketplace : marketplace // ignore: cast_nullable_to_non_nullable
as Marketplace,percentBp: null == percentBp ? _self.percentBp : percentBp // ignore: cast_nullable_to_non_nullable
as int,fixed: null == fixed ? _self.fixed : fixed // ignore: cast_nullable_to_non_nullable
as Money,minFee: null == minFee ? _self.minFee : minFee // ignore: cast_nullable_to_non_nullable
as Money,
  ));
}


}


/// @nodoc
mixin _$FeeTable {

 Map<Marketplace, MarketplaceFee> get fees;
/// Create a copy of FeeTable
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeeTableCopyWith<FeeTable> get copyWith => _$FeeTableCopyWithImpl<FeeTable>(this as FeeTable, _$identity);

  /// Serializes this FeeTable to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FeeTable;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeeTable&&const DeepCollectionEquality().equals(other.fees, _this.fees));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FeeTable;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.fees));
}

@override
String toString() {
  final _this = this as FeeTable;
  return 'FeeTable(fees: ${_this.fees})';
}


}

/// @nodoc
abstract mixin class $FeeTableCopyWith<$Res>  {
  factory $FeeTableCopyWith(FeeTable value, $Res Function(FeeTable) _then) = _$FeeTableCopyWithImpl;
@useResult
$Res call({
 Map<Marketplace, MarketplaceFee> fees
});




}
/// @nodoc
class _$FeeTableCopyWithImpl<$Res>
    implements $FeeTableCopyWith<$Res> {
  _$FeeTableCopyWithImpl(this._self, this._then);

  final FeeTable _self;
  final $Res Function(FeeTable) _then;

/// Create a copy of FeeTable
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fees = null,}) {
  return _then(FeeTable(
fees: null == fees ? _self.fees : fees // ignore: cast_nullable_to_non_nullable
as Map<Marketplace, MarketplaceFee>,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _FeeTable extends FeeTable {
  const _FeeTable({required  Map<Marketplace, MarketplaceFee> fees}): _fees = fees,super._();
  factory _FeeTable.fromJson(Map<String, dynamic> json) => _$FeeTableFromJson(json);

 final  Map<Marketplace, MarketplaceFee> _fees;
@override Map<Marketplace, MarketplaceFee> get fees {
  if (_fees is EqualUnmodifiableMapView) return _fees;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_fees);
}


/// Create a copy of FeeTable
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeeTableCopyWith<_FeeTable> get copyWith => __$FeeTableCopyWithImpl<_FeeTable>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FeeTableToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeeTable&&const DeepCollectionEquality().equals(other.fees, _fees));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_fees));
}

@override
String toString() {
    return 'FeeTable(fees: $fees)';
}


}

/// @nodoc
abstract mixin class _$FeeTableCopyWith<$Res> implements $FeeTableCopyWith<$Res> {
  factory _$FeeTableCopyWith(_FeeTable value, $Res Function(_FeeTable) _then) = __$FeeTableCopyWithImpl;
@override @useResult
$Res call({
 Map<Marketplace, MarketplaceFee> fees
});




}
/// @nodoc
class __$FeeTableCopyWithImpl<$Res>
    implements _$FeeTableCopyWith<$Res> {
  __$FeeTableCopyWithImpl(this._self, this._then);

  final _FeeTable _self;
  final $Res Function(_FeeTable) _then;

/// Create a copy of FeeTable
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fees = null,}) {
  return _then(_FeeTable(
fees: null == fees ? _self._fees : fees // ignore: cast_nullable_to_non_nullable
as Map<Marketplace, MarketplaceFee>,
  ));
}


}


/// @nodoc
mixin _$FeeEstimate {

 Marketplace get marketplace; Money get gross; Money get fee; Money get net;
/// Create a copy of FeeEstimate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeeEstimateCopyWith<FeeEstimate> get copyWith => _$FeeEstimateCopyWithImpl<FeeEstimate>(this as FeeEstimate, _$identity);

  /// Serializes this FeeEstimate to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FeeEstimate;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeeEstimate&&(identical(other.marketplace, _this.marketplace) || other.marketplace == _this.marketplace)&&(identical(other.gross, _this.gross) || other.gross == _this.gross)&&(identical(other.fee, _this.fee) || other.fee == _this.fee)&&(identical(other.net, _this.net) || other.net == _this.net));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FeeEstimate;
  return Object.hash(runtimeType,_this.marketplace,_this.gross,_this.fee,_this.net);
}

@override
String toString() {
  final _this = this as FeeEstimate;
  return 'FeeEstimate(marketplace: ${_this.marketplace}, gross: ${_this.gross}, fee: ${_this.fee}, net: ${_this.net})';
}


}

/// @nodoc
abstract mixin class $FeeEstimateCopyWith<$Res>  {
  factory $FeeEstimateCopyWith(FeeEstimate value, $Res Function(FeeEstimate) _then) = _$FeeEstimateCopyWithImpl;
@useResult
$Res call({
 Marketplace marketplace, Money gross, Money fee, Money net
});




}
/// @nodoc
class _$FeeEstimateCopyWithImpl<$Res>
    implements $FeeEstimateCopyWith<$Res> {
  _$FeeEstimateCopyWithImpl(this._self, this._then);

  final FeeEstimate _self;
  final $Res Function(FeeEstimate) _then;

/// Create a copy of FeeEstimate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? marketplace = null,Object? gross = null,Object? fee = null,Object? net = null,}) {
  return _then(FeeEstimate(
marketplace: null == marketplace ? _self.marketplace : marketplace // ignore: cast_nullable_to_non_nullable
as Marketplace,gross: null == gross ? _self.gross : gross // ignore: cast_nullable_to_non_nullable
as Money,fee: null == fee ? _self.fee : fee // ignore: cast_nullable_to_non_nullable
as Money,net: null == net ? _self.net : net // ignore: cast_nullable_to_non_nullable
as Money,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _FeeEstimate implements FeeEstimate {
  const _FeeEstimate({required this.marketplace, required this.gross, required this.fee, required this.net});
  factory _FeeEstimate.fromJson(Map<String, dynamic> json) => _$FeeEstimateFromJson(json);

@override final  Marketplace marketplace;
@override final  Money gross;
@override final  Money fee;
@override final  Money net;

/// Create a copy of FeeEstimate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeeEstimateCopyWith<_FeeEstimate> get copyWith => __$FeeEstimateCopyWithImpl<_FeeEstimate>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FeeEstimateToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeeEstimate&&(identical(other.marketplace, marketplace) || other.marketplace == marketplace)&&(identical(other.gross, gross) || other.gross == gross)&&(identical(other.fee, fee) || other.fee == fee)&&(identical(other.net, net) || other.net == net));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,marketplace,gross,fee,net);
}

@override
String toString() {
    return 'FeeEstimate(marketplace: $marketplace, gross: $gross, fee: $fee, net: $net)';
}


}

/// @nodoc
abstract mixin class _$FeeEstimateCopyWith<$Res> implements $FeeEstimateCopyWith<$Res> {
  factory _$FeeEstimateCopyWith(_FeeEstimate value, $Res Function(_FeeEstimate) _then) = __$FeeEstimateCopyWithImpl;
@override @useResult
$Res call({
 Marketplace marketplace, Money gross, Money fee, Money net
});




}
/// @nodoc
class __$FeeEstimateCopyWithImpl<$Res>
    implements _$FeeEstimateCopyWith<$Res> {
  __$FeeEstimateCopyWithImpl(this._self, this._then);

  final _FeeEstimate _self;
  final $Res Function(_FeeEstimate) _then;

/// Create a copy of FeeEstimate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? marketplace = null,Object? gross = null,Object? fee = null,Object? net = null,}) {
  return _then(_FeeEstimate(
marketplace: null == marketplace ? _self.marketplace : marketplace // ignore: cast_nullable_to_non_nullable
as Marketplace,gross: null == gross ? _self.gross : gross // ignore: cast_nullable_to_non_nullable
as Money,fee: null == fee ? _self.fee : fee // ignore: cast_nullable_to_non_nullable
as Money,net: null == net ? _self.net : net // ignore: cast_nullable_to_non_nullable
as Money,
  ));
}


}

// dart format on
