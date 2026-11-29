// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ai.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AiModelInfo {

 String get id; String get name; int? get contextLength; bool get recommended;
/// Create a copy of AiModelInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiModelInfoCopyWith<AiModelInfo> get copyWith => _$AiModelInfoCopyWithImpl<AiModelInfo>(this as AiModelInfo, _$identity);

  /// Serializes this AiModelInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AiModelInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiModelInfo&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.contextLength, _this.contextLength) || other.contextLength == _this.contextLength)&&(identical(other.recommended, _this.recommended) || other.recommended == _this.recommended));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AiModelInfo;
  return Object.hash(runtimeType,_this.id,_this.name,_this.contextLength,_this.recommended);
}

@override
String toString() {
  final _this = this as AiModelInfo;
  return 'AiModelInfo(id: ${_this.id}, name: ${_this.name}, contextLength: ${_this.contextLength}, recommended: ${_this.recommended})';
}


}

/// @nodoc
abstract mixin class $AiModelInfoCopyWith<$Res>  {
  factory $AiModelInfoCopyWith(AiModelInfo value, $Res Function(AiModelInfo) _then) = _$AiModelInfoCopyWithImpl;
@useResult
$Res call({
 String id, String name, int? contextLength, bool recommended
});




}
/// @nodoc
class _$AiModelInfoCopyWithImpl<$Res>
    implements $AiModelInfoCopyWith<$Res> {
  _$AiModelInfoCopyWithImpl(this._self, this._then);

  final AiModelInfo _self;
  final $Res Function(AiModelInfo) _then;

/// Create a copy of AiModelInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? contextLength = freezed,Object? recommended = null,}) {
  return _then(AiModelInfo(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,contextLength: freezed == contextLength ? _self.contextLength : contextLength // ignore: cast_nullable_to_non_nullable
as int?,recommended: null == recommended ? _self.recommended : recommended // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _AiModelInfo implements AiModelInfo {
  const _AiModelInfo({required this.id, required this.name, this.contextLength, this.recommended = false});
  factory _AiModelInfo.fromJson(Map<String, dynamic> json) => _$AiModelInfoFromJson(json);

@override final  String id;
@override final  String name;
@override final  int? contextLength;
@override@JsonKey() final  bool recommended;

/// Create a copy of AiModelInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AiModelInfoCopyWith<_AiModelInfo> get copyWith => __$AiModelInfoCopyWithImpl<_AiModelInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AiModelInfoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AiModelInfo&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.contextLength, contextLength) || other.contextLength == contextLength)&&(identical(other.recommended, recommended) || other.recommended == recommended));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,contextLength,recommended);
}

@override
String toString() {
    return 'AiModelInfo(id: $id, name: $name, contextLength: $contextLength, recommended: $recommended)';
}


}

/// @nodoc
abstract mixin class _$AiModelInfoCopyWith<$Res> implements $AiModelInfoCopyWith<$Res> {
  factory _$AiModelInfoCopyWith(_AiModelInfo value, $Res Function(_AiModelInfo) _then) = __$AiModelInfoCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, int? contextLength, bool recommended
});




}
/// @nodoc
class __$AiModelInfoCopyWithImpl<$Res>
    implements _$AiModelInfoCopyWith<$Res> {
  __$AiModelInfoCopyWithImpl(this._self, this._then);

  final _AiModelInfo _self;
  final $Res Function(_AiModelInfo) _then;

/// Create a copy of AiModelInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? contextLength = freezed,Object? recommended = null,}) {
  return _then(_AiModelInfo(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,contextLength: freezed == contextLength ? _self.contextLength : contextLength // ignore: cast_nullable_to_non_nullable
as int?,recommended: null == recommended ? _self.recommended : recommended // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$AiConnectionStatus {

 bool get connected;/// Modello scelto; `null` = "Consigliato".
 String? get modelId;
/// Create a copy of AiConnectionStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiConnectionStatusCopyWith<AiConnectionStatus> get copyWith => _$AiConnectionStatusCopyWithImpl<AiConnectionStatus>(this as AiConnectionStatus, _$identity);

  /// Serializes this AiConnectionStatus to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AiConnectionStatus;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiConnectionStatus&&(identical(other.connected, _this.connected) || other.connected == _this.connected)&&(identical(other.modelId, _this.modelId) || other.modelId == _this.modelId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AiConnectionStatus;
  return Object.hash(runtimeType,_this.connected,_this.modelId);
}

@override
String toString() {
  final _this = this as AiConnectionStatus;
  return 'AiConnectionStatus(connected: ${_this.connected}, modelId: ${_this.modelId})';
}


}

/// @nodoc
abstract mixin class $AiConnectionStatusCopyWith<$Res>  {
  factory $AiConnectionStatusCopyWith(AiConnectionStatus value, $Res Function(AiConnectionStatus) _then) = _$AiConnectionStatusCopyWithImpl;
@useResult
$Res call({
 bool connected, String? modelId
});




}
/// @nodoc
class _$AiConnectionStatusCopyWithImpl<$Res>
    implements $AiConnectionStatusCopyWith<$Res> {
  _$AiConnectionStatusCopyWithImpl(this._self, this._then);

  final AiConnectionStatus _self;
  final $Res Function(AiConnectionStatus) _then;

/// Create a copy of AiConnectionStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? connected = null,Object? modelId = freezed,}) {
  return _then(AiConnectionStatus(
connected: null == connected ? _self.connected : connected // ignore: cast_nullable_to_non_nullable
as bool,modelId: freezed == modelId ? _self.modelId : modelId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _AiConnectionStatus implements AiConnectionStatus {
  const _AiConnectionStatus({this.connected = false, this.modelId});
  factory _AiConnectionStatus.fromJson(Map<String, dynamic> json) => _$AiConnectionStatusFromJson(json);

@override@JsonKey() final  bool connected;
/// Modello scelto; `null` = "Consigliato".
@override final  String? modelId;

/// Create a copy of AiConnectionStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AiConnectionStatusCopyWith<_AiConnectionStatus> get copyWith => __$AiConnectionStatusCopyWithImpl<_AiConnectionStatus>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AiConnectionStatusToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AiConnectionStatus&&(identical(other.connected, connected) || other.connected == connected)&&(identical(other.modelId, modelId) || other.modelId == modelId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,connected,modelId);
}

@override
String toString() {
    return 'AiConnectionStatus(connected: $connected, modelId: $modelId)';
}


}

/// @nodoc
abstract mixin class _$AiConnectionStatusCopyWith<$Res> implements $AiConnectionStatusCopyWith<$Res> {
  factory _$AiConnectionStatusCopyWith(_AiConnectionStatus value, $Res Function(_AiConnectionStatus) _then) = __$AiConnectionStatusCopyWithImpl;
@override @useResult
$Res call({
 bool connected, String? modelId
});




}
/// @nodoc
class __$AiConnectionStatusCopyWithImpl<$Res>
    implements _$AiConnectionStatusCopyWith<$Res> {
  __$AiConnectionStatusCopyWithImpl(this._self, this._then);

  final _AiConnectionStatus _self;
  final $Res Function(_AiConnectionStatus) _then;

/// Create a copy of AiConnectionStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? connected = null,Object? modelId = freezed,}) {
  return _then(_AiConnectionStatus(
connected: null == connected ? _self.connected : connected // ignore: cast_nullable_to_non_nullable
as bool,modelId: freezed == modelId ? _self.modelId : modelId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$DeckIdeaRequest {

 DeckFormat get format;/// Filtro "Fino a 30 €" sul costo per completare.
 Money? get maxCostToComplete;/// Testo libero dell'utente ("draghi sotto i 20 €").
 String? get prompt; int get count;
/// Create a copy of DeckIdeaRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeckIdeaRequestCopyWith<DeckIdeaRequest> get copyWith => _$DeckIdeaRequestCopyWithImpl<DeckIdeaRequest>(this as DeckIdeaRequest, _$identity);

  /// Serializes this DeckIdeaRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DeckIdeaRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeckIdeaRequest&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.maxCostToComplete, _this.maxCostToComplete) || other.maxCostToComplete == _this.maxCostToComplete)&&(identical(other.prompt, _this.prompt) || other.prompt == _this.prompt)&&(identical(other.count, _this.count) || other.count == _this.count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DeckIdeaRequest;
  return Object.hash(runtimeType,_this.format,_this.maxCostToComplete,_this.prompt,_this.count);
}

@override
String toString() {
  final _this = this as DeckIdeaRequest;
  return 'DeckIdeaRequest(format: ${_this.format}, maxCostToComplete: ${_this.maxCostToComplete}, prompt: ${_this.prompt}, count: ${_this.count})';
}


}

/// @nodoc
abstract mixin class $DeckIdeaRequestCopyWith<$Res>  {
  factory $DeckIdeaRequestCopyWith(DeckIdeaRequest value, $Res Function(DeckIdeaRequest) _then) = _$DeckIdeaRequestCopyWithImpl;
@useResult
$Res call({
 DeckFormat format, Money? maxCostToComplete, String? prompt, int count
});




}
/// @nodoc
class _$DeckIdeaRequestCopyWithImpl<$Res>
    implements $DeckIdeaRequestCopyWith<$Res> {
  _$DeckIdeaRequestCopyWithImpl(this._self, this._then);

  final DeckIdeaRequest _self;
  final $Res Function(DeckIdeaRequest) _then;

/// Create a copy of DeckIdeaRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? format = null,Object? maxCostToComplete = freezed,Object? prompt = freezed,Object? count = null,}) {
  return _then(DeckIdeaRequest(
format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as DeckFormat,maxCostToComplete: freezed == maxCostToComplete ? _self.maxCostToComplete : maxCostToComplete // ignore: cast_nullable_to_non_nullable
as Money?,prompt: freezed == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as String?,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _DeckIdeaRequest implements DeckIdeaRequest {
  const _DeckIdeaRequest({this.format = DeckFormat.commander, this.maxCostToComplete, this.prompt, this.count = 3});
  factory _DeckIdeaRequest.fromJson(Map<String, dynamic> json) => _$DeckIdeaRequestFromJson(json);

@override@JsonKey() final  DeckFormat format;
/// Filtro "Fino a 30 €" sul costo per completare.
@override final  Money? maxCostToComplete;
/// Testo libero dell'utente ("draghi sotto i 20 €").
@override final  String? prompt;
@override@JsonKey() final  int count;

/// Create a copy of DeckIdeaRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeckIdeaRequestCopyWith<_DeckIdeaRequest> get copyWith => __$DeckIdeaRequestCopyWithImpl<_DeckIdeaRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeckIdeaRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeckIdeaRequest&&(identical(other.format, format) || other.format == format)&&(identical(other.maxCostToComplete, maxCostToComplete) || other.maxCostToComplete == maxCostToComplete)&&(identical(other.prompt, prompt) || other.prompt == prompt)&&(identical(other.count, count) || other.count == count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,format,maxCostToComplete,prompt,count);
}

@override
String toString() {
    return 'DeckIdeaRequest(format: $format, maxCostToComplete: $maxCostToComplete, prompt: $prompt, count: $count)';
}


}

/// @nodoc
abstract mixin class _$DeckIdeaRequestCopyWith<$Res> implements $DeckIdeaRequestCopyWith<$Res> {
  factory _$DeckIdeaRequestCopyWith(_DeckIdeaRequest value, $Res Function(_DeckIdeaRequest) _then) = __$DeckIdeaRequestCopyWithImpl;
@override @useResult
$Res call({
 DeckFormat format, Money? maxCostToComplete, String? prompt, int count
});




}
/// @nodoc
class __$DeckIdeaRequestCopyWithImpl<$Res>
    implements _$DeckIdeaRequestCopyWith<$Res> {
  __$DeckIdeaRequestCopyWithImpl(this._self, this._then);

  final _DeckIdeaRequest _self;
  final $Res Function(_DeckIdeaRequest) _then;

/// Create a copy of DeckIdeaRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? format = null,Object? maxCostToComplete = freezed,Object? prompt = freezed,Object? count = null,}) {
  return _then(_DeckIdeaRequest(
format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as DeckFormat,maxCostToComplete: freezed == maxCostToComplete ? _self.maxCostToComplete : maxCostToComplete // ignore: cast_nullable_to_non_nullable
as Money?,prompt: freezed == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as String?,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$DeckIdea {

 String get id;/// Titolo della card (`Tatyova, Benthic Druid`).
 String get title; String? get commanderName; DeckFormat get format; List<MtgColor> get colors;/// Tema breve (`Terre e pescate`).
 String get theme;/// Nota dell'IA o calcolata (`Hai già 68 carte…`).
 String? get note; List<DeckEntryDraft> get cards;/// Completamento calcolato localmente (WP-G usa i dati inventario).
 DeckCompletion get completion;
/// Create a copy of DeckIdea
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeckIdeaCopyWith<DeckIdea> get copyWith => _$DeckIdeaCopyWithImpl<DeckIdea>(this as DeckIdea, _$identity);

  /// Serializes this DeckIdea to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DeckIdea;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeckIdea&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.commanderName, _this.commanderName) || other.commanderName == _this.commanderName)&&(identical(other.format, _this.format) || other.format == _this.format)&&const DeepCollectionEquality().equals(other.colors, _this.colors)&&(identical(other.theme, _this.theme) || other.theme == _this.theme)&&(identical(other.note, _this.note) || other.note == _this.note)&&const DeepCollectionEquality().equals(other.cards, _this.cards)&&(identical(other.completion, _this.completion) || other.completion == _this.completion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DeckIdea;
  return Object.hash(runtimeType,_this.id,_this.title,_this.commanderName,_this.format,const DeepCollectionEquality().hash(_this.colors),_this.theme,_this.note,const DeepCollectionEquality().hash(_this.cards),_this.completion);
}

@override
String toString() {
  final _this = this as DeckIdea;
  return 'DeckIdea(id: ${_this.id}, title: ${_this.title}, commanderName: ${_this.commanderName}, format: ${_this.format}, colors: ${_this.colors}, theme: ${_this.theme}, note: ${_this.note}, cards: ${_this.cards}, completion: ${_this.completion})';
}


}

/// @nodoc
abstract mixin class $DeckIdeaCopyWith<$Res>  {
  factory $DeckIdeaCopyWith(DeckIdea value, $Res Function(DeckIdea) _then) = _$DeckIdeaCopyWithImpl;
@useResult
$Res call({
 String id, String title, String? commanderName, DeckFormat format, List<MtgColor> colors, String theme, String? note, List<DeckEntryDraft> cards, DeckCompletion completion
});


$DeckCompletionCopyWith<$Res> get completion;

}
/// @nodoc
class _$DeckIdeaCopyWithImpl<$Res>
    implements $DeckIdeaCopyWith<$Res> {
  _$DeckIdeaCopyWithImpl(this._self, this._then);

  final DeckIdea _self;
  final $Res Function(DeckIdea) _then;

/// Create a copy of DeckIdea
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? commanderName = freezed,Object? format = null,Object? colors = null,Object? theme = null,Object? note = freezed,Object? cards = null,Object? completion = null,}) {
  return _then(DeckIdea(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,commanderName: freezed == commanderName ? _self.commanderName : commanderName // ignore: cast_nullable_to_non_nullable
as String?,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as DeckFormat,colors: null == colors ? _self.colors : colors // ignore: cast_nullable_to_non_nullable
as List<MtgColor>,theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,cards: null == cards ? _self.cards : cards // ignore: cast_nullable_to_non_nullable
as List<DeckEntryDraft>,completion: null == completion ? _self.completion : completion // ignore: cast_nullable_to_non_nullable
as DeckCompletion,
  ));
}
/// Create a copy of DeckIdea
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DeckCompletionCopyWith<$Res> get completion {
  
  return $DeckCompletionCopyWith<$Res>(_self.completion, (value) {
    return _then(_self.copyWith(completion: value));
  });
}
}



/// @nodoc
@JsonSerializable()

class _DeckIdea implements DeckIdea {
  const _DeckIdea({required this.id, required this.title, this.commanderName, this.format = DeckFormat.commander,  List<MtgColor> colors = const <MtgColor>[], required this.theme, this.note,  List<DeckEntryDraft> cards = const <DeckEntryDraft>[], required this.completion}): _colors = colors,_cards = cards;
  factory _DeckIdea.fromJson(Map<String, dynamic> json) => _$DeckIdeaFromJson(json);

@override final  String id;
/// Titolo della card (`Tatyova, Benthic Druid`).
@override final  String title;
@override final  String? commanderName;
@override@JsonKey() final  DeckFormat format;
 final  List<MtgColor> _colors;
@override@JsonKey() List<MtgColor> get colors {
  if (_colors is EqualUnmodifiableListView) return _colors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_colors);
}

/// Tema breve (`Terre e pescate`).
@override final  String theme;
/// Nota dell'IA o calcolata (`Hai già 68 carte…`).
@override final  String? note;
 final  List<DeckEntryDraft> _cards;
@override@JsonKey() List<DeckEntryDraft> get cards {
  if (_cards is EqualUnmodifiableListView) return _cards;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cards);
}

/// Completamento calcolato localmente (WP-G usa i dati inventario).
@override final  DeckCompletion completion;

/// Create a copy of DeckIdea
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeckIdeaCopyWith<_DeckIdea> get copyWith => __$DeckIdeaCopyWithImpl<_DeckIdea>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeckIdeaToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeckIdea&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.commanderName, commanderName) || other.commanderName == commanderName)&&(identical(other.format, format) || other.format == format)&&const DeepCollectionEquality().equals(other.colors, _colors)&&(identical(other.theme, theme) || other.theme == theme)&&(identical(other.note, note) || other.note == note)&&const DeepCollectionEquality().equals(other.cards, _cards)&&(identical(other.completion, completion) || other.completion == completion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,commanderName,format,const DeepCollectionEquality().hash(_colors),theme,note,const DeepCollectionEquality().hash(_cards),completion);
}

@override
String toString() {
    return 'DeckIdea(id: $id, title: $title, commanderName: $commanderName, format: $format, colors: $colors, theme: $theme, note: $note, cards: $cards, completion: $completion)';
}


}

/// @nodoc
abstract mixin class _$DeckIdeaCopyWith<$Res> implements $DeckIdeaCopyWith<$Res> {
  factory _$DeckIdeaCopyWith(_DeckIdea value, $Res Function(_DeckIdea) _then) = __$DeckIdeaCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String? commanderName, DeckFormat format, List<MtgColor> colors, String theme, String? note, List<DeckEntryDraft> cards, DeckCompletion completion
});


@override $DeckCompletionCopyWith<$Res> get completion;

}
/// @nodoc
class __$DeckIdeaCopyWithImpl<$Res>
    implements _$DeckIdeaCopyWith<$Res> {
  __$DeckIdeaCopyWithImpl(this._self, this._then);

  final _DeckIdea _self;
  final $Res Function(_DeckIdea) _then;

/// Create a copy of DeckIdea
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? commanderName = freezed,Object? format = null,Object? colors = null,Object? theme = null,Object? note = freezed,Object? cards = null,Object? completion = null,}) {
  return _then(_DeckIdea(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,commanderName: freezed == commanderName ? _self.commanderName : commanderName // ignore: cast_nullable_to_non_nullable
as String?,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as DeckFormat,colors: null == colors ? _self._colors : colors // ignore: cast_nullable_to_non_nullable
as List<MtgColor>,theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,cards: null == cards ? _self._cards : cards // ignore: cast_nullable_to_non_nullable
as List<DeckEntryDraft>,completion: null == completion ? _self.completion : completion // ignore: cast_nullable_to_non_nullable
as DeckCompletion,
  ));
}

/// Create a copy of DeckIdea
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DeckCompletionCopyWith<$Res> get completion {
  
  return $DeckCompletionCopyWith<$Res>(_self.completion, (value) {
    return _then(_self.copyWith(completion: value));
  });
}
}

// dart format on
