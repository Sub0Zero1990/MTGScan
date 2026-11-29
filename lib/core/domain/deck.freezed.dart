// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'deck.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Deck {

 int get id; String get name; DeckFormat get format; List<MtgColor> get colors; List<String> get commanderNames; DeckSource get source; String? get sourceUrl;/// Bracket Commander stimato (1..5), `null` se non calcolato.
 int? get bracket;/// Se `true` le copie richieste dal mazzo non vengono mai pubblicate.
 bool get protectCards; DateTime get createdAt; DateTime get updatedAt;
/// Create a copy of Deck
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeckCopyWith<Deck> get copyWith => _$DeckCopyWithImpl<Deck>(this as Deck, _$identity);

  /// Serializes this Deck to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Deck;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Deck&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.format, _this.format) || other.format == _this.format)&&const DeepCollectionEquality().equals(other.colors, _this.colors)&&const DeepCollectionEquality().equals(other.commanderNames, _this.commanderNames)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.sourceUrl, _this.sourceUrl) || other.sourceUrl == _this.sourceUrl)&&(identical(other.bracket, _this.bracket) || other.bracket == _this.bracket)&&(identical(other.protectCards, _this.protectCards) || other.protectCards == _this.protectCards)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Deck;
  return Object.hash(runtimeType,_this.id,_this.name,_this.format,const DeepCollectionEquality().hash(_this.colors),const DeepCollectionEquality().hash(_this.commanderNames),_this.source,_this.sourceUrl,_this.bracket,_this.protectCards,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as Deck;
  return 'Deck(id: ${_this.id}, name: ${_this.name}, format: ${_this.format}, colors: ${_this.colors}, commanderNames: ${_this.commanderNames}, source: ${_this.source}, sourceUrl: ${_this.sourceUrl}, bracket: ${_this.bracket}, protectCards: ${_this.protectCards}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $DeckCopyWith<$Res>  {
  factory $DeckCopyWith(Deck value, $Res Function(Deck) _then) = _$DeckCopyWithImpl;
@useResult
$Res call({
 int id, String name, DeckFormat format, List<MtgColor> colors, List<String> commanderNames, DeckSource source, String? sourceUrl, int? bracket, bool protectCards, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class _$DeckCopyWithImpl<$Res>
    implements $DeckCopyWith<$Res> {
  _$DeckCopyWithImpl(this._self, this._then);

  final Deck _self;
  final $Res Function(Deck) _then;

/// Create a copy of Deck
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? format = null,Object? colors = null,Object? commanderNames = null,Object? source = null,Object? sourceUrl = freezed,Object? bracket = freezed,Object? protectCards = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(Deck(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as DeckFormat,colors: null == colors ? _self.colors : colors // ignore: cast_nullable_to_non_nullable
as List<MtgColor>,commanderNames: null == commanderNames ? _self.commanderNames : commanderNames // ignore: cast_nullable_to_non_nullable
as List<String>,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as DeckSource,sourceUrl: freezed == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String?,bracket: freezed == bracket ? _self.bracket : bracket // ignore: cast_nullable_to_non_nullable
as int?,protectCards: null == protectCards ? _self.protectCards : protectCards // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _Deck implements Deck {
  const _Deck({required this.id, required this.name, this.format = DeckFormat.commander,  List<MtgColor> colors = const <MtgColor>[],  List<String> commanderNames = const <String>[], this.source = DeckSource.manual, this.sourceUrl, this.bracket, this.protectCards = true, required this.createdAt, required this.updatedAt}): _colors = colors,_commanderNames = commanderNames;
  factory _Deck.fromJson(Map<String, dynamic> json) => _$DeckFromJson(json);

@override final  int id;
@override final  String name;
@override@JsonKey() final  DeckFormat format;
 final  List<MtgColor> _colors;
@override@JsonKey() List<MtgColor> get colors {
  if (_colors is EqualUnmodifiableListView) return _colors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_colors);
}

 final  List<String> _commanderNames;
@override@JsonKey() List<String> get commanderNames {
  if (_commanderNames is EqualUnmodifiableListView) return _commanderNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_commanderNames);
}

@override@JsonKey() final  DeckSource source;
@override final  String? sourceUrl;
/// Bracket Commander stimato (1..5), `null` se non calcolato.
@override final  int? bracket;
/// Se `true` le copie richieste dal mazzo non vengono mai pubblicate.
@override@JsonKey() final  bool protectCards;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;

/// Create a copy of Deck
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeckCopyWith<_Deck> get copyWith => __$DeckCopyWithImpl<_Deck>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeckToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Deck&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.format, format) || other.format == format)&&const DeepCollectionEquality().equals(other.colors, _colors)&&const DeepCollectionEquality().equals(other.commanderNames, _commanderNames)&&(identical(other.source, source) || other.source == source)&&(identical(other.sourceUrl, sourceUrl) || other.sourceUrl == sourceUrl)&&(identical(other.bracket, bracket) || other.bracket == bracket)&&(identical(other.protectCards, protectCards) || other.protectCards == protectCards)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,format,const DeepCollectionEquality().hash(_colors),const DeepCollectionEquality().hash(_commanderNames),source,sourceUrl,bracket,protectCards,createdAt,updatedAt);
}

@override
String toString() {
    return 'Deck(id: $id, name: $name, format: $format, colors: $colors, commanderNames: $commanderNames, source: $source, sourceUrl: $sourceUrl, bracket: $bracket, protectCards: $protectCards, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$DeckCopyWith<$Res> implements $DeckCopyWith<$Res> {
  factory _$DeckCopyWith(_Deck value, $Res Function(_Deck) _then) = __$DeckCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, DeckFormat format, List<MtgColor> colors, List<String> commanderNames, DeckSource source, String? sourceUrl, int? bracket, bool protectCards, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class __$DeckCopyWithImpl<$Res>
    implements _$DeckCopyWith<$Res> {
  __$DeckCopyWithImpl(this._self, this._then);

  final _Deck _self;
  final $Res Function(_Deck) _then;

/// Create a copy of Deck
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? format = null,Object? colors = null,Object? commanderNames = null,Object? source = null,Object? sourceUrl = freezed,Object? bracket = freezed,Object? protectCards = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_Deck(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as DeckFormat,colors: null == colors ? _self._colors : colors // ignore: cast_nullable_to_non_nullable
as List<MtgColor>,commanderNames: null == commanderNames ? _self._commanderNames : commanderNames // ignore: cast_nullable_to_non_nullable
as List<String>,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as DeckSource,sourceUrl: freezed == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String?,bracket: freezed == bracket ? _self.bracket : bracket // ignore: cast_nullable_to_non_nullable
as int?,protectCards: null == protectCards ? _self.protectCards : protectCards // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$DeckDraft {

 String get name; DeckFormat get format; List<MtgColor> get colors; List<String> get commanderNames; DeckSource get source; String? get sourceUrl; int? get bracket; bool get protectCards;
/// Create a copy of DeckDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeckDraftCopyWith<DeckDraft> get copyWith => _$DeckDraftCopyWithImpl<DeckDraft>(this as DeckDraft, _$identity);

  /// Serializes this DeckDraft to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DeckDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeckDraft&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.format, _this.format) || other.format == _this.format)&&const DeepCollectionEquality().equals(other.colors, _this.colors)&&const DeepCollectionEquality().equals(other.commanderNames, _this.commanderNames)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.sourceUrl, _this.sourceUrl) || other.sourceUrl == _this.sourceUrl)&&(identical(other.bracket, _this.bracket) || other.bracket == _this.bracket)&&(identical(other.protectCards, _this.protectCards) || other.protectCards == _this.protectCards));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DeckDraft;
  return Object.hash(runtimeType,_this.name,_this.format,const DeepCollectionEquality().hash(_this.colors),const DeepCollectionEquality().hash(_this.commanderNames),_this.source,_this.sourceUrl,_this.bracket,_this.protectCards);
}

@override
String toString() {
  final _this = this as DeckDraft;
  return 'DeckDraft(name: ${_this.name}, format: ${_this.format}, colors: ${_this.colors}, commanderNames: ${_this.commanderNames}, source: ${_this.source}, sourceUrl: ${_this.sourceUrl}, bracket: ${_this.bracket}, protectCards: ${_this.protectCards})';
}


}

/// @nodoc
abstract mixin class $DeckDraftCopyWith<$Res>  {
  factory $DeckDraftCopyWith(DeckDraft value, $Res Function(DeckDraft) _then) = _$DeckDraftCopyWithImpl;
@useResult
$Res call({
 String name, DeckFormat format, List<MtgColor> colors, List<String> commanderNames, DeckSource source, String? sourceUrl, int? bracket, bool protectCards
});




}
/// @nodoc
class _$DeckDraftCopyWithImpl<$Res>
    implements $DeckDraftCopyWith<$Res> {
  _$DeckDraftCopyWithImpl(this._self, this._then);

  final DeckDraft _self;
  final $Res Function(DeckDraft) _then;

/// Create a copy of DeckDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? format = null,Object? colors = null,Object? commanderNames = null,Object? source = null,Object? sourceUrl = freezed,Object? bracket = freezed,Object? protectCards = null,}) {
  return _then(DeckDraft(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as DeckFormat,colors: null == colors ? _self.colors : colors // ignore: cast_nullable_to_non_nullable
as List<MtgColor>,commanderNames: null == commanderNames ? _self.commanderNames : commanderNames // ignore: cast_nullable_to_non_nullable
as List<String>,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as DeckSource,sourceUrl: freezed == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String?,bracket: freezed == bracket ? _self.bracket : bracket // ignore: cast_nullable_to_non_nullable
as int?,protectCards: null == protectCards ? _self.protectCards : protectCards // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _DeckDraft implements DeckDraft {
  const _DeckDraft({required this.name, this.format = DeckFormat.commander,  List<MtgColor> colors = const <MtgColor>[],  List<String> commanderNames = const <String>[], this.source = DeckSource.manual, this.sourceUrl, this.bracket, this.protectCards = true}): _colors = colors,_commanderNames = commanderNames;
  factory _DeckDraft.fromJson(Map<String, dynamic> json) => _$DeckDraftFromJson(json);

@override final  String name;
@override@JsonKey() final  DeckFormat format;
 final  List<MtgColor> _colors;
@override@JsonKey() List<MtgColor> get colors {
  if (_colors is EqualUnmodifiableListView) return _colors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_colors);
}

 final  List<String> _commanderNames;
@override@JsonKey() List<String> get commanderNames {
  if (_commanderNames is EqualUnmodifiableListView) return _commanderNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_commanderNames);
}

@override@JsonKey() final  DeckSource source;
@override final  String? sourceUrl;
@override final  int? bracket;
@override@JsonKey() final  bool protectCards;

/// Create a copy of DeckDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeckDraftCopyWith<_DeckDraft> get copyWith => __$DeckDraftCopyWithImpl<_DeckDraft>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeckDraftToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeckDraft&&(identical(other.name, name) || other.name == name)&&(identical(other.format, format) || other.format == format)&&const DeepCollectionEquality().equals(other.colors, _colors)&&const DeepCollectionEquality().equals(other.commanderNames, _commanderNames)&&(identical(other.source, source) || other.source == source)&&(identical(other.sourceUrl, sourceUrl) || other.sourceUrl == sourceUrl)&&(identical(other.bracket, bracket) || other.bracket == bracket)&&(identical(other.protectCards, protectCards) || other.protectCards == protectCards));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,format,const DeepCollectionEquality().hash(_colors),const DeepCollectionEquality().hash(_commanderNames),source,sourceUrl,bracket,protectCards);
}

@override
String toString() {
    return 'DeckDraft(name: $name, format: $format, colors: $colors, commanderNames: $commanderNames, source: $source, sourceUrl: $sourceUrl, bracket: $bracket, protectCards: $protectCards)';
}


}

/// @nodoc
abstract mixin class _$DeckDraftCopyWith<$Res> implements $DeckDraftCopyWith<$Res> {
  factory _$DeckDraftCopyWith(_DeckDraft value, $Res Function(_DeckDraft) _then) = __$DeckDraftCopyWithImpl;
@override @useResult
$Res call({
 String name, DeckFormat format, List<MtgColor> colors, List<String> commanderNames, DeckSource source, String? sourceUrl, int? bracket, bool protectCards
});




}
/// @nodoc
class __$DeckDraftCopyWithImpl<$Res>
    implements _$DeckDraftCopyWith<$Res> {
  __$DeckDraftCopyWithImpl(this._self, this._then);

  final _DeckDraft _self;
  final $Res Function(_DeckDraft) _then;

/// Create a copy of DeckDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? format = null,Object? colors = null,Object? commanderNames = null,Object? source = null,Object? sourceUrl = freezed,Object? bracket = freezed,Object? protectCards = null,}) {
  return _then(_DeckDraft(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as DeckFormat,colors: null == colors ? _self._colors : colors // ignore: cast_nullable_to_non_nullable
as List<MtgColor>,commanderNames: null == commanderNames ? _self._commanderNames : commanderNames // ignore: cast_nullable_to_non_nullable
as List<String>,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as DeckSource,sourceUrl: freezed == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String?,bracket: freezed == bracket ? _self.bracket : bracket // ignore: cast_nullable_to_non_nullable
as int?,protectCards: null == protectCards ? _self.protectCards : protectCards // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$DeckEntry {

 int get id; int get deckId; String get cardName; int get quantity; DeckSection get section; String? get scryfallId; String? get setCode; String? get collectorNumber; bool get foil;
/// Create a copy of DeckEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeckEntryCopyWith<DeckEntry> get copyWith => _$DeckEntryCopyWithImpl<DeckEntry>(this as DeckEntry, _$identity);

  /// Serializes this DeckEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DeckEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeckEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.deckId, _this.deckId) || other.deckId == _this.deckId)&&(identical(other.cardName, _this.cardName) || other.cardName == _this.cardName)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.section, _this.section) || other.section == _this.section)&&(identical(other.scryfallId, _this.scryfallId) || other.scryfallId == _this.scryfallId)&&(identical(other.setCode, _this.setCode) || other.setCode == _this.setCode)&&(identical(other.collectorNumber, _this.collectorNumber) || other.collectorNumber == _this.collectorNumber)&&(identical(other.foil, _this.foil) || other.foil == _this.foil));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DeckEntry;
  return Object.hash(runtimeType,_this.id,_this.deckId,_this.cardName,_this.quantity,_this.section,_this.scryfallId,_this.setCode,_this.collectorNumber,_this.foil);
}

@override
String toString() {
  final _this = this as DeckEntry;
  return 'DeckEntry(id: ${_this.id}, deckId: ${_this.deckId}, cardName: ${_this.cardName}, quantity: ${_this.quantity}, section: ${_this.section}, scryfallId: ${_this.scryfallId}, setCode: ${_this.setCode}, collectorNumber: ${_this.collectorNumber}, foil: ${_this.foil})';
}


}

/// @nodoc
abstract mixin class $DeckEntryCopyWith<$Res>  {
  factory $DeckEntryCopyWith(DeckEntry value, $Res Function(DeckEntry) _then) = _$DeckEntryCopyWithImpl;
@useResult
$Res call({
 int id, int deckId, String cardName, int quantity, DeckSection section, String? scryfallId, String? setCode, String? collectorNumber, bool foil
});




}
/// @nodoc
class _$DeckEntryCopyWithImpl<$Res>
    implements $DeckEntryCopyWith<$Res> {
  _$DeckEntryCopyWithImpl(this._self, this._then);

  final DeckEntry _self;
  final $Res Function(DeckEntry) _then;

/// Create a copy of DeckEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? deckId = null,Object? cardName = null,Object? quantity = null,Object? section = null,Object? scryfallId = freezed,Object? setCode = freezed,Object? collectorNumber = freezed,Object? foil = null,}) {
  return _then(DeckEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,deckId: null == deckId ? _self.deckId : deckId // ignore: cast_nullable_to_non_nullable
as int,cardName: null == cardName ? _self.cardName : cardName // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,section: null == section ? _self.section : section // ignore: cast_nullable_to_non_nullable
as DeckSection,scryfallId: freezed == scryfallId ? _self.scryfallId : scryfallId // ignore: cast_nullable_to_non_nullable
as String?,setCode: freezed == setCode ? _self.setCode : setCode // ignore: cast_nullable_to_non_nullable
as String?,collectorNumber: freezed == collectorNumber ? _self.collectorNumber : collectorNumber // ignore: cast_nullable_to_non_nullable
as String?,foil: null == foil ? _self.foil : foil // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _DeckEntry implements DeckEntry {
  const _DeckEntry({required this.id, required this.deckId, required this.cardName, this.quantity = 1, this.section = DeckSection.mainboard, this.scryfallId, this.setCode, this.collectorNumber, this.foil = false});
  factory _DeckEntry.fromJson(Map<String, dynamic> json) => _$DeckEntryFromJson(json);

@override final  int id;
@override final  int deckId;
@override final  String cardName;
@override@JsonKey() final  int quantity;
@override@JsonKey() final  DeckSection section;
@override final  String? scryfallId;
@override final  String? setCode;
@override final  String? collectorNumber;
@override@JsonKey() final  bool foil;

/// Create a copy of DeckEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeckEntryCopyWith<_DeckEntry> get copyWith => __$DeckEntryCopyWithImpl<_DeckEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeckEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeckEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.deckId, deckId) || other.deckId == deckId)&&(identical(other.cardName, cardName) || other.cardName == cardName)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.section, section) || other.section == section)&&(identical(other.scryfallId, scryfallId) || other.scryfallId == scryfallId)&&(identical(other.setCode, setCode) || other.setCode == setCode)&&(identical(other.collectorNumber, collectorNumber) || other.collectorNumber == collectorNumber)&&(identical(other.foil, foil) || other.foil == foil));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,deckId,cardName,quantity,section,scryfallId,setCode,collectorNumber,foil);
}

@override
String toString() {
    return 'DeckEntry(id: $id, deckId: $deckId, cardName: $cardName, quantity: $quantity, section: $section, scryfallId: $scryfallId, setCode: $setCode, collectorNumber: $collectorNumber, foil: $foil)';
}


}

/// @nodoc
abstract mixin class _$DeckEntryCopyWith<$Res> implements $DeckEntryCopyWith<$Res> {
  factory _$DeckEntryCopyWith(_DeckEntry value, $Res Function(_DeckEntry) _then) = __$DeckEntryCopyWithImpl;
@override @useResult
$Res call({
 int id, int deckId, String cardName, int quantity, DeckSection section, String? scryfallId, String? setCode, String? collectorNumber, bool foil
});




}
/// @nodoc
class __$DeckEntryCopyWithImpl<$Res>
    implements _$DeckEntryCopyWith<$Res> {
  __$DeckEntryCopyWithImpl(this._self, this._then);

  final _DeckEntry _self;
  final $Res Function(_DeckEntry) _then;

/// Create a copy of DeckEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? deckId = null,Object? cardName = null,Object? quantity = null,Object? section = null,Object? scryfallId = freezed,Object? setCode = freezed,Object? collectorNumber = freezed,Object? foil = null,}) {
  return _then(_DeckEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,deckId: null == deckId ? _self.deckId : deckId // ignore: cast_nullable_to_non_nullable
as int,cardName: null == cardName ? _self.cardName : cardName // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,section: null == section ? _self.section : section // ignore: cast_nullable_to_non_nullable
as DeckSection,scryfallId: freezed == scryfallId ? _self.scryfallId : scryfallId // ignore: cast_nullable_to_non_nullable
as String?,setCode: freezed == setCode ? _self.setCode : setCode // ignore: cast_nullable_to_non_nullable
as String?,collectorNumber: freezed == collectorNumber ? _self.collectorNumber : collectorNumber // ignore: cast_nullable_to_non_nullable
as String?,foil: null == foil ? _self.foil : foil // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$DeckEntryDraft {

 String get cardName; int get quantity; DeckSection get section; String? get scryfallId; String? get setCode; String? get collectorNumber; bool get foil;
/// Create a copy of DeckEntryDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeckEntryDraftCopyWith<DeckEntryDraft> get copyWith => _$DeckEntryDraftCopyWithImpl<DeckEntryDraft>(this as DeckEntryDraft, _$identity);

  /// Serializes this DeckEntryDraft to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DeckEntryDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeckEntryDraft&&(identical(other.cardName, _this.cardName) || other.cardName == _this.cardName)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.section, _this.section) || other.section == _this.section)&&(identical(other.scryfallId, _this.scryfallId) || other.scryfallId == _this.scryfallId)&&(identical(other.setCode, _this.setCode) || other.setCode == _this.setCode)&&(identical(other.collectorNumber, _this.collectorNumber) || other.collectorNumber == _this.collectorNumber)&&(identical(other.foil, _this.foil) || other.foil == _this.foil));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DeckEntryDraft;
  return Object.hash(runtimeType,_this.cardName,_this.quantity,_this.section,_this.scryfallId,_this.setCode,_this.collectorNumber,_this.foil);
}

@override
String toString() {
  final _this = this as DeckEntryDraft;
  return 'DeckEntryDraft(cardName: ${_this.cardName}, quantity: ${_this.quantity}, section: ${_this.section}, scryfallId: ${_this.scryfallId}, setCode: ${_this.setCode}, collectorNumber: ${_this.collectorNumber}, foil: ${_this.foil})';
}


}

/// @nodoc
abstract mixin class $DeckEntryDraftCopyWith<$Res>  {
  factory $DeckEntryDraftCopyWith(DeckEntryDraft value, $Res Function(DeckEntryDraft) _then) = _$DeckEntryDraftCopyWithImpl;
@useResult
$Res call({
 String cardName, int quantity, DeckSection section, String? scryfallId, String? setCode, String? collectorNumber, bool foil
});




}
/// @nodoc
class _$DeckEntryDraftCopyWithImpl<$Res>
    implements $DeckEntryDraftCopyWith<$Res> {
  _$DeckEntryDraftCopyWithImpl(this._self, this._then);

  final DeckEntryDraft _self;
  final $Res Function(DeckEntryDraft) _then;

/// Create a copy of DeckEntryDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? cardName = null,Object? quantity = null,Object? section = null,Object? scryfallId = freezed,Object? setCode = freezed,Object? collectorNumber = freezed,Object? foil = null,}) {
  return _then(DeckEntryDraft(
cardName: null == cardName ? _self.cardName : cardName // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,section: null == section ? _self.section : section // ignore: cast_nullable_to_non_nullable
as DeckSection,scryfallId: freezed == scryfallId ? _self.scryfallId : scryfallId // ignore: cast_nullable_to_non_nullable
as String?,setCode: freezed == setCode ? _self.setCode : setCode // ignore: cast_nullable_to_non_nullable
as String?,collectorNumber: freezed == collectorNumber ? _self.collectorNumber : collectorNumber // ignore: cast_nullable_to_non_nullable
as String?,foil: null == foil ? _self.foil : foil // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _DeckEntryDraft implements DeckEntryDraft {
  const _DeckEntryDraft({required this.cardName, this.quantity = 1, this.section = DeckSection.mainboard, this.scryfallId, this.setCode, this.collectorNumber, this.foil = false});
  factory _DeckEntryDraft.fromJson(Map<String, dynamic> json) => _$DeckEntryDraftFromJson(json);

@override final  String cardName;
@override@JsonKey() final  int quantity;
@override@JsonKey() final  DeckSection section;
@override final  String? scryfallId;
@override final  String? setCode;
@override final  String? collectorNumber;
@override@JsonKey() final  bool foil;

/// Create a copy of DeckEntryDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeckEntryDraftCopyWith<_DeckEntryDraft> get copyWith => __$DeckEntryDraftCopyWithImpl<_DeckEntryDraft>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeckEntryDraftToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeckEntryDraft&&(identical(other.cardName, cardName) || other.cardName == cardName)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.section, section) || other.section == section)&&(identical(other.scryfallId, scryfallId) || other.scryfallId == scryfallId)&&(identical(other.setCode, setCode) || other.setCode == setCode)&&(identical(other.collectorNumber, collectorNumber) || other.collectorNumber == collectorNumber)&&(identical(other.foil, foil) || other.foil == foil));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,cardName,quantity,section,scryfallId,setCode,collectorNumber,foil);
}

@override
String toString() {
    return 'DeckEntryDraft(cardName: $cardName, quantity: $quantity, section: $section, scryfallId: $scryfallId, setCode: $setCode, collectorNumber: $collectorNumber, foil: $foil)';
}


}

/// @nodoc
abstract mixin class _$DeckEntryDraftCopyWith<$Res> implements $DeckEntryDraftCopyWith<$Res> {
  factory _$DeckEntryDraftCopyWith(_DeckEntryDraft value, $Res Function(_DeckEntryDraft) _then) = __$DeckEntryDraftCopyWithImpl;
@override @useResult
$Res call({
 String cardName, int quantity, DeckSection section, String? scryfallId, String? setCode, String? collectorNumber, bool foil
});




}
/// @nodoc
class __$DeckEntryDraftCopyWithImpl<$Res>
    implements _$DeckEntryDraftCopyWith<$Res> {
  __$DeckEntryDraftCopyWithImpl(this._self, this._then);

  final _DeckEntryDraft _self;
  final $Res Function(_DeckEntryDraft) _then;

/// Create a copy of DeckEntryDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? cardName = null,Object? quantity = null,Object? section = null,Object? scryfallId = freezed,Object? setCode = freezed,Object? collectorNumber = freezed,Object? foil = null,}) {
  return _then(_DeckEntryDraft(
cardName: null == cardName ? _self.cardName : cardName // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,section: null == section ? _self.section : section // ignore: cast_nullable_to_non_nullable
as DeckSection,scryfallId: freezed == scryfallId ? _self.scryfallId : scryfallId // ignore: cast_nullable_to_non_nullable
as String?,setCode: freezed == setCode ? _self.setCode : setCode // ignore: cast_nullable_to_non_nullable
as String?,collectorNumber: freezed == collectorNumber ? _self.collectorNumber : collectorNumber // ignore: cast_nullable_to_non_nullable
as String?,foil: null == foil ? _self.foil : foil // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$MissingCard {

 String get cardName; int get quantity;/// Stampa suggerita (la più economica o quella indicata nella lista).
 CardPrint? get cardPrint;/// Prezzo unitario stimato per marketplace.
 Map<Marketplace, Money> get unitPrice;
/// Create a copy of MissingCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MissingCardCopyWith<MissingCard> get copyWith => _$MissingCardCopyWithImpl<MissingCard>(this as MissingCard, _$identity);

  /// Serializes this MissingCard to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MissingCard;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MissingCard&&(identical(other.cardName, _this.cardName) || other.cardName == _this.cardName)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.cardPrint, _this.cardPrint) || other.cardPrint == _this.cardPrint)&&const DeepCollectionEquality().equals(other.unitPrice, _this.unitPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MissingCard;
  return Object.hash(runtimeType,_this.cardName,_this.quantity,_this.cardPrint,const DeepCollectionEquality().hash(_this.unitPrice));
}

@override
String toString() {
  final _this = this as MissingCard;
  return 'MissingCard(cardName: ${_this.cardName}, quantity: ${_this.quantity}, cardPrint: ${_this.cardPrint}, unitPrice: ${_this.unitPrice})';
}


}

/// @nodoc
abstract mixin class $MissingCardCopyWith<$Res>  {
  factory $MissingCardCopyWith(MissingCard value, $Res Function(MissingCard) _then) = _$MissingCardCopyWithImpl;
@useResult
$Res call({
 String cardName, int quantity, CardPrint? cardPrint, Map<Marketplace, Money> unitPrice
});


$CardPrintCopyWith<$Res>? get cardPrint;

}
/// @nodoc
class _$MissingCardCopyWithImpl<$Res>
    implements $MissingCardCopyWith<$Res> {
  _$MissingCardCopyWithImpl(this._self, this._then);

  final MissingCard _self;
  final $Res Function(MissingCard) _then;

/// Create a copy of MissingCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? cardName = null,Object? quantity = null,Object? cardPrint = freezed,Object? unitPrice = null,}) {
  return _then(MissingCard(
cardName: null == cardName ? _self.cardName : cardName // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,cardPrint: freezed == cardPrint ? _self.cardPrint : cardPrint // ignore: cast_nullable_to_non_nullable
as CardPrint?,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as Map<Marketplace, Money>,
  ));
}
/// Create a copy of MissingCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CardPrintCopyWith<$Res>? get cardPrint {
    if (_self.cardPrint == null) {
    return null;
  }

  return $CardPrintCopyWith<$Res>(_self.cardPrint!, (value) {
    return _then(_self.copyWith(cardPrint: value));
  });
}
}



/// @nodoc
@JsonSerializable()

class _MissingCard implements MissingCard {
  const _MissingCard({required this.cardName, required this.quantity, this.cardPrint,  Map<Marketplace, Money> unitPrice = const <Marketplace, Money>{}}): _unitPrice = unitPrice;
  factory _MissingCard.fromJson(Map<String, dynamic> json) => _$MissingCardFromJson(json);

@override final  String cardName;
@override final  int quantity;
/// Stampa suggerita (la più economica o quella indicata nella lista).
@override final  CardPrint? cardPrint;
/// Prezzo unitario stimato per marketplace.
 final  Map<Marketplace, Money> _unitPrice;
/// Prezzo unitario stimato per marketplace.
@override@JsonKey() Map<Marketplace, Money> get unitPrice {
  if (_unitPrice is EqualUnmodifiableMapView) return _unitPrice;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_unitPrice);
}


/// Create a copy of MissingCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MissingCardCopyWith<_MissingCard> get copyWith => __$MissingCardCopyWithImpl<_MissingCard>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MissingCardToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MissingCard&&(identical(other.cardName, cardName) || other.cardName == cardName)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.cardPrint, cardPrint) || other.cardPrint == cardPrint)&&const DeepCollectionEquality().equals(other.unitPrice, _unitPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,cardName,quantity,cardPrint,const DeepCollectionEquality().hash(_unitPrice));
}

@override
String toString() {
    return 'MissingCard(cardName: $cardName, quantity: $quantity, cardPrint: $cardPrint, unitPrice: $unitPrice)';
}


}

/// @nodoc
abstract mixin class _$MissingCardCopyWith<$Res> implements $MissingCardCopyWith<$Res> {
  factory _$MissingCardCopyWith(_MissingCard value, $Res Function(_MissingCard) _then) = __$MissingCardCopyWithImpl;
@override @useResult
$Res call({
 String cardName, int quantity, CardPrint? cardPrint, Map<Marketplace, Money> unitPrice
});


@override $CardPrintCopyWith<$Res>? get cardPrint;

}
/// @nodoc
class __$MissingCardCopyWithImpl<$Res>
    implements _$MissingCardCopyWith<$Res> {
  __$MissingCardCopyWithImpl(this._self, this._then);

  final _MissingCard _self;
  final $Res Function(_MissingCard) _then;

/// Create a copy of MissingCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? cardName = null,Object? quantity = null,Object? cardPrint = freezed,Object? unitPrice = null,}) {
  return _then(_MissingCard(
cardName: null == cardName ? _self.cardName : cardName // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,cardPrint: freezed == cardPrint ? _self.cardPrint : cardPrint // ignore: cast_nullable_to_non_nullable
as CardPrint?,unitPrice: null == unitPrice ? _self._unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as Map<Marketplace, Money>,
  ));
}

/// Create a copy of MissingCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CardPrintCopyWith<$Res>? get cardPrint {
    if (_self.cardPrint == null) {
    return null;
  }

  return $CardPrintCopyWith<$Res>(_self.cardPrint!, (value) {
    return _then(_self.copyWith(cardPrint: value));
  });
}
}


/// @nodoc
mixin _$DeckCompletion {

/// `null` per le idee IA non ancora salvate.
 int? get deckId;/// Copie richieste (somma quantità, sezioni commander+mainboard).
 int get requiredCount;/// Copie richieste già possedute.
 int get ownedCount; List<MissingCard> get missing;/// Costo per completare, per marketplace.
 Map<Marketplace, Money> get costByMarketplace;/// Copie possedute che sono attualmente "da vendere" (nota IA
/// "9 sono negli annunci: conviene tenerle").
 int get ownedButListed;
/// Create a copy of DeckCompletion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeckCompletionCopyWith<DeckCompletion> get copyWith => _$DeckCompletionCopyWithImpl<DeckCompletion>(this as DeckCompletion, _$identity);

  /// Serializes this DeckCompletion to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DeckCompletion;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeckCompletion&&(identical(other.deckId, _this.deckId) || other.deckId == _this.deckId)&&(identical(other.requiredCount, _this.requiredCount) || other.requiredCount == _this.requiredCount)&&(identical(other.ownedCount, _this.ownedCount) || other.ownedCount == _this.ownedCount)&&const DeepCollectionEquality().equals(other.missing, _this.missing)&&const DeepCollectionEquality().equals(other.costByMarketplace, _this.costByMarketplace)&&(identical(other.ownedButListed, _this.ownedButListed) || other.ownedButListed == _this.ownedButListed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DeckCompletion;
  return Object.hash(runtimeType,_this.deckId,_this.requiredCount,_this.ownedCount,const DeepCollectionEquality().hash(_this.missing),const DeepCollectionEquality().hash(_this.costByMarketplace),_this.ownedButListed);
}

@override
String toString() {
  final _this = this as DeckCompletion;
  return 'DeckCompletion(deckId: ${_this.deckId}, requiredCount: ${_this.requiredCount}, ownedCount: ${_this.ownedCount}, missing: ${_this.missing}, costByMarketplace: ${_this.costByMarketplace}, ownedButListed: ${_this.ownedButListed})';
}


}

/// @nodoc
abstract mixin class $DeckCompletionCopyWith<$Res>  {
  factory $DeckCompletionCopyWith(DeckCompletion value, $Res Function(DeckCompletion) _then) = _$DeckCompletionCopyWithImpl;
@useResult
$Res call({
 int? deckId, int requiredCount, int ownedCount, List<MissingCard> missing, Map<Marketplace, Money> costByMarketplace, int ownedButListed
});




}
/// @nodoc
class _$DeckCompletionCopyWithImpl<$Res>
    implements $DeckCompletionCopyWith<$Res> {
  _$DeckCompletionCopyWithImpl(this._self, this._then);

  final DeckCompletion _self;
  final $Res Function(DeckCompletion) _then;

/// Create a copy of DeckCompletion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? deckId = freezed,Object? requiredCount = null,Object? ownedCount = null,Object? missing = null,Object? costByMarketplace = null,Object? ownedButListed = null,}) {
  return _then(DeckCompletion(
deckId: freezed == deckId ? _self.deckId : deckId // ignore: cast_nullable_to_non_nullable
as int?,requiredCount: null == requiredCount ? _self.requiredCount : requiredCount // ignore: cast_nullable_to_non_nullable
as int,ownedCount: null == ownedCount ? _self.ownedCount : ownedCount // ignore: cast_nullable_to_non_nullable
as int,missing: null == missing ? _self.missing : missing // ignore: cast_nullable_to_non_nullable
as List<MissingCard>,costByMarketplace: null == costByMarketplace ? _self.costByMarketplace : costByMarketplace // ignore: cast_nullable_to_non_nullable
as Map<Marketplace, Money>,ownedButListed: null == ownedButListed ? _self.ownedButListed : ownedButListed // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _DeckCompletion extends DeckCompletion {
  const _DeckCompletion({this.deckId, required this.requiredCount, required this.ownedCount,  List<MissingCard> missing = const <MissingCard>[],  Map<Marketplace, Money> costByMarketplace = const <Marketplace, Money>{}, this.ownedButListed = 0}): _missing = missing,_costByMarketplace = costByMarketplace,super._();
  factory _DeckCompletion.fromJson(Map<String, dynamic> json) => _$DeckCompletionFromJson(json);

/// `null` per le idee IA non ancora salvate.
@override final  int? deckId;
/// Copie richieste (somma quantità, sezioni commander+mainboard).
@override final  int requiredCount;
/// Copie richieste già possedute.
@override final  int ownedCount;
 final  List<MissingCard> _missing;
@override@JsonKey() List<MissingCard> get missing {
  if (_missing is EqualUnmodifiableListView) return _missing;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_missing);
}

/// Costo per completare, per marketplace.
 final  Map<Marketplace, Money> _costByMarketplace;
/// Costo per completare, per marketplace.
@override@JsonKey() Map<Marketplace, Money> get costByMarketplace {
  if (_costByMarketplace is EqualUnmodifiableMapView) return _costByMarketplace;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_costByMarketplace);
}

/// Copie possedute che sono attualmente "da vendere" (nota IA
/// "9 sono negli annunci: conviene tenerle").
@override@JsonKey() final  int ownedButListed;

/// Create a copy of DeckCompletion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeckCompletionCopyWith<_DeckCompletion> get copyWith => __$DeckCompletionCopyWithImpl<_DeckCompletion>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeckCompletionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeckCompletion&&(identical(other.deckId, deckId) || other.deckId == deckId)&&(identical(other.requiredCount, requiredCount) || other.requiredCount == requiredCount)&&(identical(other.ownedCount, ownedCount) || other.ownedCount == ownedCount)&&const DeepCollectionEquality().equals(other.missing, _missing)&&const DeepCollectionEquality().equals(other.costByMarketplace, _costByMarketplace)&&(identical(other.ownedButListed, ownedButListed) || other.ownedButListed == ownedButListed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,deckId,requiredCount,ownedCount,const DeepCollectionEquality().hash(_missing),const DeepCollectionEquality().hash(_costByMarketplace),ownedButListed);
}

@override
String toString() {
    return 'DeckCompletion(deckId: $deckId, requiredCount: $requiredCount, ownedCount: $ownedCount, missing: $missing, costByMarketplace: $costByMarketplace, ownedButListed: $ownedButListed)';
}


}

/// @nodoc
abstract mixin class _$DeckCompletionCopyWith<$Res> implements $DeckCompletionCopyWith<$Res> {
  factory _$DeckCompletionCopyWith(_DeckCompletion value, $Res Function(_DeckCompletion) _then) = __$DeckCompletionCopyWithImpl;
@override @useResult
$Res call({
 int? deckId, int requiredCount, int ownedCount, List<MissingCard> missing, Map<Marketplace, Money> costByMarketplace, int ownedButListed
});




}
/// @nodoc
class __$DeckCompletionCopyWithImpl<$Res>
    implements _$DeckCompletionCopyWith<$Res> {
  __$DeckCompletionCopyWithImpl(this._self, this._then);

  final _DeckCompletion _self;
  final $Res Function(_DeckCompletion) _then;

/// Create a copy of DeckCompletion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? deckId = freezed,Object? requiredCount = null,Object? ownedCount = null,Object? missing = null,Object? costByMarketplace = null,Object? ownedButListed = null,}) {
  return _then(_DeckCompletion(
deckId: freezed == deckId ? _self.deckId : deckId // ignore: cast_nullable_to_non_nullable
as int?,requiredCount: null == requiredCount ? _self.requiredCount : requiredCount // ignore: cast_nullable_to_non_nullable
as int,ownedCount: null == ownedCount ? _self.ownedCount : ownedCount // ignore: cast_nullable_to_non_nullable
as int,missing: null == missing ? _self._missing : missing // ignore: cast_nullable_to_non_nullable
as List<MissingCard>,costByMarketplace: null == costByMarketplace ? _self._costByMarketplace : costByMarketplace // ignore: cast_nullable_to_non_nullable
as Map<Marketplace, Money>,ownedButListed: null == ownedButListed ? _self.ownedButListed : ownedButListed // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$DeckImportResult {

 String? get name; DeckFormat? get format; List<DeckEntryDraft> get entries;/// Righe non interpretate (mostrate all'utente).
 List<String> get unparsedLines; DeckSource get source; String? get sourceUrl;
/// Create a copy of DeckImportResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeckImportResultCopyWith<DeckImportResult> get copyWith => _$DeckImportResultCopyWithImpl<DeckImportResult>(this as DeckImportResult, _$identity);

  /// Serializes this DeckImportResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DeckImportResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeckImportResult&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.format, _this.format) || other.format == _this.format)&&const DeepCollectionEquality().equals(other.entries, _this.entries)&&const DeepCollectionEquality().equals(other.unparsedLines, _this.unparsedLines)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.sourceUrl, _this.sourceUrl) || other.sourceUrl == _this.sourceUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DeckImportResult;
  return Object.hash(runtimeType,_this.name,_this.format,const DeepCollectionEquality().hash(_this.entries),const DeepCollectionEquality().hash(_this.unparsedLines),_this.source,_this.sourceUrl);
}

@override
String toString() {
  final _this = this as DeckImportResult;
  return 'DeckImportResult(name: ${_this.name}, format: ${_this.format}, entries: ${_this.entries}, unparsedLines: ${_this.unparsedLines}, source: ${_this.source}, sourceUrl: ${_this.sourceUrl})';
}


}

/// @nodoc
abstract mixin class $DeckImportResultCopyWith<$Res>  {
  factory $DeckImportResultCopyWith(DeckImportResult value, $Res Function(DeckImportResult) _then) = _$DeckImportResultCopyWithImpl;
@useResult
$Res call({
 String? name, DeckFormat? format, List<DeckEntryDraft> entries, List<String> unparsedLines, DeckSource source, String? sourceUrl
});




}
/// @nodoc
class _$DeckImportResultCopyWithImpl<$Res>
    implements $DeckImportResultCopyWith<$Res> {
  _$DeckImportResultCopyWithImpl(this._self, this._then);

  final DeckImportResult _self;
  final $Res Function(DeckImportResult) _then;

/// Create a copy of DeckImportResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = freezed,Object? format = freezed,Object? entries = null,Object? unparsedLines = null,Object? source = null,Object? sourceUrl = freezed,}) {
  return _then(DeckImportResult(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,format: freezed == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as DeckFormat?,entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<DeckEntryDraft>,unparsedLines: null == unparsedLines ? _self.unparsedLines : unparsedLines // ignore: cast_nullable_to_non_nullable
as List<String>,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as DeckSource,sourceUrl: freezed == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _DeckImportResult extends DeckImportResult {
  const _DeckImportResult({this.name, this.format,  List<DeckEntryDraft> entries = const <DeckEntryDraft>[],  List<String> unparsedLines = const <String>[], this.source = DeckSource.text, this.sourceUrl}): _entries = entries,_unparsedLines = unparsedLines,super._();
  factory _DeckImportResult.fromJson(Map<String, dynamic> json) => _$DeckImportResultFromJson(json);

@override final  String? name;
@override final  DeckFormat? format;
 final  List<DeckEntryDraft> _entries;
@override@JsonKey() List<DeckEntryDraft> get entries {
  if (_entries is EqualUnmodifiableListView) return _entries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_entries);
}

/// Righe non interpretate (mostrate all'utente).
 final  List<String> _unparsedLines;
/// Righe non interpretate (mostrate all'utente).
@override@JsonKey() List<String> get unparsedLines {
  if (_unparsedLines is EqualUnmodifiableListView) return _unparsedLines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_unparsedLines);
}

@override@JsonKey() final  DeckSource source;
@override final  String? sourceUrl;

/// Create a copy of DeckImportResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeckImportResultCopyWith<_DeckImportResult> get copyWith => __$DeckImportResultCopyWithImpl<_DeckImportResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeckImportResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeckImportResult&&(identical(other.name, name) || other.name == name)&&(identical(other.format, format) || other.format == format)&&const DeepCollectionEquality().equals(other.entries, _entries)&&const DeepCollectionEquality().equals(other.unparsedLines, _unparsedLines)&&(identical(other.source, source) || other.source == source)&&(identical(other.sourceUrl, sourceUrl) || other.sourceUrl == sourceUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,format,const DeepCollectionEquality().hash(_entries),const DeepCollectionEquality().hash(_unparsedLines),source,sourceUrl);
}

@override
String toString() {
    return 'DeckImportResult(name: $name, format: $format, entries: $entries, unparsedLines: $unparsedLines, source: $source, sourceUrl: $sourceUrl)';
}


}

/// @nodoc
abstract mixin class _$DeckImportResultCopyWith<$Res> implements $DeckImportResultCopyWith<$Res> {
  factory _$DeckImportResultCopyWith(_DeckImportResult value, $Res Function(_DeckImportResult) _then) = __$DeckImportResultCopyWithImpl;
@override @useResult
$Res call({
 String? name, DeckFormat? format, List<DeckEntryDraft> entries, List<String> unparsedLines, DeckSource source, String? sourceUrl
});




}
/// @nodoc
class __$DeckImportResultCopyWithImpl<$Res>
    implements _$DeckImportResultCopyWith<$Res> {
  __$DeckImportResultCopyWithImpl(this._self, this._then);

  final _DeckImportResult _self;
  final $Res Function(_DeckImportResult) _then;

/// Create a copy of DeckImportResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = freezed,Object? format = freezed,Object? entries = null,Object? unparsedLines = null,Object? source = null,Object? sourceUrl = freezed,}) {
  return _then(_DeckImportResult(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,format: freezed == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as DeckFormat?,entries: null == entries ? _self._entries : entries // ignore: cast_nullable_to_non_nullable
as List<DeckEntryDraft>,unparsedLines: null == unparsedLines ? _self._unparsedLines : unparsedLines // ignore: cast_nullable_to_non_nullable
as List<String>,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as DeckSource,sourceUrl: freezed == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
