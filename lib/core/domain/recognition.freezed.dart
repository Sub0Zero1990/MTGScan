// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recognition.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OcrReading {

 String? get title; String? get setCode; String? get collectorNumber; CardLanguage? get language; bool get foilHint; String get rawText;
/// Create a copy of OcrReading
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OcrReadingCopyWith<OcrReading> get copyWith => _$OcrReadingCopyWithImpl<OcrReading>(this as OcrReading, _$identity);

  /// Serializes this OcrReading to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OcrReading;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OcrReading&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.setCode, _this.setCode) || other.setCode == _this.setCode)&&(identical(other.collectorNumber, _this.collectorNumber) || other.collectorNumber == _this.collectorNumber)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.foilHint, _this.foilHint) || other.foilHint == _this.foilHint)&&(identical(other.rawText, _this.rawText) || other.rawText == _this.rawText));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OcrReading;
  return Object.hash(runtimeType,_this.title,_this.setCode,_this.collectorNumber,_this.language,_this.foilHint,_this.rawText);
}

@override
String toString() {
  final _this = this as OcrReading;
  return 'OcrReading(title: ${_this.title}, setCode: ${_this.setCode}, collectorNumber: ${_this.collectorNumber}, language: ${_this.language}, foilHint: ${_this.foilHint}, rawText: ${_this.rawText})';
}


}

/// @nodoc
abstract mixin class $OcrReadingCopyWith<$Res>  {
  factory $OcrReadingCopyWith(OcrReading value, $Res Function(OcrReading) _then) = _$OcrReadingCopyWithImpl;
@useResult
$Res call({
 String? title, String? setCode, String? collectorNumber, CardLanguage? language, bool foilHint, String rawText
});




}
/// @nodoc
class _$OcrReadingCopyWithImpl<$Res>
    implements $OcrReadingCopyWith<$Res> {
  _$OcrReadingCopyWithImpl(this._self, this._then);

  final OcrReading _self;
  final $Res Function(OcrReading) _then;

/// Create a copy of OcrReading
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = freezed,Object? setCode = freezed,Object? collectorNumber = freezed,Object? language = freezed,Object? foilHint = null,Object? rawText = null,}) {
  return _then(OcrReading(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,setCode: freezed == setCode ? _self.setCode : setCode // ignore: cast_nullable_to_non_nullable
as String?,collectorNumber: freezed == collectorNumber ? _self.collectorNumber : collectorNumber // ignore: cast_nullable_to_non_nullable
as String?,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as CardLanguage?,foilHint: null == foilHint ? _self.foilHint : foilHint // ignore: cast_nullable_to_non_nullable
as bool,rawText: null == rawText ? _self.rawText : rawText // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _OcrReading implements OcrReading {
  const _OcrReading({this.title, this.setCode, this.collectorNumber, this.language, this.foilHint = false, this.rawText = ''});
  factory _OcrReading.fromJson(Map<String, dynamic> json) => _$OcrReadingFromJson(json);

@override final  String? title;
@override final  String? setCode;
@override final  String? collectorNumber;
@override final  CardLanguage? language;
@override@JsonKey() final  bool foilHint;
@override@JsonKey() final  String rawText;

/// Create a copy of OcrReading
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OcrReadingCopyWith<_OcrReading> get copyWith => __$OcrReadingCopyWithImpl<_OcrReading>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OcrReadingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OcrReading&&(identical(other.title, title) || other.title == title)&&(identical(other.setCode, setCode) || other.setCode == setCode)&&(identical(other.collectorNumber, collectorNumber) || other.collectorNumber == collectorNumber)&&(identical(other.language, language) || other.language == language)&&(identical(other.foilHint, foilHint) || other.foilHint == foilHint)&&(identical(other.rawText, rawText) || other.rawText == rawText));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,title,setCode,collectorNumber,language,foilHint,rawText);
}

@override
String toString() {
    return 'OcrReading(title: $title, setCode: $setCode, collectorNumber: $collectorNumber, language: $language, foilHint: $foilHint, rawText: $rawText)';
}


}

/// @nodoc
abstract mixin class _$OcrReadingCopyWith<$Res> implements $OcrReadingCopyWith<$Res> {
  factory _$OcrReadingCopyWith(_OcrReading value, $Res Function(_OcrReading) _then) = __$OcrReadingCopyWithImpl;
@override @useResult
$Res call({
 String? title, String? setCode, String? collectorNumber, CardLanguage? language, bool foilHint, String rawText
});




}
/// @nodoc
class __$OcrReadingCopyWithImpl<$Res>
    implements _$OcrReadingCopyWith<$Res> {
  __$OcrReadingCopyWithImpl(this._self, this._then);

  final _OcrReading _self;
  final $Res Function(_OcrReading) _then;

/// Create a copy of OcrReading
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = freezed,Object? setCode = freezed,Object? collectorNumber = freezed,Object? language = freezed,Object? foilHint = null,Object? rawText = null,}) {
  return _then(_OcrReading(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,setCode: freezed == setCode ? _self.setCode : setCode // ignore: cast_nullable_to_non_nullable
as String?,collectorNumber: freezed == collectorNumber ? _self.collectorNumber : collectorNumber // ignore: cast_nullable_to_non_nullable
as String?,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as CardLanguage?,foilHint: null == foilHint ? _self.foilHint : foilHint // ignore: cast_nullable_to_non_nullable
as bool,rawText: null == rawText ? _self.rawText : rawText // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$RecognizedCard {

 OcrReading get reading;/// Stampa migliore (prima candidata), `null` se non risolta.
 CardPrint? get best;/// Stampe candidate (chip "WOT · 25", "J22 · 82"…).
 List<CardPrint> get candidates;/// 0..1
 double get confidence; DateTime get recognizedAt;
/// Create a copy of RecognizedCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecognizedCardCopyWith<RecognizedCard> get copyWith => _$RecognizedCardCopyWithImpl<RecognizedCard>(this as RecognizedCard, _$identity);

  /// Serializes this RecognizedCard to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RecognizedCard;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecognizedCard&&(identical(other.reading, _this.reading) || other.reading == _this.reading)&&(identical(other.best, _this.best) || other.best == _this.best)&&const DeepCollectionEquality().equals(other.candidates, _this.candidates)&&(identical(other.confidence, _this.confidence) || other.confidence == _this.confidence)&&(identical(other.recognizedAt, _this.recognizedAt) || other.recognizedAt == _this.recognizedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RecognizedCard;
  return Object.hash(runtimeType,_this.reading,_this.best,const DeepCollectionEquality().hash(_this.candidates),_this.confidence,_this.recognizedAt);
}

@override
String toString() {
  final _this = this as RecognizedCard;
  return 'RecognizedCard(reading: ${_this.reading}, best: ${_this.best}, candidates: ${_this.candidates}, confidence: ${_this.confidence}, recognizedAt: ${_this.recognizedAt})';
}


}

/// @nodoc
abstract mixin class $RecognizedCardCopyWith<$Res>  {
  factory $RecognizedCardCopyWith(RecognizedCard value, $Res Function(RecognizedCard) _then) = _$RecognizedCardCopyWithImpl;
@useResult
$Res call({
 OcrReading reading, CardPrint? best, List<CardPrint> candidates, double confidence, DateTime recognizedAt
});


$OcrReadingCopyWith<$Res> get reading;$CardPrintCopyWith<$Res>? get best;

}
/// @nodoc
class _$RecognizedCardCopyWithImpl<$Res>
    implements $RecognizedCardCopyWith<$Res> {
  _$RecognizedCardCopyWithImpl(this._self, this._then);

  final RecognizedCard _self;
  final $Res Function(RecognizedCard) _then;

/// Create a copy of RecognizedCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reading = null,Object? best = freezed,Object? candidates = null,Object? confidence = null,Object? recognizedAt = null,}) {
  return _then(RecognizedCard(
reading: null == reading ? _self.reading : reading // ignore: cast_nullable_to_non_nullable
as OcrReading,best: freezed == best ? _self.best : best // ignore: cast_nullable_to_non_nullable
as CardPrint?,candidates: null == candidates ? _self.candidates : candidates // ignore: cast_nullable_to_non_nullable
as List<CardPrint>,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double,recognizedAt: null == recognizedAt ? _self.recognizedAt : recognizedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of RecognizedCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OcrReadingCopyWith<$Res> get reading {
  
  return $OcrReadingCopyWith<$Res>(_self.reading, (value) {
    return _then(_self.copyWith(reading: value));
  });
}/// Create a copy of RecognizedCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CardPrintCopyWith<$Res>? get best {
    if (_self.best == null) {
    return null;
  }

  return $CardPrintCopyWith<$Res>(_self.best!, (value) {
    return _then(_self.copyWith(best: value));
  });
}
}



/// @nodoc
@JsonSerializable()

class _RecognizedCard implements RecognizedCard {
  const _RecognizedCard({required this.reading, this.best,  List<CardPrint> candidates = const <CardPrint>[], this.confidence = 0, required this.recognizedAt}): _candidates = candidates;
  factory _RecognizedCard.fromJson(Map<String, dynamic> json) => _$RecognizedCardFromJson(json);

@override final  OcrReading reading;
/// Stampa migliore (prima candidata), `null` se non risolta.
@override final  CardPrint? best;
/// Stampe candidate (chip "WOT · 25", "J22 · 82"…).
 final  List<CardPrint> _candidates;
/// Stampe candidate (chip "WOT · 25", "J22 · 82"…).
@override@JsonKey() List<CardPrint> get candidates {
  if (_candidates is EqualUnmodifiableListView) return _candidates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_candidates);
}

/// 0..1
@override@JsonKey() final  double confidence;
@override final  DateTime recognizedAt;

/// Create a copy of RecognizedCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecognizedCardCopyWith<_RecognizedCard> get copyWith => __$RecognizedCardCopyWithImpl<_RecognizedCard>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecognizedCardToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecognizedCard&&(identical(other.reading, reading) || other.reading == reading)&&(identical(other.best, best) || other.best == best)&&const DeepCollectionEquality().equals(other.candidates, _candidates)&&(identical(other.confidence, confidence) || other.confidence == confidence)&&(identical(other.recognizedAt, recognizedAt) || other.recognizedAt == recognizedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,reading,best,const DeepCollectionEquality().hash(_candidates),confidence,recognizedAt);
}

@override
String toString() {
    return 'RecognizedCard(reading: $reading, best: $best, candidates: $candidates, confidence: $confidence, recognizedAt: $recognizedAt)';
}


}

/// @nodoc
abstract mixin class _$RecognizedCardCopyWith<$Res> implements $RecognizedCardCopyWith<$Res> {
  factory _$RecognizedCardCopyWith(_RecognizedCard value, $Res Function(_RecognizedCard) _then) = __$RecognizedCardCopyWithImpl;
@override @useResult
$Res call({
 OcrReading reading, CardPrint? best, List<CardPrint> candidates, double confidence, DateTime recognizedAt
});


@override $OcrReadingCopyWith<$Res> get reading;@override $CardPrintCopyWith<$Res>? get best;

}
/// @nodoc
class __$RecognizedCardCopyWithImpl<$Res>
    implements _$RecognizedCardCopyWith<$Res> {
  __$RecognizedCardCopyWithImpl(this._self, this._then);

  final _RecognizedCard _self;
  final $Res Function(_RecognizedCard) _then;

/// Create a copy of RecognizedCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reading = null,Object? best = freezed,Object? candidates = null,Object? confidence = null,Object? recognizedAt = null,}) {
  return _then(_RecognizedCard(
reading: null == reading ? _self.reading : reading // ignore: cast_nullable_to_non_nullable
as OcrReading,best: freezed == best ? _self.best : best // ignore: cast_nullable_to_non_nullable
as CardPrint?,candidates: null == candidates ? _self._candidates : candidates // ignore: cast_nullable_to_non_nullable
as List<CardPrint>,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double,recognizedAt: null == recognizedAt ? _self.recognizedAt : recognizedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of RecognizedCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OcrReadingCopyWith<$Res> get reading {
  
  return $OcrReadingCopyWith<$Res>(_self.reading, (value) {
    return _then(_self.copyWith(reading: value));
  });
}/// Create a copy of RecognizedCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CardPrintCopyWith<$Res>? get best {
    if (_self.best == null) {
    return null;
  }

  return $CardPrintCopyWith<$Res>(_self.best!, (value) {
    return _then(_self.copyWith(best: value));
  });
}
}

// dart format on
