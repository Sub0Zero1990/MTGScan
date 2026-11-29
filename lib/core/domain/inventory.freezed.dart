// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'inventory.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StorageLocation {

 int get id; String get name; StorageLocationKind get kind; int get sortOrder;
/// Create a copy of StorageLocation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StorageLocationCopyWith<StorageLocation> get copyWith => _$StorageLocationCopyWithImpl<StorageLocation>(this as StorageLocation, _$identity);

  /// Serializes this StorageLocation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StorageLocation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StorageLocation&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StorageLocation;
  return Object.hash(runtimeType,_this.id,_this.name,_this.kind,_this.sortOrder);
}

@override
String toString() {
  final _this = this as StorageLocation;
  return 'StorageLocation(id: ${_this.id}, name: ${_this.name}, kind: ${_this.kind}, sortOrder: ${_this.sortOrder})';
}


}

/// @nodoc
abstract mixin class $StorageLocationCopyWith<$Res>  {
  factory $StorageLocationCopyWith(StorageLocation value, $Res Function(StorageLocation) _then) = _$StorageLocationCopyWithImpl;
@useResult
$Res call({
 int id, String name, StorageLocationKind kind, int sortOrder
});




}
/// @nodoc
class _$StorageLocationCopyWithImpl<$Res>
    implements $StorageLocationCopyWith<$Res> {
  _$StorageLocationCopyWithImpl(this._self, this._then);

  final StorageLocation _self;
  final $Res Function(StorageLocation) _then;

/// Create a copy of StorageLocation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? kind = null,Object? sortOrder = null,}) {
  return _then(StorageLocation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as StorageLocationKind,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _StorageLocation implements StorageLocation {
  const _StorageLocation({required this.id, required this.name, this.kind = StorageLocationKind.binder, this.sortOrder = 0});
  factory _StorageLocation.fromJson(Map<String, dynamic> json) => _$StorageLocationFromJson(json);

@override final  int id;
@override final  String name;
@override@JsonKey() final  StorageLocationKind kind;
@override@JsonKey() final  int sortOrder;

/// Create a copy of StorageLocation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StorageLocationCopyWith<_StorageLocation> get copyWith => __$StorageLocationCopyWithImpl<_StorageLocation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StorageLocationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StorageLocation&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,kind,sortOrder);
}

@override
String toString() {
    return 'StorageLocation(id: $id, name: $name, kind: $kind, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class _$StorageLocationCopyWith<$Res> implements $StorageLocationCopyWith<$Res> {
  factory _$StorageLocationCopyWith(_StorageLocation value, $Res Function(_StorageLocation) _then) = __$StorageLocationCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, StorageLocationKind kind, int sortOrder
});




}
/// @nodoc
class __$StorageLocationCopyWithImpl<$Res>
    implements _$StorageLocationCopyWith<$Res> {
  __$StorageLocationCopyWithImpl(this._self, this._then);

  final _StorageLocation _self;
  final $Res Function(_StorageLocation) _then;

/// Create a copy of StorageLocation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? kind = null,Object? sortOrder = null,}) {
  return _then(_StorageLocation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as StorageLocationKind,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$InventoryItem {

 int get id; CardPrint get cardPrint;/// Lingua fisica della copia (di norma uguale a `cardPrint.lang`).
 CardLanguage get language; bool get foil; Condition get condition; StorageLocation? get location;/// Pagina del binder (`Binder 2, p. 14`), se applicabile.
 int? get page; int get quantity; ItemStatus get status;/// Prezzo scelto dall'utente (schermata Prezzo). `null` = segue la
/// strategia di prezzo corrente.
 Money? get askingPrice;/// Marketplace su cui pubblicarla (interruttori "Dove la vendi").
 Set<Marketplace> get sellOn;/// Mazzo a cui è assegnata (stato [ItemStatus.inDeck]).
 int? get deckId; String? get notes; DateTime get addedAt;
/// Create a copy of InventoryItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InventoryItemCopyWith<InventoryItem> get copyWith => _$InventoryItemCopyWithImpl<InventoryItem>(this as InventoryItem, _$identity);

  /// Serializes this InventoryItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InventoryItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InventoryItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.cardPrint, _this.cardPrint) || other.cardPrint == _this.cardPrint)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.foil, _this.foil) || other.foil == _this.foil)&&(identical(other.condition, _this.condition) || other.condition == _this.condition)&&(identical(other.location, _this.location) || other.location == _this.location)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.askingPrice, _this.askingPrice) || other.askingPrice == _this.askingPrice)&&const DeepCollectionEquality().equals(other.sellOn, _this.sellOn)&&(identical(other.deckId, _this.deckId) || other.deckId == _this.deckId)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.addedAt, _this.addedAt) || other.addedAt == _this.addedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InventoryItem;
  return Object.hash(runtimeType,_this.id,_this.cardPrint,_this.language,_this.foil,_this.condition,_this.location,_this.page,_this.quantity,_this.status,_this.askingPrice,const DeepCollectionEquality().hash(_this.sellOn),_this.deckId,_this.notes,_this.addedAt);
}

@override
String toString() {
  final _this = this as InventoryItem;
  return 'InventoryItem(id: ${_this.id}, cardPrint: ${_this.cardPrint}, language: ${_this.language}, foil: ${_this.foil}, condition: ${_this.condition}, location: ${_this.location}, page: ${_this.page}, quantity: ${_this.quantity}, status: ${_this.status}, askingPrice: ${_this.askingPrice}, sellOn: ${_this.sellOn}, deckId: ${_this.deckId}, notes: ${_this.notes}, addedAt: ${_this.addedAt})';
}


}

/// @nodoc
abstract mixin class $InventoryItemCopyWith<$Res>  {
  factory $InventoryItemCopyWith(InventoryItem value, $Res Function(InventoryItem) _then) = _$InventoryItemCopyWithImpl;
@useResult
$Res call({
 int id, CardPrint cardPrint, CardLanguage language, bool foil, Condition condition, StorageLocation? location, int? page, int quantity, ItemStatus status, Money? askingPrice, Set<Marketplace> sellOn, int? deckId, String? notes, DateTime addedAt
});


$CardPrintCopyWith<$Res> get cardPrint;$StorageLocationCopyWith<$Res>? get location;

}
/// @nodoc
class _$InventoryItemCopyWithImpl<$Res>
    implements $InventoryItemCopyWith<$Res> {
  _$InventoryItemCopyWithImpl(this._self, this._then);

  final InventoryItem _self;
  final $Res Function(InventoryItem) _then;

/// Create a copy of InventoryItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? cardPrint = null,Object? language = null,Object? foil = null,Object? condition = null,Object? location = freezed,Object? page = freezed,Object? quantity = null,Object? status = null,Object? askingPrice = freezed,Object? sellOn = null,Object? deckId = freezed,Object? notes = freezed,Object? addedAt = null,}) {
  return _then(InventoryItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,cardPrint: null == cardPrint ? _self.cardPrint : cardPrint // ignore: cast_nullable_to_non_nullable
as CardPrint,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as CardLanguage,foil: null == foil ? _self.foil : foil // ignore: cast_nullable_to_non_nullable
as bool,condition: null == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as Condition,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as StorageLocation?,page: freezed == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ItemStatus,askingPrice: freezed == askingPrice ? _self.askingPrice : askingPrice // ignore: cast_nullable_to_non_nullable
as Money?,sellOn: null == sellOn ? _self.sellOn : sellOn // ignore: cast_nullable_to_non_nullable
as Set<Marketplace>,deckId: freezed == deckId ? _self.deckId : deckId // ignore: cast_nullable_to_non_nullable
as int?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,addedAt: null == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of InventoryItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CardPrintCopyWith<$Res> get cardPrint {
  
  return $CardPrintCopyWith<$Res>(_self.cardPrint, (value) {
    return _then(_self.copyWith(cardPrint: value));
  });
}/// Create a copy of InventoryItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StorageLocationCopyWith<$Res>? get location {
    if (_self.location == null) {
    return null;
  }

  return $StorageLocationCopyWith<$Res>(_self.location!, (value) {
    return _then(_self.copyWith(location: value));
  });
}
}



/// @nodoc
@JsonSerializable()

class _InventoryItem extends InventoryItem {
  const _InventoryItem({required this.id, required this.cardPrint, required this.language, this.foil = false, this.condition = Condition.nearMint, this.location, this.page, this.quantity = 1, required this.status, this.askingPrice,  Set<Marketplace> sellOn = kDefaultSellOn, this.deckId, this.notes, required this.addedAt}): _sellOn = sellOn,super._();
  factory _InventoryItem.fromJson(Map<String, dynamic> json) => _$InventoryItemFromJson(json);

@override final  int id;
@override final  CardPrint cardPrint;
/// Lingua fisica della copia (di norma uguale a `cardPrint.lang`).
@override final  CardLanguage language;
@override@JsonKey() final  bool foil;
@override@JsonKey() final  Condition condition;
@override final  StorageLocation? location;
/// Pagina del binder (`Binder 2, p. 14`), se applicabile.
@override final  int? page;
@override@JsonKey() final  int quantity;
@override final  ItemStatus status;
/// Prezzo scelto dall'utente (schermata Prezzo). `null` = segue la
/// strategia di prezzo corrente.
@override final  Money? askingPrice;
/// Marketplace su cui pubblicarla (interruttori "Dove la vendi").
 final  Set<Marketplace> _sellOn;
/// Marketplace su cui pubblicarla (interruttori "Dove la vendi").
@override@JsonKey() Set<Marketplace> get sellOn {
  if (_sellOn is EqualUnmodifiableSetView) return _sellOn;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_sellOn);
}

/// Mazzo a cui è assegnata (stato [ItemStatus.inDeck]).
@override final  int? deckId;
@override final  String? notes;
@override final  DateTime addedAt;

/// Create a copy of InventoryItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InventoryItemCopyWith<_InventoryItem> get copyWith => __$InventoryItemCopyWithImpl<_InventoryItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InventoryItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InventoryItem&&(identical(other.id, id) || other.id == id)&&(identical(other.cardPrint, cardPrint) || other.cardPrint == cardPrint)&&(identical(other.language, language) || other.language == language)&&(identical(other.foil, foil) || other.foil == foil)&&(identical(other.condition, condition) || other.condition == condition)&&(identical(other.location, location) || other.location == location)&&(identical(other.page, page) || other.page == page)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.status, status) || other.status == status)&&(identical(other.askingPrice, askingPrice) || other.askingPrice == askingPrice)&&const DeepCollectionEquality().equals(other.sellOn, _sellOn)&&(identical(other.deckId, deckId) || other.deckId == deckId)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.addedAt, addedAt) || other.addedAt == addedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,cardPrint,language,foil,condition,location,page,quantity,status,askingPrice,const DeepCollectionEquality().hash(_sellOn),deckId,notes,addedAt);
}

@override
String toString() {
    return 'InventoryItem(id: $id, cardPrint: $cardPrint, language: $language, foil: $foil, condition: $condition, location: $location, page: $page, quantity: $quantity, status: $status, askingPrice: $askingPrice, sellOn: $sellOn, deckId: $deckId, notes: $notes, addedAt: $addedAt)';
}


}

/// @nodoc
abstract mixin class _$InventoryItemCopyWith<$Res> implements $InventoryItemCopyWith<$Res> {
  factory _$InventoryItemCopyWith(_InventoryItem value, $Res Function(_InventoryItem) _then) = __$InventoryItemCopyWithImpl;
@override @useResult
$Res call({
 int id, CardPrint cardPrint, CardLanguage language, bool foil, Condition condition, StorageLocation? location, int? page, int quantity, ItemStatus status, Money? askingPrice, Set<Marketplace> sellOn, int? deckId, String? notes, DateTime addedAt
});


@override $CardPrintCopyWith<$Res> get cardPrint;@override $StorageLocationCopyWith<$Res>? get location;

}
/// @nodoc
class __$InventoryItemCopyWithImpl<$Res>
    implements _$InventoryItemCopyWith<$Res> {
  __$InventoryItemCopyWithImpl(this._self, this._then);

  final _InventoryItem _self;
  final $Res Function(_InventoryItem) _then;

/// Create a copy of InventoryItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? cardPrint = null,Object? language = null,Object? foil = null,Object? condition = null,Object? location = freezed,Object? page = freezed,Object? quantity = null,Object? status = null,Object? askingPrice = freezed,Object? sellOn = null,Object? deckId = freezed,Object? notes = freezed,Object? addedAt = null,}) {
  return _then(_InventoryItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,cardPrint: null == cardPrint ? _self.cardPrint : cardPrint // ignore: cast_nullable_to_non_nullable
as CardPrint,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as CardLanguage,foil: null == foil ? _self.foil : foil // ignore: cast_nullable_to_non_nullable
as bool,condition: null == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as Condition,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as StorageLocation?,page: freezed == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ItemStatus,askingPrice: freezed == askingPrice ? _self.askingPrice : askingPrice // ignore: cast_nullable_to_non_nullable
as Money?,sellOn: null == sellOn ? _self._sellOn : sellOn // ignore: cast_nullable_to_non_nullable
as Set<Marketplace>,deckId: freezed == deckId ? _self.deckId : deckId // ignore: cast_nullable_to_non_nullable
as int?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,addedAt: null == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of InventoryItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CardPrintCopyWith<$Res> get cardPrint {
  
  return $CardPrintCopyWith<$Res>(_self.cardPrint, (value) {
    return _then(_self.copyWith(cardPrint: value));
  });
}/// Create a copy of InventoryItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StorageLocationCopyWith<$Res>? get location {
    if (_self.location == null) {
    return null;
  }

  return $StorageLocationCopyWith<$Res>(_self.location!, (value) {
    return _then(_self.copyWith(location: value));
  });
}
}


/// @nodoc
mixin _$InventoryItemDraft {

 CardPrint get cardPrint; CardLanguage get language; bool get foil; Condition get condition; int? get locationId; int? get page; int get quantity; ItemStatus get status; Money? get askingPrice; Set<Marketplace> get sellOn; int? get deckId; String? get notes;/// Se `null` il repository usa l'ora corrente.
 DateTime? get addedAt;
/// Create a copy of InventoryItemDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InventoryItemDraftCopyWith<InventoryItemDraft> get copyWith => _$InventoryItemDraftCopyWithImpl<InventoryItemDraft>(this as InventoryItemDraft, _$identity);

  /// Serializes this InventoryItemDraft to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InventoryItemDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InventoryItemDraft&&(identical(other.cardPrint, _this.cardPrint) || other.cardPrint == _this.cardPrint)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.foil, _this.foil) || other.foil == _this.foil)&&(identical(other.condition, _this.condition) || other.condition == _this.condition)&&(identical(other.locationId, _this.locationId) || other.locationId == _this.locationId)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.askingPrice, _this.askingPrice) || other.askingPrice == _this.askingPrice)&&const DeepCollectionEquality().equals(other.sellOn, _this.sellOn)&&(identical(other.deckId, _this.deckId) || other.deckId == _this.deckId)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.addedAt, _this.addedAt) || other.addedAt == _this.addedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InventoryItemDraft;
  return Object.hash(runtimeType,_this.cardPrint,_this.language,_this.foil,_this.condition,_this.locationId,_this.page,_this.quantity,_this.status,_this.askingPrice,const DeepCollectionEquality().hash(_this.sellOn),_this.deckId,_this.notes,_this.addedAt);
}

@override
String toString() {
  final _this = this as InventoryItemDraft;
  return 'InventoryItemDraft(cardPrint: ${_this.cardPrint}, language: ${_this.language}, foil: ${_this.foil}, condition: ${_this.condition}, locationId: ${_this.locationId}, page: ${_this.page}, quantity: ${_this.quantity}, status: ${_this.status}, askingPrice: ${_this.askingPrice}, sellOn: ${_this.sellOn}, deckId: ${_this.deckId}, notes: ${_this.notes}, addedAt: ${_this.addedAt})';
}


}

/// @nodoc
abstract mixin class $InventoryItemDraftCopyWith<$Res>  {
  factory $InventoryItemDraftCopyWith(InventoryItemDraft value, $Res Function(InventoryItemDraft) _then) = _$InventoryItemDraftCopyWithImpl;
@useResult
$Res call({
 CardPrint cardPrint, CardLanguage language, bool foil, Condition condition, int? locationId, int? page, int quantity, ItemStatus status, Money? askingPrice, Set<Marketplace> sellOn, int? deckId, String? notes, DateTime? addedAt
});


$CardPrintCopyWith<$Res> get cardPrint;

}
/// @nodoc
class _$InventoryItemDraftCopyWithImpl<$Res>
    implements $InventoryItemDraftCopyWith<$Res> {
  _$InventoryItemDraftCopyWithImpl(this._self, this._then);

  final InventoryItemDraft _self;
  final $Res Function(InventoryItemDraft) _then;

/// Create a copy of InventoryItemDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? cardPrint = null,Object? language = null,Object? foil = null,Object? condition = null,Object? locationId = freezed,Object? page = freezed,Object? quantity = null,Object? status = null,Object? askingPrice = freezed,Object? sellOn = null,Object? deckId = freezed,Object? notes = freezed,Object? addedAt = freezed,}) {
  return _then(InventoryItemDraft(
cardPrint: null == cardPrint ? _self.cardPrint : cardPrint // ignore: cast_nullable_to_non_nullable
as CardPrint,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as CardLanguage,foil: null == foil ? _self.foil : foil // ignore: cast_nullable_to_non_nullable
as bool,condition: null == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as Condition,locationId: freezed == locationId ? _self.locationId : locationId // ignore: cast_nullable_to_non_nullable
as int?,page: freezed == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ItemStatus,askingPrice: freezed == askingPrice ? _self.askingPrice : askingPrice // ignore: cast_nullable_to_non_nullable
as Money?,sellOn: null == sellOn ? _self.sellOn : sellOn // ignore: cast_nullable_to_non_nullable
as Set<Marketplace>,deckId: freezed == deckId ? _self.deckId : deckId // ignore: cast_nullable_to_non_nullable
as int?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,addedAt: freezed == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of InventoryItemDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CardPrintCopyWith<$Res> get cardPrint {
  
  return $CardPrintCopyWith<$Res>(_self.cardPrint, (value) {
    return _then(_self.copyWith(cardPrint: value));
  });
}
}



/// @nodoc
@JsonSerializable()

class _InventoryItemDraft extends InventoryItemDraft {
  const _InventoryItemDraft({required this.cardPrint, required this.language, this.foil = false, this.condition = Condition.nearMint, this.locationId, this.page, this.quantity = 1, required this.status, this.askingPrice,  Set<Marketplace> sellOn = kDefaultSellOn, this.deckId, this.notes, this.addedAt}): _sellOn = sellOn,super._();
  factory _InventoryItemDraft.fromJson(Map<String, dynamic> json) => _$InventoryItemDraftFromJson(json);

@override final  CardPrint cardPrint;
@override final  CardLanguage language;
@override@JsonKey() final  bool foil;
@override@JsonKey() final  Condition condition;
@override final  int? locationId;
@override final  int? page;
@override@JsonKey() final  int quantity;
@override final  ItemStatus status;
@override final  Money? askingPrice;
 final  Set<Marketplace> _sellOn;
@override@JsonKey() Set<Marketplace> get sellOn {
  if (_sellOn is EqualUnmodifiableSetView) return _sellOn;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_sellOn);
}

@override final  int? deckId;
@override final  String? notes;
/// Se `null` il repository usa l'ora corrente.
@override final  DateTime? addedAt;

/// Create a copy of InventoryItemDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InventoryItemDraftCopyWith<_InventoryItemDraft> get copyWith => __$InventoryItemDraftCopyWithImpl<_InventoryItemDraft>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InventoryItemDraftToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InventoryItemDraft&&(identical(other.cardPrint, cardPrint) || other.cardPrint == cardPrint)&&(identical(other.language, language) || other.language == language)&&(identical(other.foil, foil) || other.foil == foil)&&(identical(other.condition, condition) || other.condition == condition)&&(identical(other.locationId, locationId) || other.locationId == locationId)&&(identical(other.page, page) || other.page == page)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.status, status) || other.status == status)&&(identical(other.askingPrice, askingPrice) || other.askingPrice == askingPrice)&&const DeepCollectionEquality().equals(other.sellOn, _sellOn)&&(identical(other.deckId, deckId) || other.deckId == deckId)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.addedAt, addedAt) || other.addedAt == addedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,cardPrint,language,foil,condition,locationId,page,quantity,status,askingPrice,const DeepCollectionEquality().hash(_sellOn),deckId,notes,addedAt);
}

@override
String toString() {
    return 'InventoryItemDraft(cardPrint: $cardPrint, language: $language, foil: $foil, condition: $condition, locationId: $locationId, page: $page, quantity: $quantity, status: $status, askingPrice: $askingPrice, sellOn: $sellOn, deckId: $deckId, notes: $notes, addedAt: $addedAt)';
}


}

/// @nodoc
abstract mixin class _$InventoryItemDraftCopyWith<$Res> implements $InventoryItemDraftCopyWith<$Res> {
  factory _$InventoryItemDraftCopyWith(_InventoryItemDraft value, $Res Function(_InventoryItemDraft) _then) = __$InventoryItemDraftCopyWithImpl;
@override @useResult
$Res call({
 CardPrint cardPrint, CardLanguage language, bool foil, Condition condition, int? locationId, int? page, int quantity, ItemStatus status, Money? askingPrice, Set<Marketplace> sellOn, int? deckId, String? notes, DateTime? addedAt
});


@override $CardPrintCopyWith<$Res> get cardPrint;

}
/// @nodoc
class __$InventoryItemDraftCopyWithImpl<$Res>
    implements _$InventoryItemDraftCopyWith<$Res> {
  __$InventoryItemDraftCopyWithImpl(this._self, this._then);

  final _InventoryItemDraft _self;
  final $Res Function(_InventoryItemDraft) _then;

/// Create a copy of InventoryItemDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? cardPrint = null,Object? language = null,Object? foil = null,Object? condition = null,Object? locationId = freezed,Object? page = freezed,Object? quantity = null,Object? status = null,Object? askingPrice = freezed,Object? sellOn = null,Object? deckId = freezed,Object? notes = freezed,Object? addedAt = freezed,}) {
  return _then(_InventoryItemDraft(
cardPrint: null == cardPrint ? _self.cardPrint : cardPrint // ignore: cast_nullable_to_non_nullable
as CardPrint,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as CardLanguage,foil: null == foil ? _self.foil : foil // ignore: cast_nullable_to_non_nullable
as bool,condition: null == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as Condition,locationId: freezed == locationId ? _self.locationId : locationId // ignore: cast_nullable_to_non_nullable
as int?,page: freezed == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ItemStatus,askingPrice: freezed == askingPrice ? _self.askingPrice : askingPrice // ignore: cast_nullable_to_non_nullable
as Money?,sellOn: null == sellOn ? _self._sellOn : sellOn // ignore: cast_nullable_to_non_nullable
as Set<Marketplace>,deckId: freezed == deckId ? _self.deckId : deckId // ignore: cast_nullable_to_non_nullable
as int?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,addedAt: freezed == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of InventoryItemDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CardPrintCopyWith<$Res> get cardPrint {
  
  return $CardPrintCopyWith<$Res>(_self.cardPrint, (value) {
    return _then(_self.copyWith(cardPrint: value));
  });
}
}

/// @nodoc
mixin _$InventoryFilter {

/// `null` = tutti gli stati posseduti ([ItemStatus.owned]).
 Set<ItemStatus>? get statuses;/// Ricerca testuale su nome oracle/stampato, set, posizione.
 String get query; int? get locationId; int? get deckId;
/// Create a copy of InventoryFilter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InventoryFilterCopyWith<InventoryFilter> get copyWith => _$InventoryFilterCopyWithImpl<InventoryFilter>(this as InventoryFilter, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as InventoryFilter;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InventoryFilter&&const DeepCollectionEquality().equals(other.statuses, _this.statuses)&&(identical(other.query, _this.query) || other.query == _this.query)&&(identical(other.locationId, _this.locationId) || other.locationId == _this.locationId)&&(identical(other.deckId, _this.deckId) || other.deckId == _this.deckId));
}


@override
int get hashCode {
  final _this = this as InventoryFilter;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.statuses),_this.query,_this.locationId,_this.deckId);
}

@override
String toString() {
  final _this = this as InventoryFilter;
  return 'InventoryFilter(statuses: ${_this.statuses}, query: ${_this.query}, locationId: ${_this.locationId}, deckId: ${_this.deckId})';
}


}

/// @nodoc
abstract mixin class $InventoryFilterCopyWith<$Res>  {
  factory $InventoryFilterCopyWith(InventoryFilter value, $Res Function(InventoryFilter) _then) = _$InventoryFilterCopyWithImpl;
@useResult
$Res call({
 Set<ItemStatus>? statuses, String query, int? locationId, int? deckId
});




}
/// @nodoc
class _$InventoryFilterCopyWithImpl<$Res>
    implements $InventoryFilterCopyWith<$Res> {
  _$InventoryFilterCopyWithImpl(this._self, this._then);

  final InventoryFilter _self;
  final $Res Function(InventoryFilter) _then;

/// Create a copy of InventoryFilter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? statuses = freezed,Object? query = null,Object? locationId = freezed,Object? deckId = freezed,}) {
  return _then(InventoryFilter(
statuses: freezed == statuses ? _self.statuses : statuses // ignore: cast_nullable_to_non_nullable
as Set<ItemStatus>?,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,locationId: freezed == locationId ? _self.locationId : locationId // ignore: cast_nullable_to_non_nullable
as int?,deckId: freezed == deckId ? _self.deckId : deckId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}



/// @nodoc


class _InventoryFilter extends InventoryFilter {
  const _InventoryFilter({ Set<ItemStatus>? statuses, this.query = '', this.locationId, this.deckId}): _statuses = statuses,super._();
  

/// `null` = tutti gli stati posseduti ([ItemStatus.owned]).
 final  Set<ItemStatus>? _statuses;
/// `null` = tutti gli stati posseduti ([ItemStatus.owned]).
@override Set<ItemStatus>? get statuses {
  final value = _statuses;
  if (value == null) return null;
  if (_statuses is EqualUnmodifiableSetView) return _statuses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(value);
}

/// Ricerca testuale su nome oracle/stampato, set, posizione.
@override@JsonKey() final  String query;
@override final  int? locationId;
@override final  int? deckId;

/// Create a copy of InventoryFilter
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InventoryFilterCopyWith<_InventoryFilter> get copyWith => __$InventoryFilterCopyWithImpl<_InventoryFilter>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InventoryFilter&&const DeepCollectionEquality().equals(other.statuses, _statuses)&&(identical(other.query, query) || other.query == query)&&(identical(other.locationId, locationId) || other.locationId == locationId)&&(identical(other.deckId, deckId) || other.deckId == deckId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_statuses),query,locationId,deckId);
}

@override
String toString() {
    return 'InventoryFilter(statuses: $statuses, query: $query, locationId: $locationId, deckId: $deckId)';
}


}

/// @nodoc
abstract mixin class _$InventoryFilterCopyWith<$Res> implements $InventoryFilterCopyWith<$Res> {
  factory _$InventoryFilterCopyWith(_InventoryFilter value, $Res Function(_InventoryFilter) _then) = __$InventoryFilterCopyWithImpl;
@override @useResult
$Res call({
 Set<ItemStatus>? statuses, String query, int? locationId, int? deckId
});




}
/// @nodoc
class __$InventoryFilterCopyWithImpl<$Res>
    implements _$InventoryFilterCopyWith<$Res> {
  __$InventoryFilterCopyWithImpl(this._self, this._then);

  final _InventoryFilter _self;
  final $Res Function(_InventoryFilter) _then;

/// Create a copy of InventoryFilter
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? statuses = freezed,Object? query = null,Object? locationId = freezed,Object? deckId = freezed,}) {
  return _then(_InventoryFilter(
statuses: freezed == statuses ? _self._statuses : statuses // ignore: cast_nullable_to_non_nullable
as Set<ItemStatus>?,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,locationId: freezed == locationId ? _self.locationId : locationId // ignore: cast_nullable_to_non_nullable
as int?,deckId: freezed == deckId ? _self.deckId : deckId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$InventoryStats {

 Map<ItemStatus, int> get quantityByStatus;/// Righe distinte possedute.
 int get distinctItems;
/// Create a copy of InventoryStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InventoryStatsCopyWith<InventoryStats> get copyWith => _$InventoryStatsCopyWithImpl<InventoryStats>(this as InventoryStats, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as InventoryStats;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InventoryStats&&const DeepCollectionEquality().equals(other.quantityByStatus, _this.quantityByStatus)&&(identical(other.distinctItems, _this.distinctItems) || other.distinctItems == _this.distinctItems));
}


@override
int get hashCode {
  final _this = this as InventoryStats;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.quantityByStatus),_this.distinctItems);
}

@override
String toString() {
  final _this = this as InventoryStats;
  return 'InventoryStats(quantityByStatus: ${_this.quantityByStatus}, distinctItems: ${_this.distinctItems})';
}


}

/// @nodoc
abstract mixin class $InventoryStatsCopyWith<$Res>  {
  factory $InventoryStatsCopyWith(InventoryStats value, $Res Function(InventoryStats) _then) = _$InventoryStatsCopyWithImpl;
@useResult
$Res call({
 Map<ItemStatus, int> quantityByStatus, int distinctItems
});




}
/// @nodoc
class _$InventoryStatsCopyWithImpl<$Res>
    implements $InventoryStatsCopyWith<$Res> {
  _$InventoryStatsCopyWithImpl(this._self, this._then);

  final InventoryStats _self;
  final $Res Function(InventoryStats) _then;

/// Create a copy of InventoryStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? quantityByStatus = null,Object? distinctItems = null,}) {
  return _then(InventoryStats(
quantityByStatus: null == quantityByStatus ? _self.quantityByStatus : quantityByStatus // ignore: cast_nullable_to_non_nullable
as Map<ItemStatus, int>,distinctItems: null == distinctItems ? _self.distinctItems : distinctItems // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc


class _InventoryStats extends InventoryStats {
  const _InventoryStats({ Map<ItemStatus, int> quantityByStatus = const <ItemStatus, int>{}, this.distinctItems = 0}): _quantityByStatus = quantityByStatus,super._();
  

 final  Map<ItemStatus, int> _quantityByStatus;
@override@JsonKey() Map<ItemStatus, int> get quantityByStatus {
  if (_quantityByStatus is EqualUnmodifiableMapView) return _quantityByStatus;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_quantityByStatus);
}

/// Righe distinte possedute.
@override@JsonKey() final  int distinctItems;

/// Create a copy of InventoryStats
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InventoryStatsCopyWith<_InventoryStats> get copyWith => __$InventoryStatsCopyWithImpl<_InventoryStats>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InventoryStats&&const DeepCollectionEquality().equals(other.quantityByStatus, _quantityByStatus)&&(identical(other.distinctItems, distinctItems) || other.distinctItems == distinctItems));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_quantityByStatus),distinctItems);
}

@override
String toString() {
    return 'InventoryStats(quantityByStatus: $quantityByStatus, distinctItems: $distinctItems)';
}


}

/// @nodoc
abstract mixin class _$InventoryStatsCopyWith<$Res> implements $InventoryStatsCopyWith<$Res> {
  factory _$InventoryStatsCopyWith(_InventoryStats value, $Res Function(_InventoryStats) _then) = __$InventoryStatsCopyWithImpl;
@override @useResult
$Res call({
 Map<ItemStatus, int> quantityByStatus, int distinctItems
});




}
/// @nodoc
class __$InventoryStatsCopyWithImpl<$Res>
    implements _$InventoryStatsCopyWith<$Res> {
  __$InventoryStatsCopyWithImpl(this._self, this._then);

  final _InventoryStats _self;
  final $Res Function(_InventoryStats) _then;

/// Create a copy of InventoryStats
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? quantityByStatus = null,Object? distinctItems = null,}) {
  return _then(_InventoryStats(
quantityByStatus: null == quantityByStatus ? _self._quantityByStatus : quantityByStatus // ignore: cast_nullable_to_non_nullable
as Map<ItemStatus, int>,distinctItems: null == distinctItems ? _self.distinctItems : distinctItems // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
