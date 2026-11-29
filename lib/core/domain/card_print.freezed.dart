// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'card_print.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CardPrint {

/// `id` Scryfall della stampa (UUID). Chiave primaria ovunque.
 String get scryfallId;/// `oracle_id` Scryfall: uguale per tutte le stampe della stessa carta.
 String? get oracleId;/// Nome oracle in inglese (`name`). Si usa per il matching dei mazzi.
 String get oracleName;/// Nome stampato nella lingua della stampa (`printed_name`), se diverso.
 String? get printedName;/// Codice set Scryfall in minuscolo (`wot`).
 String get setCode;/// Nome del set (`Enchanting Tales`).
 String get setName;/// Collector number come stringa (`23`, `23★`, `123a`).
 String get collectorNumber; CardLanguage get lang; Rarity get rarity; List<MtgColor> get colors; List<MtgColor> get colorIdentity; String? get typeLine; String? get manaCost;/// Mana value (Scryfall `cmc`). Non è un importo: il double è ammesso.
 double get cmc;/// `cardmarket_id` Scryfall (idProduct di Cardmarket).
 int? get cardmarketId;/// `game_changer` Scryfall, per il bracket Commander.
 bool get gameChanger; String? get imageSmall; String? get imageNormal; String? get imageArtCrop;/// `prices.eur` (trend Cardmarket) al momento del fetch.
 Money? get priceEur;/// `prices.eur_foil`.
 Money? get priceEurFoil; bool get hasNonFoil; bool get hasFoil;/// `legalities` Scryfall: formato → `legal` / `not_legal` / `banned` / `restricted`.
 Map<String, String> get legalities; DateTime? get releasedAt;
/// Create a copy of CardPrint
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CardPrintCopyWith<CardPrint> get copyWith => _$CardPrintCopyWithImpl<CardPrint>(this as CardPrint, _$identity);

  /// Serializes this CardPrint to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CardPrint;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CardPrint&&(identical(other.scryfallId, _this.scryfallId) || other.scryfallId == _this.scryfallId)&&(identical(other.oracleId, _this.oracleId) || other.oracleId == _this.oracleId)&&(identical(other.oracleName, _this.oracleName) || other.oracleName == _this.oracleName)&&(identical(other.printedName, _this.printedName) || other.printedName == _this.printedName)&&(identical(other.setCode, _this.setCode) || other.setCode == _this.setCode)&&(identical(other.setName, _this.setName) || other.setName == _this.setName)&&(identical(other.collectorNumber, _this.collectorNumber) || other.collectorNumber == _this.collectorNumber)&&(identical(other.lang, _this.lang) || other.lang == _this.lang)&&(identical(other.rarity, _this.rarity) || other.rarity == _this.rarity)&&const DeepCollectionEquality().equals(other.colors, _this.colors)&&const DeepCollectionEquality().equals(other.colorIdentity, _this.colorIdentity)&&(identical(other.typeLine, _this.typeLine) || other.typeLine == _this.typeLine)&&(identical(other.manaCost, _this.manaCost) || other.manaCost == _this.manaCost)&&(identical(other.cmc, _this.cmc) || other.cmc == _this.cmc)&&(identical(other.cardmarketId, _this.cardmarketId) || other.cardmarketId == _this.cardmarketId)&&(identical(other.gameChanger, _this.gameChanger) || other.gameChanger == _this.gameChanger)&&(identical(other.imageSmall, _this.imageSmall) || other.imageSmall == _this.imageSmall)&&(identical(other.imageNormal, _this.imageNormal) || other.imageNormal == _this.imageNormal)&&(identical(other.imageArtCrop, _this.imageArtCrop) || other.imageArtCrop == _this.imageArtCrop)&&(identical(other.priceEur, _this.priceEur) || other.priceEur == _this.priceEur)&&(identical(other.priceEurFoil, _this.priceEurFoil) || other.priceEurFoil == _this.priceEurFoil)&&(identical(other.hasNonFoil, _this.hasNonFoil) || other.hasNonFoil == _this.hasNonFoil)&&(identical(other.hasFoil, _this.hasFoil) || other.hasFoil == _this.hasFoil)&&const DeepCollectionEquality().equals(other.legalities, _this.legalities)&&(identical(other.releasedAt, _this.releasedAt) || other.releasedAt == _this.releasedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CardPrint;
  return Object.hashAll([runtimeType,_this.scryfallId,_this.oracleId,_this.oracleName,_this.printedName,_this.setCode,_this.setName,_this.collectorNumber,_this.lang,_this.rarity,const DeepCollectionEquality().hash(_this.colors),const DeepCollectionEquality().hash(_this.colorIdentity),_this.typeLine,_this.manaCost,_this.cmc,_this.cardmarketId,_this.gameChanger,_this.imageSmall,_this.imageNormal,_this.imageArtCrop,_this.priceEur,_this.priceEurFoil,_this.hasNonFoil,_this.hasFoil,const DeepCollectionEquality().hash(_this.legalities),_this.releasedAt]);
}

@override
String toString() {
  final _this = this as CardPrint;
  return 'CardPrint(scryfallId: ${_this.scryfallId}, oracleId: ${_this.oracleId}, oracleName: ${_this.oracleName}, printedName: ${_this.printedName}, setCode: ${_this.setCode}, setName: ${_this.setName}, collectorNumber: ${_this.collectorNumber}, lang: ${_this.lang}, rarity: ${_this.rarity}, colors: ${_this.colors}, colorIdentity: ${_this.colorIdentity}, typeLine: ${_this.typeLine}, manaCost: ${_this.manaCost}, cmc: ${_this.cmc}, cardmarketId: ${_this.cardmarketId}, gameChanger: ${_this.gameChanger}, imageSmall: ${_this.imageSmall}, imageNormal: ${_this.imageNormal}, imageArtCrop: ${_this.imageArtCrop}, priceEur: ${_this.priceEur}, priceEurFoil: ${_this.priceEurFoil}, hasNonFoil: ${_this.hasNonFoil}, hasFoil: ${_this.hasFoil}, legalities: ${_this.legalities}, releasedAt: ${_this.releasedAt})';
}


}

/// @nodoc
abstract mixin class $CardPrintCopyWith<$Res>  {
  factory $CardPrintCopyWith(CardPrint value, $Res Function(CardPrint) _then) = _$CardPrintCopyWithImpl;
@useResult
$Res call({
 String scryfallId, String? oracleId, String oracleName, String? printedName, String setCode, String setName, String collectorNumber, CardLanguage lang, Rarity rarity, List<MtgColor> colors, List<MtgColor> colorIdentity, String? typeLine, String? manaCost, double cmc, int? cardmarketId, bool gameChanger, String? imageSmall, String? imageNormal, String? imageArtCrop, Money? priceEur, Money? priceEurFoil, bool hasNonFoil, bool hasFoil, Map<String, String> legalities, DateTime? releasedAt
});




}
/// @nodoc
class _$CardPrintCopyWithImpl<$Res>
    implements $CardPrintCopyWith<$Res> {
  _$CardPrintCopyWithImpl(this._self, this._then);

  final CardPrint _self;
  final $Res Function(CardPrint) _then;

/// Create a copy of CardPrint
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? scryfallId = null,Object? oracleId = freezed,Object? oracleName = null,Object? printedName = freezed,Object? setCode = null,Object? setName = null,Object? collectorNumber = null,Object? lang = null,Object? rarity = null,Object? colors = null,Object? colorIdentity = null,Object? typeLine = freezed,Object? manaCost = freezed,Object? cmc = null,Object? cardmarketId = freezed,Object? gameChanger = null,Object? imageSmall = freezed,Object? imageNormal = freezed,Object? imageArtCrop = freezed,Object? priceEur = freezed,Object? priceEurFoil = freezed,Object? hasNonFoil = null,Object? hasFoil = null,Object? legalities = null,Object? releasedAt = freezed,}) {
  return _then(CardPrint(
scryfallId: null == scryfallId ? _self.scryfallId : scryfallId // ignore: cast_nullable_to_non_nullable
as String,oracleId: freezed == oracleId ? _self.oracleId : oracleId // ignore: cast_nullable_to_non_nullable
as String?,oracleName: null == oracleName ? _self.oracleName : oracleName // ignore: cast_nullable_to_non_nullable
as String,printedName: freezed == printedName ? _self.printedName : printedName // ignore: cast_nullable_to_non_nullable
as String?,setCode: null == setCode ? _self.setCode : setCode // ignore: cast_nullable_to_non_nullable
as String,setName: null == setName ? _self.setName : setName // ignore: cast_nullable_to_non_nullable
as String,collectorNumber: null == collectorNumber ? _self.collectorNumber : collectorNumber // ignore: cast_nullable_to_non_nullable
as String,lang: null == lang ? _self.lang : lang // ignore: cast_nullable_to_non_nullable
as CardLanguage,rarity: null == rarity ? _self.rarity : rarity // ignore: cast_nullable_to_non_nullable
as Rarity,colors: null == colors ? _self.colors : colors // ignore: cast_nullable_to_non_nullable
as List<MtgColor>,colorIdentity: null == colorIdentity ? _self.colorIdentity : colorIdentity // ignore: cast_nullable_to_non_nullable
as List<MtgColor>,typeLine: freezed == typeLine ? _self.typeLine : typeLine // ignore: cast_nullable_to_non_nullable
as String?,manaCost: freezed == manaCost ? _self.manaCost : manaCost // ignore: cast_nullable_to_non_nullable
as String?,cmc: null == cmc ? _self.cmc : cmc // ignore: cast_nullable_to_non_nullable
as double,cardmarketId: freezed == cardmarketId ? _self.cardmarketId : cardmarketId // ignore: cast_nullable_to_non_nullable
as int?,gameChanger: null == gameChanger ? _self.gameChanger : gameChanger // ignore: cast_nullable_to_non_nullable
as bool,imageSmall: freezed == imageSmall ? _self.imageSmall : imageSmall // ignore: cast_nullable_to_non_nullable
as String?,imageNormal: freezed == imageNormal ? _self.imageNormal : imageNormal // ignore: cast_nullable_to_non_nullable
as String?,imageArtCrop: freezed == imageArtCrop ? _self.imageArtCrop : imageArtCrop // ignore: cast_nullable_to_non_nullable
as String?,priceEur: freezed == priceEur ? _self.priceEur : priceEur // ignore: cast_nullable_to_non_nullable
as Money?,priceEurFoil: freezed == priceEurFoil ? _self.priceEurFoil : priceEurFoil // ignore: cast_nullable_to_non_nullable
as Money?,hasNonFoil: null == hasNonFoil ? _self.hasNonFoil : hasNonFoil // ignore: cast_nullable_to_non_nullable
as bool,hasFoil: null == hasFoil ? _self.hasFoil : hasFoil // ignore: cast_nullable_to_non_nullable
as bool,legalities: null == legalities ? _self.legalities : legalities // ignore: cast_nullable_to_non_nullable
as Map<String, String>,releasedAt: freezed == releasedAt ? _self.releasedAt : releasedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _CardPrint extends CardPrint {
  const _CardPrint({required this.scryfallId, this.oracleId, required this.oracleName, this.printedName, required this.setCode, required this.setName, required this.collectorNumber, this.lang = CardLanguage.en, this.rarity = Rarity.common,  List<MtgColor> colors = const <MtgColor>[],  List<MtgColor> colorIdentity = const <MtgColor>[], this.typeLine, this.manaCost, this.cmc = 0, this.cardmarketId, this.gameChanger = false, this.imageSmall, this.imageNormal, this.imageArtCrop, this.priceEur, this.priceEurFoil, this.hasNonFoil = true, this.hasFoil = false,  Map<String, String> legalities = const <String, String>{}, this.releasedAt}): _colors = colors,_colorIdentity = colorIdentity,_legalities = legalities,super._();
  factory _CardPrint.fromJson(Map<String, dynamic> json) => _$CardPrintFromJson(json);

/// `id` Scryfall della stampa (UUID). Chiave primaria ovunque.
@override final  String scryfallId;
/// `oracle_id` Scryfall: uguale per tutte le stampe della stessa carta.
@override final  String? oracleId;
/// Nome oracle in inglese (`name`). Si usa per il matching dei mazzi.
@override final  String oracleName;
/// Nome stampato nella lingua della stampa (`printed_name`), se diverso.
@override final  String? printedName;
/// Codice set Scryfall in minuscolo (`wot`).
@override final  String setCode;
/// Nome del set (`Enchanting Tales`).
@override final  String setName;
/// Collector number come stringa (`23`, `23★`, `123a`).
@override final  String collectorNumber;
@override@JsonKey() final  CardLanguage lang;
@override@JsonKey() final  Rarity rarity;
 final  List<MtgColor> _colors;
@override@JsonKey() List<MtgColor> get colors {
  if (_colors is EqualUnmodifiableListView) return _colors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_colors);
}

 final  List<MtgColor> _colorIdentity;
@override@JsonKey() List<MtgColor> get colorIdentity {
  if (_colorIdentity is EqualUnmodifiableListView) return _colorIdentity;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_colorIdentity);
}

@override final  String? typeLine;
@override final  String? manaCost;
/// Mana value (Scryfall `cmc`). Non è un importo: il double è ammesso.
@override@JsonKey() final  double cmc;
/// `cardmarket_id` Scryfall (idProduct di Cardmarket).
@override final  int? cardmarketId;
/// `game_changer` Scryfall, per il bracket Commander.
@override@JsonKey() final  bool gameChanger;
@override final  String? imageSmall;
@override final  String? imageNormal;
@override final  String? imageArtCrop;
/// `prices.eur` (trend Cardmarket) al momento del fetch.
@override final  Money? priceEur;
/// `prices.eur_foil`.
@override final  Money? priceEurFoil;
@override@JsonKey() final  bool hasNonFoil;
@override@JsonKey() final  bool hasFoil;
/// `legalities` Scryfall: formato → `legal` / `not_legal` / `banned` / `restricted`.
 final  Map<String, String> _legalities;
/// `legalities` Scryfall: formato → `legal` / `not_legal` / `banned` / `restricted`.
@override@JsonKey() Map<String, String> get legalities {
  if (_legalities is EqualUnmodifiableMapView) return _legalities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_legalities);
}

@override final  DateTime? releasedAt;

/// Create a copy of CardPrint
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CardPrintCopyWith<_CardPrint> get copyWith => __$CardPrintCopyWithImpl<_CardPrint>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CardPrintToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CardPrint&&(identical(other.scryfallId, scryfallId) || other.scryfallId == scryfallId)&&(identical(other.oracleId, oracleId) || other.oracleId == oracleId)&&(identical(other.oracleName, oracleName) || other.oracleName == oracleName)&&(identical(other.printedName, printedName) || other.printedName == printedName)&&(identical(other.setCode, setCode) || other.setCode == setCode)&&(identical(other.setName, setName) || other.setName == setName)&&(identical(other.collectorNumber, collectorNumber) || other.collectorNumber == collectorNumber)&&(identical(other.lang, lang) || other.lang == lang)&&(identical(other.rarity, rarity) || other.rarity == rarity)&&const DeepCollectionEquality().equals(other.colors, _colors)&&const DeepCollectionEquality().equals(other.colorIdentity, _colorIdentity)&&(identical(other.typeLine, typeLine) || other.typeLine == typeLine)&&(identical(other.manaCost, manaCost) || other.manaCost == manaCost)&&(identical(other.cmc, cmc) || other.cmc == cmc)&&(identical(other.cardmarketId, cardmarketId) || other.cardmarketId == cardmarketId)&&(identical(other.gameChanger, gameChanger) || other.gameChanger == gameChanger)&&(identical(other.imageSmall, imageSmall) || other.imageSmall == imageSmall)&&(identical(other.imageNormal, imageNormal) || other.imageNormal == imageNormal)&&(identical(other.imageArtCrop, imageArtCrop) || other.imageArtCrop == imageArtCrop)&&(identical(other.priceEur, priceEur) || other.priceEur == priceEur)&&(identical(other.priceEurFoil, priceEurFoil) || other.priceEurFoil == priceEurFoil)&&(identical(other.hasNonFoil, hasNonFoil) || other.hasNonFoil == hasNonFoil)&&(identical(other.hasFoil, hasFoil) || other.hasFoil == hasFoil)&&const DeepCollectionEquality().equals(other.legalities, _legalities)&&(identical(other.releasedAt, releasedAt) || other.releasedAt == releasedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,scryfallId,oracleId,oracleName,printedName,setCode,setName,collectorNumber,lang,rarity,const DeepCollectionEquality().hash(_colors),const DeepCollectionEquality().hash(_colorIdentity),typeLine,manaCost,cmc,cardmarketId,gameChanger,imageSmall,imageNormal,imageArtCrop,priceEur,priceEurFoil,hasNonFoil,hasFoil,const DeepCollectionEquality().hash(_legalities),releasedAt]);
}

@override
String toString() {
    return 'CardPrint(scryfallId: $scryfallId, oracleId: $oracleId, oracleName: $oracleName, printedName: $printedName, setCode: $setCode, setName: $setName, collectorNumber: $collectorNumber, lang: $lang, rarity: $rarity, colors: $colors, colorIdentity: $colorIdentity, typeLine: $typeLine, manaCost: $manaCost, cmc: $cmc, cardmarketId: $cardmarketId, gameChanger: $gameChanger, imageSmall: $imageSmall, imageNormal: $imageNormal, imageArtCrop: $imageArtCrop, priceEur: $priceEur, priceEurFoil: $priceEurFoil, hasNonFoil: $hasNonFoil, hasFoil: $hasFoil, legalities: $legalities, releasedAt: $releasedAt)';
}


}

/// @nodoc
abstract mixin class _$CardPrintCopyWith<$Res> implements $CardPrintCopyWith<$Res> {
  factory _$CardPrintCopyWith(_CardPrint value, $Res Function(_CardPrint) _then) = __$CardPrintCopyWithImpl;
@override @useResult
$Res call({
 String scryfallId, String? oracleId, String oracleName, String? printedName, String setCode, String setName, String collectorNumber, CardLanguage lang, Rarity rarity, List<MtgColor> colors, List<MtgColor> colorIdentity, String? typeLine, String? manaCost, double cmc, int? cardmarketId, bool gameChanger, String? imageSmall, String? imageNormal, String? imageArtCrop, Money? priceEur, Money? priceEurFoil, bool hasNonFoil, bool hasFoil, Map<String, String> legalities, DateTime? releasedAt
});




}
/// @nodoc
class __$CardPrintCopyWithImpl<$Res>
    implements _$CardPrintCopyWith<$Res> {
  __$CardPrintCopyWithImpl(this._self, this._then);

  final _CardPrint _self;
  final $Res Function(_CardPrint) _then;

/// Create a copy of CardPrint
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? scryfallId = null,Object? oracleId = freezed,Object? oracleName = null,Object? printedName = freezed,Object? setCode = null,Object? setName = null,Object? collectorNumber = null,Object? lang = null,Object? rarity = null,Object? colors = null,Object? colorIdentity = null,Object? typeLine = freezed,Object? manaCost = freezed,Object? cmc = null,Object? cardmarketId = freezed,Object? gameChanger = null,Object? imageSmall = freezed,Object? imageNormal = freezed,Object? imageArtCrop = freezed,Object? priceEur = freezed,Object? priceEurFoil = freezed,Object? hasNonFoil = null,Object? hasFoil = null,Object? legalities = null,Object? releasedAt = freezed,}) {
  return _then(_CardPrint(
scryfallId: null == scryfallId ? _self.scryfallId : scryfallId // ignore: cast_nullable_to_non_nullable
as String,oracleId: freezed == oracleId ? _self.oracleId : oracleId // ignore: cast_nullable_to_non_nullable
as String?,oracleName: null == oracleName ? _self.oracleName : oracleName // ignore: cast_nullable_to_non_nullable
as String,printedName: freezed == printedName ? _self.printedName : printedName // ignore: cast_nullable_to_non_nullable
as String?,setCode: null == setCode ? _self.setCode : setCode // ignore: cast_nullable_to_non_nullable
as String,setName: null == setName ? _self.setName : setName // ignore: cast_nullable_to_non_nullable
as String,collectorNumber: null == collectorNumber ? _self.collectorNumber : collectorNumber // ignore: cast_nullable_to_non_nullable
as String,lang: null == lang ? _self.lang : lang // ignore: cast_nullable_to_non_nullable
as CardLanguage,rarity: null == rarity ? _self.rarity : rarity // ignore: cast_nullable_to_non_nullable
as Rarity,colors: null == colors ? _self._colors : colors // ignore: cast_nullable_to_non_nullable
as List<MtgColor>,colorIdentity: null == colorIdentity ? _self._colorIdentity : colorIdentity // ignore: cast_nullable_to_non_nullable
as List<MtgColor>,typeLine: freezed == typeLine ? _self.typeLine : typeLine // ignore: cast_nullable_to_non_nullable
as String?,manaCost: freezed == manaCost ? _self.manaCost : manaCost // ignore: cast_nullable_to_non_nullable
as String?,cmc: null == cmc ? _self.cmc : cmc // ignore: cast_nullable_to_non_nullable
as double,cardmarketId: freezed == cardmarketId ? _self.cardmarketId : cardmarketId // ignore: cast_nullable_to_non_nullable
as int?,gameChanger: null == gameChanger ? _self.gameChanger : gameChanger // ignore: cast_nullable_to_non_nullable
as bool,imageSmall: freezed == imageSmall ? _self.imageSmall : imageSmall // ignore: cast_nullable_to_non_nullable
as String?,imageNormal: freezed == imageNormal ? _self.imageNormal : imageNormal // ignore: cast_nullable_to_non_nullable
as String?,imageArtCrop: freezed == imageArtCrop ? _self.imageArtCrop : imageArtCrop // ignore: cast_nullable_to_non_nullable
as String?,priceEur: freezed == priceEur ? _self.priceEur : priceEur // ignore: cast_nullable_to_non_nullable
as Money?,priceEurFoil: freezed == priceEurFoil ? _self.priceEurFoil : priceEurFoil // ignore: cast_nullable_to_non_nullable
as Money?,hasNonFoil: null == hasNonFoil ? _self.hasNonFoil : hasNonFoil // ignore: cast_nullable_to_non_nullable
as bool,hasFoil: null == hasFoil ? _self.hasFoil : hasFoil // ignore: cast_nullable_to_non_nullable
as bool,legalities: null == legalities ? _self._legalities : legalities // ignore: cast_nullable_to_non_nullable
as Map<String, String>,releasedAt: freezed == releasedAt ? _self.releasedAt : releasedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$MtgSet {

 String get code; String get name; DateTime? get releasedAt; String? get iconSvgUri; int get cardCount;
/// Create a copy of MtgSet
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MtgSetCopyWith<MtgSet> get copyWith => _$MtgSetCopyWithImpl<MtgSet>(this as MtgSet, _$identity);

  /// Serializes this MtgSet to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MtgSet;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MtgSet&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.releasedAt, _this.releasedAt) || other.releasedAt == _this.releasedAt)&&(identical(other.iconSvgUri, _this.iconSvgUri) || other.iconSvgUri == _this.iconSvgUri)&&(identical(other.cardCount, _this.cardCount) || other.cardCount == _this.cardCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MtgSet;
  return Object.hash(runtimeType,_this.code,_this.name,_this.releasedAt,_this.iconSvgUri,_this.cardCount);
}

@override
String toString() {
  final _this = this as MtgSet;
  return 'MtgSet(code: ${_this.code}, name: ${_this.name}, releasedAt: ${_this.releasedAt}, iconSvgUri: ${_this.iconSvgUri}, cardCount: ${_this.cardCount})';
}


}

/// @nodoc
abstract mixin class $MtgSetCopyWith<$Res>  {
  factory $MtgSetCopyWith(MtgSet value, $Res Function(MtgSet) _then) = _$MtgSetCopyWithImpl;
@useResult
$Res call({
 String code, String name, DateTime? releasedAt, String? iconSvgUri, int cardCount
});




}
/// @nodoc
class _$MtgSetCopyWithImpl<$Res>
    implements $MtgSetCopyWith<$Res> {
  _$MtgSetCopyWithImpl(this._self, this._then);

  final MtgSet _self;
  final $Res Function(MtgSet) _then;

/// Create a copy of MtgSet
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? name = null,Object? releasedAt = freezed,Object? iconSvgUri = freezed,Object? cardCount = null,}) {
  return _then(MtgSet(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,releasedAt: freezed == releasedAt ? _self.releasedAt : releasedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,iconSvgUri: freezed == iconSvgUri ? _self.iconSvgUri : iconSvgUri // ignore: cast_nullable_to_non_nullable
as String?,cardCount: null == cardCount ? _self.cardCount : cardCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _MtgSet implements MtgSet {
  const _MtgSet({required this.code, required this.name, this.releasedAt, this.iconSvgUri, this.cardCount = 0});
  factory _MtgSet.fromJson(Map<String, dynamic> json) => _$MtgSetFromJson(json);

@override final  String code;
@override final  String name;
@override final  DateTime? releasedAt;
@override final  String? iconSvgUri;
@override@JsonKey() final  int cardCount;

/// Create a copy of MtgSet
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MtgSetCopyWith<_MtgSet> get copyWith => __$MtgSetCopyWithImpl<_MtgSet>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MtgSetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MtgSet&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name)&&(identical(other.releasedAt, releasedAt) || other.releasedAt == releasedAt)&&(identical(other.iconSvgUri, iconSvgUri) || other.iconSvgUri == iconSvgUri)&&(identical(other.cardCount, cardCount) || other.cardCount == cardCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,code,name,releasedAt,iconSvgUri,cardCount);
}

@override
String toString() {
    return 'MtgSet(code: $code, name: $name, releasedAt: $releasedAt, iconSvgUri: $iconSvgUri, cardCount: $cardCount)';
}


}

/// @nodoc
abstract mixin class _$MtgSetCopyWith<$Res> implements $MtgSetCopyWith<$Res> {
  factory _$MtgSetCopyWith(_MtgSet value, $Res Function(_MtgSet) _then) = __$MtgSetCopyWithImpl;
@override @useResult
$Res call({
 String code, String name, DateTime? releasedAt, String? iconSvgUri, int cardCount
});




}
/// @nodoc
class __$MtgSetCopyWithImpl<$Res>
    implements _$MtgSetCopyWith<$Res> {
  __$MtgSetCopyWithImpl(this._self, this._then);

  final _MtgSet _self;
  final $Res Function(_MtgSet) _then;

/// Create a copy of MtgSet
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? name = null,Object? releasedAt = freezed,Object? iconSvgUri = freezed,Object? cardCount = null,}) {
  return _then(_MtgSet(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,releasedAt: freezed == releasedAt ? _self.releasedAt : releasedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,iconSvgUri: freezed == iconSvgUri ? _self.iconSvgUri : iconSvgUri // ignore: cast_nullable_to_non_nullable
as String?,cardCount: null == cardCount ? _self.cardCount : cardCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
