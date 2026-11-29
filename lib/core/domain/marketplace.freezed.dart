// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'marketplace.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Listing {

 int get id; int get inventoryItemId; Marketplace get marketplace;/// Prezzo unitario.
 Money get price; int get quantity; ListingStatus get status;/// Id del product su CardTrader (o riferimento export per Cardmarket).
 String? get externalId; String? get errorMessage; DateTime get createdAt; DateTime get updatedAt;
/// Create a copy of Listing
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListingCopyWith<Listing> get copyWith => _$ListingCopyWithImpl<Listing>(this as Listing, _$identity);

  /// Serializes this Listing to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Listing;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Listing&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.inventoryItemId, _this.inventoryItemId) || other.inventoryItemId == _this.inventoryItemId)&&(identical(other.marketplace, _this.marketplace) || other.marketplace == _this.marketplace)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.externalId, _this.externalId) || other.externalId == _this.externalId)&&(identical(other.errorMessage, _this.errorMessage) || other.errorMessage == _this.errorMessage)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Listing;
  return Object.hash(runtimeType,_this.id,_this.inventoryItemId,_this.marketplace,_this.price,_this.quantity,_this.status,_this.externalId,_this.errorMessage,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as Listing;
  return 'Listing(id: ${_this.id}, inventoryItemId: ${_this.inventoryItemId}, marketplace: ${_this.marketplace}, price: ${_this.price}, quantity: ${_this.quantity}, status: ${_this.status}, externalId: ${_this.externalId}, errorMessage: ${_this.errorMessage}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $ListingCopyWith<$Res>  {
  factory $ListingCopyWith(Listing value, $Res Function(Listing) _then) = _$ListingCopyWithImpl;
@useResult
$Res call({
 int id, int inventoryItemId, Marketplace marketplace, Money price, int quantity, ListingStatus status, String? externalId, String? errorMessage, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class _$ListingCopyWithImpl<$Res>
    implements $ListingCopyWith<$Res> {
  _$ListingCopyWithImpl(this._self, this._then);

  final Listing _self;
  final $Res Function(Listing) _then;

/// Create a copy of Listing
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? inventoryItemId = null,Object? marketplace = null,Object? price = null,Object? quantity = null,Object? status = null,Object? externalId = freezed,Object? errorMessage = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(Listing(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,inventoryItemId: null == inventoryItemId ? _self.inventoryItemId : inventoryItemId // ignore: cast_nullable_to_non_nullable
as int,marketplace: null == marketplace ? _self.marketplace : marketplace // ignore: cast_nullable_to_non_nullable
as Marketplace,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as Money,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ListingStatus,externalId: freezed == externalId ? _self.externalId : externalId // ignore: cast_nullable_to_non_nullable
as String?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _Listing implements Listing {
  const _Listing({required this.id, required this.inventoryItemId, required this.marketplace, required this.price, this.quantity = 1, this.status = ListingStatus.draft, this.externalId, this.errorMessage, required this.createdAt, required this.updatedAt});
  factory _Listing.fromJson(Map<String, dynamic> json) => _$ListingFromJson(json);

@override final  int id;
@override final  int inventoryItemId;
@override final  Marketplace marketplace;
/// Prezzo unitario.
@override final  Money price;
@override@JsonKey() final  int quantity;
@override@JsonKey() final  ListingStatus status;
/// Id del product su CardTrader (o riferimento export per Cardmarket).
@override final  String? externalId;
@override final  String? errorMessage;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;

/// Create a copy of Listing
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListingCopyWith<_Listing> get copyWith => __$ListingCopyWithImpl<_Listing>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ListingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Listing&&(identical(other.id, id) || other.id == id)&&(identical(other.inventoryItemId, inventoryItemId) || other.inventoryItemId == inventoryItemId)&&(identical(other.marketplace, marketplace) || other.marketplace == marketplace)&&(identical(other.price, price) || other.price == price)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.status, status) || other.status == status)&&(identical(other.externalId, externalId) || other.externalId == externalId)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,inventoryItemId,marketplace,price,quantity,status,externalId,errorMessage,createdAt,updatedAt);
}

@override
String toString() {
    return 'Listing(id: $id, inventoryItemId: $inventoryItemId, marketplace: $marketplace, price: $price, quantity: $quantity, status: $status, externalId: $externalId, errorMessage: $errorMessage, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$ListingCopyWith<$Res> implements $ListingCopyWith<$Res> {
  factory _$ListingCopyWith(_Listing value, $Res Function(_Listing) _then) = __$ListingCopyWithImpl;
@override @useResult
$Res call({
 int id, int inventoryItemId, Marketplace marketplace, Money price, int quantity, ListingStatus status, String? externalId, String? errorMessage, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class __$ListingCopyWithImpl<$Res>
    implements _$ListingCopyWith<$Res> {
  __$ListingCopyWithImpl(this._self, this._then);

  final _Listing _self;
  final $Res Function(_Listing) _then;

/// Create a copy of Listing
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? inventoryItemId = null,Object? marketplace = null,Object? price = null,Object? quantity = null,Object? status = null,Object? externalId = freezed,Object? errorMessage = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_Listing(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,inventoryItemId: null == inventoryItemId ? _self.inventoryItemId : inventoryItemId // ignore: cast_nullable_to_non_nullable
as int,marketplace: null == marketplace ? _self.marketplace : marketplace // ignore: cast_nullable_to_non_nullable
as Marketplace,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as Money,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ListingStatus,externalId: freezed == externalId ? _self.externalId : externalId // ignore: cast_nullable_to_non_nullable
as String?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$ListingRequest {

 int get inventoryItemId; CardPrint get cardPrint; CardLanguage get language; bool get foil; Condition get condition; int get quantity;/// Prezzo unitario.
 Money get price;
/// Create a copy of ListingRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListingRequestCopyWith<ListingRequest> get copyWith => _$ListingRequestCopyWithImpl<ListingRequest>(this as ListingRequest, _$identity);

  /// Serializes this ListingRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ListingRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListingRequest&&(identical(other.inventoryItemId, _this.inventoryItemId) || other.inventoryItemId == _this.inventoryItemId)&&(identical(other.cardPrint, _this.cardPrint) || other.cardPrint == _this.cardPrint)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.foil, _this.foil) || other.foil == _this.foil)&&(identical(other.condition, _this.condition) || other.condition == _this.condition)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.price, _this.price) || other.price == _this.price));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ListingRequest;
  return Object.hash(runtimeType,_this.inventoryItemId,_this.cardPrint,_this.language,_this.foil,_this.condition,_this.quantity,_this.price);
}

@override
String toString() {
  final _this = this as ListingRequest;
  return 'ListingRequest(inventoryItemId: ${_this.inventoryItemId}, cardPrint: ${_this.cardPrint}, language: ${_this.language}, foil: ${_this.foil}, condition: ${_this.condition}, quantity: ${_this.quantity}, price: ${_this.price})';
}


}

/// @nodoc
abstract mixin class $ListingRequestCopyWith<$Res>  {
  factory $ListingRequestCopyWith(ListingRequest value, $Res Function(ListingRequest) _then) = _$ListingRequestCopyWithImpl;
@useResult
$Res call({
 int inventoryItemId, CardPrint cardPrint, CardLanguage language, bool foil, Condition condition, int quantity, Money price
});


$CardPrintCopyWith<$Res> get cardPrint;

}
/// @nodoc
class _$ListingRequestCopyWithImpl<$Res>
    implements $ListingRequestCopyWith<$Res> {
  _$ListingRequestCopyWithImpl(this._self, this._then);

  final ListingRequest _self;
  final $Res Function(ListingRequest) _then;

/// Create a copy of ListingRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? inventoryItemId = null,Object? cardPrint = null,Object? language = null,Object? foil = null,Object? condition = null,Object? quantity = null,Object? price = null,}) {
  return _then(ListingRequest(
inventoryItemId: null == inventoryItemId ? _self.inventoryItemId : inventoryItemId // ignore: cast_nullable_to_non_nullable
as int,cardPrint: null == cardPrint ? _self.cardPrint : cardPrint // ignore: cast_nullable_to_non_nullable
as CardPrint,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as CardLanguage,foil: null == foil ? _self.foil : foil // ignore: cast_nullable_to_non_nullable
as bool,condition: null == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as Condition,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as Money,
  ));
}
/// Create a copy of ListingRequest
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

class _ListingRequest implements ListingRequest {
  const _ListingRequest({required this.inventoryItemId, required this.cardPrint, required this.language, this.foil = false, required this.condition, required this.quantity, required this.price});
  factory _ListingRequest.fromJson(Map<String, dynamic> json) => _$ListingRequestFromJson(json);

@override final  int inventoryItemId;
@override final  CardPrint cardPrint;
@override final  CardLanguage language;
@override@JsonKey() final  bool foil;
@override final  Condition condition;
@override final  int quantity;
/// Prezzo unitario.
@override final  Money price;

/// Create a copy of ListingRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListingRequestCopyWith<_ListingRequest> get copyWith => __$ListingRequestCopyWithImpl<_ListingRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ListingRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListingRequest&&(identical(other.inventoryItemId, inventoryItemId) || other.inventoryItemId == inventoryItemId)&&(identical(other.cardPrint, cardPrint) || other.cardPrint == cardPrint)&&(identical(other.language, language) || other.language == language)&&(identical(other.foil, foil) || other.foil == foil)&&(identical(other.condition, condition) || other.condition == condition)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.price, price) || other.price == price));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,inventoryItemId,cardPrint,language,foil,condition,quantity,price);
}

@override
String toString() {
    return 'ListingRequest(inventoryItemId: $inventoryItemId, cardPrint: $cardPrint, language: $language, foil: $foil, condition: $condition, quantity: $quantity, price: $price)';
}


}

/// @nodoc
abstract mixin class _$ListingRequestCopyWith<$Res> implements $ListingRequestCopyWith<$Res> {
  factory _$ListingRequestCopyWith(_ListingRequest value, $Res Function(_ListingRequest) _then) = __$ListingRequestCopyWithImpl;
@override @useResult
$Res call({
 int inventoryItemId, CardPrint cardPrint, CardLanguage language, bool foil, Condition condition, int quantity, Money price
});


@override $CardPrintCopyWith<$Res> get cardPrint;

}
/// @nodoc
class __$ListingRequestCopyWithImpl<$Res>
    implements _$ListingRequestCopyWith<$Res> {
  __$ListingRequestCopyWithImpl(this._self, this._then);

  final _ListingRequest _self;
  final $Res Function(_ListingRequest) _then;

/// Create a copy of ListingRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? inventoryItemId = null,Object? cardPrint = null,Object? language = null,Object? foil = null,Object? condition = null,Object? quantity = null,Object? price = null,}) {
  return _then(_ListingRequest(
inventoryItemId: null == inventoryItemId ? _self.inventoryItemId : inventoryItemId // ignore: cast_nullable_to_non_nullable
as int,cardPrint: null == cardPrint ? _self.cardPrint : cardPrint // ignore: cast_nullable_to_non_nullable
as CardPrint,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as CardLanguage,foil: null == foil ? _self.foil : foil // ignore: cast_nullable_to_non_nullable
as bool,condition: null == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as Condition,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as Money,
  ));
}

/// Create a copy of ListingRequest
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
mixin _$ListingResult {

 ListingRequest get request; bool get success; String? get externalId; String? get errorMessage;
/// Create a copy of ListingResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListingResultCopyWith<ListingResult> get copyWith => _$ListingResultCopyWithImpl<ListingResult>(this as ListingResult, _$identity);

  /// Serializes this ListingResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ListingResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListingResult&&(identical(other.request, _this.request) || other.request == _this.request)&&(identical(other.success, _this.success) || other.success == _this.success)&&(identical(other.externalId, _this.externalId) || other.externalId == _this.externalId)&&(identical(other.errorMessage, _this.errorMessage) || other.errorMessage == _this.errorMessage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ListingResult;
  return Object.hash(runtimeType,_this.request,_this.success,_this.externalId,_this.errorMessage);
}

@override
String toString() {
  final _this = this as ListingResult;
  return 'ListingResult(request: ${_this.request}, success: ${_this.success}, externalId: ${_this.externalId}, errorMessage: ${_this.errorMessage})';
}


}

/// @nodoc
abstract mixin class $ListingResultCopyWith<$Res>  {
  factory $ListingResultCopyWith(ListingResult value, $Res Function(ListingResult) _then) = _$ListingResultCopyWithImpl;
@useResult
$Res call({
 ListingRequest request, bool success, String? externalId, String? errorMessage
});


$ListingRequestCopyWith<$Res> get request;

}
/// @nodoc
class _$ListingResultCopyWithImpl<$Res>
    implements $ListingResultCopyWith<$Res> {
  _$ListingResultCopyWithImpl(this._self, this._then);

  final ListingResult _self;
  final $Res Function(ListingResult) _then;

/// Create a copy of ListingResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? request = null,Object? success = null,Object? externalId = freezed,Object? errorMessage = freezed,}) {
  return _then(ListingResult(
request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as ListingRequest,success: null == success ? _self.success : success // ignore: cast_nullable_to_non_nullable
as bool,externalId: freezed == externalId ? _self.externalId : externalId // ignore: cast_nullable_to_non_nullable
as String?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of ListingResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ListingRequestCopyWith<$Res> get request {
  
  return $ListingRequestCopyWith<$Res>(_self.request, (value) {
    return _then(_self.copyWith(request: value));
  });
}
}



/// @nodoc
@JsonSerializable()

class _ListingResult implements ListingResult {
  const _ListingResult({required this.request, required this.success, this.externalId, this.errorMessage});
  factory _ListingResult.fromJson(Map<String, dynamic> json) => _$ListingResultFromJson(json);

@override final  ListingRequest request;
@override final  bool success;
@override final  String? externalId;
@override final  String? errorMessage;

/// Create a copy of ListingResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListingResultCopyWith<_ListingResult> get copyWith => __$ListingResultCopyWithImpl<_ListingResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ListingResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListingResult&&(identical(other.request, request) || other.request == request)&&(identical(other.success, success) || other.success == success)&&(identical(other.externalId, externalId) || other.externalId == externalId)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,request,success,externalId,errorMessage);
}

@override
String toString() {
    return 'ListingResult(request: $request, success: $success, externalId: $externalId, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$ListingResultCopyWith<$Res> implements $ListingResultCopyWith<$Res> {
  factory _$ListingResultCopyWith(_ListingResult value, $Res Function(_ListingResult) _then) = __$ListingResultCopyWithImpl;
@override @useResult
$Res call({
 ListingRequest request, bool success, String? externalId, String? errorMessage
});


@override $ListingRequestCopyWith<$Res> get request;

}
/// @nodoc
class __$ListingResultCopyWithImpl<$Res>
    implements _$ListingResultCopyWith<$Res> {
  __$ListingResultCopyWithImpl(this._self, this._then);

  final _ListingResult _self;
  final $Res Function(_ListingResult) _then;

/// Create a copy of ListingResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? request = null,Object? success = null,Object? externalId = freezed,Object? errorMessage = freezed,}) {
  return _then(_ListingResult(
request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as ListingRequest,success: null == success ? _self.success : success // ignore: cast_nullable_to_non_nullable
as bool,externalId: freezed == externalId ? _self.externalId : externalId // ignore: cast_nullable_to_non_nullable
as String?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of ListingResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ListingRequestCopyWith<$Res> get request {
  
  return $ListingRequestCopyWith<$Res>(_self.request, (value) {
    return _then(_self.copyWith(request: value));
  });
}
}


/// @nodoc
mixin _$ListingPreview {

 Marketplace get marketplace; List<ListingRequest> get requests;/// Payload esatto che verrebbe inviato (JSON indentato).
 String get payload; List<String> get warnings;
/// Create a copy of ListingPreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListingPreviewCopyWith<ListingPreview> get copyWith => _$ListingPreviewCopyWithImpl<ListingPreview>(this as ListingPreview, _$identity);

  /// Serializes this ListingPreview to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ListingPreview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListingPreview&&(identical(other.marketplace, _this.marketplace) || other.marketplace == _this.marketplace)&&const DeepCollectionEquality().equals(other.requests, _this.requests)&&(identical(other.payload, _this.payload) || other.payload == _this.payload)&&const DeepCollectionEquality().equals(other.warnings, _this.warnings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ListingPreview;
  return Object.hash(runtimeType,_this.marketplace,const DeepCollectionEquality().hash(_this.requests),_this.payload,const DeepCollectionEquality().hash(_this.warnings));
}

@override
String toString() {
  final _this = this as ListingPreview;
  return 'ListingPreview(marketplace: ${_this.marketplace}, requests: ${_this.requests}, payload: ${_this.payload}, warnings: ${_this.warnings})';
}


}

/// @nodoc
abstract mixin class $ListingPreviewCopyWith<$Res>  {
  factory $ListingPreviewCopyWith(ListingPreview value, $Res Function(ListingPreview) _then) = _$ListingPreviewCopyWithImpl;
@useResult
$Res call({
 Marketplace marketplace, List<ListingRequest> requests, String payload, List<String> warnings
});




}
/// @nodoc
class _$ListingPreviewCopyWithImpl<$Res>
    implements $ListingPreviewCopyWith<$Res> {
  _$ListingPreviewCopyWithImpl(this._self, this._then);

  final ListingPreview _self;
  final $Res Function(ListingPreview) _then;

/// Create a copy of ListingPreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? marketplace = null,Object? requests = null,Object? payload = null,Object? warnings = null,}) {
  return _then(ListingPreview(
marketplace: null == marketplace ? _self.marketplace : marketplace // ignore: cast_nullable_to_non_nullable
as Marketplace,requests: null == requests ? _self.requests : requests // ignore: cast_nullable_to_non_nullable
as List<ListingRequest>,payload: null == payload ? _self.payload : payload // ignore: cast_nullable_to_non_nullable
as String,warnings: null == warnings ? _self.warnings : warnings // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _ListingPreview implements ListingPreview {
  const _ListingPreview({required this.marketplace, required  List<ListingRequest> requests, required this.payload,  List<String> warnings = const <String>[]}): _requests = requests,_warnings = warnings;
  factory _ListingPreview.fromJson(Map<String, dynamic> json) => _$ListingPreviewFromJson(json);

@override final  Marketplace marketplace;
 final  List<ListingRequest> _requests;
@override List<ListingRequest> get requests {
  if (_requests is EqualUnmodifiableListView) return _requests;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_requests);
}

/// Payload esatto che verrebbe inviato (JSON indentato).
@override final  String payload;
 final  List<String> _warnings;
@override@JsonKey() List<String> get warnings {
  if (_warnings is EqualUnmodifiableListView) return _warnings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_warnings);
}


/// Create a copy of ListingPreview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListingPreviewCopyWith<_ListingPreview> get copyWith => __$ListingPreviewCopyWithImpl<_ListingPreview>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ListingPreviewToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListingPreview&&(identical(other.marketplace, marketplace) || other.marketplace == marketplace)&&const DeepCollectionEquality().equals(other.requests, _requests)&&(identical(other.payload, payload) || other.payload == payload)&&const DeepCollectionEquality().equals(other.warnings, _warnings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,marketplace,const DeepCollectionEquality().hash(_requests),payload,const DeepCollectionEquality().hash(_warnings));
}

@override
String toString() {
    return 'ListingPreview(marketplace: $marketplace, requests: $requests, payload: $payload, warnings: $warnings)';
}


}

/// @nodoc
abstract mixin class _$ListingPreviewCopyWith<$Res> implements $ListingPreviewCopyWith<$Res> {
  factory _$ListingPreviewCopyWith(_ListingPreview value, $Res Function(_ListingPreview) _then) = __$ListingPreviewCopyWithImpl;
@override @useResult
$Res call({
 Marketplace marketplace, List<ListingRequest> requests, String payload, List<String> warnings
});




}
/// @nodoc
class __$ListingPreviewCopyWithImpl<$Res>
    implements _$ListingPreviewCopyWith<$Res> {
  __$ListingPreviewCopyWithImpl(this._self, this._then);

  final _ListingPreview _self;
  final $Res Function(_ListingPreview) _then;

/// Create a copy of ListingPreview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? marketplace = null,Object? requests = null,Object? payload = null,Object? warnings = null,}) {
  return _then(_ListingPreview(
marketplace: null == marketplace ? _self.marketplace : marketplace // ignore: cast_nullable_to_non_nullable
as Marketplace,requests: null == requests ? _self._requests : requests // ignore: cast_nullable_to_non_nullable
as List<ListingRequest>,payload: null == payload ? _self.payload : payload // ignore: cast_nullable_to_non_nullable
as String,warnings: null == warnings ? _self._warnings : warnings // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$ExportFile {

 String get fileName; String get mimeType; String get content; int get rowCount;
/// Create a copy of ExportFile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportFileCopyWith<ExportFile> get copyWith => _$ExportFileCopyWithImpl<ExportFile>(this as ExportFile, _$identity);

  /// Serializes this ExportFile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExportFile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportFile&&(identical(other.fileName, _this.fileName) || other.fileName == _this.fileName)&&(identical(other.mimeType, _this.mimeType) || other.mimeType == _this.mimeType)&&(identical(other.content, _this.content) || other.content == _this.content)&&(identical(other.rowCount, _this.rowCount) || other.rowCount == _this.rowCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExportFile;
  return Object.hash(runtimeType,_this.fileName,_this.mimeType,_this.content,_this.rowCount);
}

@override
String toString() {
  final _this = this as ExportFile;
  return 'ExportFile(fileName: ${_this.fileName}, mimeType: ${_this.mimeType}, content: ${_this.content}, rowCount: ${_this.rowCount})';
}


}

/// @nodoc
abstract mixin class $ExportFileCopyWith<$Res>  {
  factory $ExportFileCopyWith(ExportFile value, $Res Function(ExportFile) _then) = _$ExportFileCopyWithImpl;
@useResult
$Res call({
 String fileName, String mimeType, String content, int rowCount
});




}
/// @nodoc
class _$ExportFileCopyWithImpl<$Res>
    implements $ExportFileCopyWith<$Res> {
  _$ExportFileCopyWithImpl(this._self, this._then);

  final ExportFile _self;
  final $Res Function(ExportFile) _then;

/// Create a copy of ExportFile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fileName = null,Object? mimeType = null,Object? content = null,Object? rowCount = null,}) {
  return _then(ExportFile(
fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,mimeType: null == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,rowCount: null == rowCount ? _self.rowCount : rowCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _ExportFile implements ExportFile {
  const _ExportFile({required this.fileName, required this.mimeType, required this.content, this.rowCount = 0});
  factory _ExportFile.fromJson(Map<String, dynamic> json) => _$ExportFileFromJson(json);

@override final  String fileName;
@override final  String mimeType;
@override final  String content;
@override@JsonKey() final  int rowCount;

/// Create a copy of ExportFile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExportFileCopyWith<_ExportFile> get copyWith => __$ExportFileCopyWithImpl<_ExportFile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExportFileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExportFile&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.mimeType, mimeType) || other.mimeType == mimeType)&&(identical(other.content, content) || other.content == content)&&(identical(other.rowCount, rowCount) || other.rowCount == rowCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,fileName,mimeType,content,rowCount);
}

@override
String toString() {
    return 'ExportFile(fileName: $fileName, mimeType: $mimeType, content: $content, rowCount: $rowCount)';
}


}

/// @nodoc
abstract mixin class _$ExportFileCopyWith<$Res> implements $ExportFileCopyWith<$Res> {
  factory _$ExportFileCopyWith(_ExportFile value, $Res Function(_ExportFile) _then) = __$ExportFileCopyWithImpl;
@override @useResult
$Res call({
 String fileName, String mimeType, String content, int rowCount
});




}
/// @nodoc
class __$ExportFileCopyWithImpl<$Res>
    implements _$ExportFileCopyWith<$Res> {
  __$ExportFileCopyWithImpl(this._self, this._then);

  final _ExportFile _self;
  final $Res Function(_ExportFile) _then;

/// Create a copy of ExportFile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fileName = null,Object? mimeType = null,Object? content = null,Object? rowCount = null,}) {
  return _then(_ExportFile(
fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,mimeType: null == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,rowCount: null == rowCount ? _self.rowCount : rowCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$SellPlanLine {

 InventoryItem get item;/// Prezzo unitario proposto (strategia o prezzo personalizzato).
 Money get unitPrice;/// Copie effettivamente pubblicabili (al netto della protezione mazzi).
 int get sellableQuantity;/// Copie della riga trattenute per i mazzi protetti
/// (`item.quantity - sellableQuantity` per le righe `toSell`/`bulk`).
 int get reservedQuantity;/// Mazzi che trattengono copie di questa riga (anche se solo in parte).
 List<String> get reservedForDecks; bool get customPrice;/// Valorizzato solo quando la riga è **interamente** esclusa
/// ("Esclusa – Serve ad X"): riga `inDeck` o tutte le copie trattenute.
 String? get excludedForDeck;
/// Create a copy of SellPlanLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SellPlanLineCopyWith<SellPlanLine> get copyWith => _$SellPlanLineCopyWithImpl<SellPlanLine>(this as SellPlanLine, _$identity);

  /// Serializes this SellPlanLine to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SellPlanLine;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SellPlanLine&&(identical(other.item, _this.item) || other.item == _this.item)&&(identical(other.unitPrice, _this.unitPrice) || other.unitPrice == _this.unitPrice)&&(identical(other.sellableQuantity, _this.sellableQuantity) || other.sellableQuantity == _this.sellableQuantity)&&(identical(other.reservedQuantity, _this.reservedQuantity) || other.reservedQuantity == _this.reservedQuantity)&&const DeepCollectionEquality().equals(other.reservedForDecks, _this.reservedForDecks)&&(identical(other.customPrice, _this.customPrice) || other.customPrice == _this.customPrice)&&(identical(other.excludedForDeck, _this.excludedForDeck) || other.excludedForDeck == _this.excludedForDeck));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SellPlanLine;
  return Object.hash(runtimeType,_this.item,_this.unitPrice,_this.sellableQuantity,_this.reservedQuantity,const DeepCollectionEquality().hash(_this.reservedForDecks),_this.customPrice,_this.excludedForDeck);
}

@override
String toString() {
  final _this = this as SellPlanLine;
  return 'SellPlanLine(item: ${_this.item}, unitPrice: ${_this.unitPrice}, sellableQuantity: ${_this.sellableQuantity}, reservedQuantity: ${_this.reservedQuantity}, reservedForDecks: ${_this.reservedForDecks}, customPrice: ${_this.customPrice}, excludedForDeck: ${_this.excludedForDeck})';
}


}

/// @nodoc
abstract mixin class $SellPlanLineCopyWith<$Res>  {
  factory $SellPlanLineCopyWith(SellPlanLine value, $Res Function(SellPlanLine) _then) = _$SellPlanLineCopyWithImpl;
@useResult
$Res call({
 InventoryItem item, Money unitPrice, int sellableQuantity, int reservedQuantity, List<String> reservedForDecks, bool customPrice, String? excludedForDeck
});


$InventoryItemCopyWith<$Res> get item;

}
/// @nodoc
class _$SellPlanLineCopyWithImpl<$Res>
    implements $SellPlanLineCopyWith<$Res> {
  _$SellPlanLineCopyWithImpl(this._self, this._then);

  final SellPlanLine _self;
  final $Res Function(SellPlanLine) _then;

/// Create a copy of SellPlanLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? item = null,Object? unitPrice = null,Object? sellableQuantity = null,Object? reservedQuantity = null,Object? reservedForDecks = null,Object? customPrice = null,Object? excludedForDeck = freezed,}) {
  return _then(SellPlanLine(
item: null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as InventoryItem,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as Money,sellableQuantity: null == sellableQuantity ? _self.sellableQuantity : sellableQuantity // ignore: cast_nullable_to_non_nullable
as int,reservedQuantity: null == reservedQuantity ? _self.reservedQuantity : reservedQuantity // ignore: cast_nullable_to_non_nullable
as int,reservedForDecks: null == reservedForDecks ? _self.reservedForDecks : reservedForDecks // ignore: cast_nullable_to_non_nullable
as List<String>,customPrice: null == customPrice ? _self.customPrice : customPrice // ignore: cast_nullable_to_non_nullable
as bool,excludedForDeck: freezed == excludedForDeck ? _self.excludedForDeck : excludedForDeck // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of SellPlanLine
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InventoryItemCopyWith<$Res> get item {
  
  return $InventoryItemCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}
}



/// @nodoc
@JsonSerializable()

class _SellPlanLine extends SellPlanLine {
  const _SellPlanLine({required this.item, required this.unitPrice, required this.sellableQuantity, this.reservedQuantity = 0,  List<String> reservedForDecks = const <String>[], this.customPrice = false, this.excludedForDeck}): _reservedForDecks = reservedForDecks,super._();
  factory _SellPlanLine.fromJson(Map<String, dynamic> json) => _$SellPlanLineFromJson(json);

@override final  InventoryItem item;
/// Prezzo unitario proposto (strategia o prezzo personalizzato).
@override final  Money unitPrice;
/// Copie effettivamente pubblicabili (al netto della protezione mazzi).
@override final  int sellableQuantity;
/// Copie della riga trattenute per i mazzi protetti
/// (`item.quantity - sellableQuantity` per le righe `toSell`/`bulk`).
@override@JsonKey() final  int reservedQuantity;
/// Mazzi che trattengono copie di questa riga (anche se solo in parte).
 final  List<String> _reservedForDecks;
/// Mazzi che trattengono copie di questa riga (anche se solo in parte).
@override@JsonKey() List<String> get reservedForDecks {
  if (_reservedForDecks is EqualUnmodifiableListView) return _reservedForDecks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reservedForDecks);
}

@override@JsonKey() final  bool customPrice;
/// Valorizzato solo quando la riga è **interamente** esclusa
/// ("Esclusa – Serve ad X"): riga `inDeck` o tutte le copie trattenute.
@override final  String? excludedForDeck;

/// Create a copy of SellPlanLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SellPlanLineCopyWith<_SellPlanLine> get copyWith => __$SellPlanLineCopyWithImpl<_SellPlanLine>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SellPlanLineToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SellPlanLine&&(identical(other.item, item) || other.item == item)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.sellableQuantity, sellableQuantity) || other.sellableQuantity == sellableQuantity)&&(identical(other.reservedQuantity, reservedQuantity) || other.reservedQuantity == reservedQuantity)&&const DeepCollectionEquality().equals(other.reservedForDecks, _reservedForDecks)&&(identical(other.customPrice, customPrice) || other.customPrice == customPrice)&&(identical(other.excludedForDeck, excludedForDeck) || other.excludedForDeck == excludedForDeck));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,item,unitPrice,sellableQuantity,reservedQuantity,const DeepCollectionEquality().hash(_reservedForDecks),customPrice,excludedForDeck);
}

@override
String toString() {
    return 'SellPlanLine(item: $item, unitPrice: $unitPrice, sellableQuantity: $sellableQuantity, reservedQuantity: $reservedQuantity, reservedForDecks: $reservedForDecks, customPrice: $customPrice, excludedForDeck: $excludedForDeck)';
}


}

/// @nodoc
abstract mixin class _$SellPlanLineCopyWith<$Res> implements $SellPlanLineCopyWith<$Res> {
  factory _$SellPlanLineCopyWith(_SellPlanLine value, $Res Function(_SellPlanLine) _then) = __$SellPlanLineCopyWithImpl;
@override @useResult
$Res call({
 InventoryItem item, Money unitPrice, int sellableQuantity, int reservedQuantity, List<String> reservedForDecks, bool customPrice, String? excludedForDeck
});


@override $InventoryItemCopyWith<$Res> get item;

}
/// @nodoc
class __$SellPlanLineCopyWithImpl<$Res>
    implements _$SellPlanLineCopyWith<$Res> {
  __$SellPlanLineCopyWithImpl(this._self, this._then);

  final _SellPlanLine _self;
  final $Res Function(_SellPlanLine) _then;

/// Create a copy of SellPlanLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? item = null,Object? unitPrice = null,Object? sellableQuantity = null,Object? reservedQuantity = null,Object? reservedForDecks = null,Object? customPrice = null,Object? excludedForDeck = freezed,}) {
  return _then(_SellPlanLine(
item: null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as InventoryItem,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as Money,sellableQuantity: null == sellableQuantity ? _self.sellableQuantity : sellableQuantity // ignore: cast_nullable_to_non_nullable
as int,reservedQuantity: null == reservedQuantity ? _self.reservedQuantity : reservedQuantity // ignore: cast_nullable_to_non_nullable
as int,reservedForDecks: null == reservedForDecks ? _self._reservedForDecks : reservedForDecks // ignore: cast_nullable_to_non_nullable
as List<String>,customPrice: null == customPrice ? _self.customPrice : customPrice // ignore: cast_nullable_to_non_nullable
as bool,excludedForDeck: freezed == excludedForDeck ? _self.excludedForDeck : excludedForDeck // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of SellPlanLine
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InventoryItemCopyWith<$Res> get item {
  
  return $InventoryItemCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}
}


/// @nodoc
mixin _$SellPlan {

 PricingStrategy get strategy; List<SellPlanLine> get lines;/// Carte raggruppate nel "Lotto bulk" (sotto soglia, es. 0,10 €).
 List<SellPlanLine> get bulkLines; Money get bulkThreshold; Money get total; Money get estimatedNet;
/// Create a copy of SellPlan
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SellPlanCopyWith<SellPlan> get copyWith => _$SellPlanCopyWithImpl<SellPlan>(this as SellPlan, _$identity);

  /// Serializes this SellPlan to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SellPlan;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SellPlan&&(identical(other.strategy, _this.strategy) || other.strategy == _this.strategy)&&const DeepCollectionEquality().equals(other.lines, _this.lines)&&const DeepCollectionEquality().equals(other.bulkLines, _this.bulkLines)&&(identical(other.bulkThreshold, _this.bulkThreshold) || other.bulkThreshold == _this.bulkThreshold)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.estimatedNet, _this.estimatedNet) || other.estimatedNet == _this.estimatedNet));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SellPlan;
  return Object.hash(runtimeType,_this.strategy,const DeepCollectionEquality().hash(_this.lines),const DeepCollectionEquality().hash(_this.bulkLines),_this.bulkThreshold,_this.total,_this.estimatedNet);
}

@override
String toString() {
  final _this = this as SellPlan;
  return 'SellPlan(strategy: ${_this.strategy}, lines: ${_this.lines}, bulkLines: ${_this.bulkLines}, bulkThreshold: ${_this.bulkThreshold}, total: ${_this.total}, estimatedNet: ${_this.estimatedNet})';
}


}

/// @nodoc
abstract mixin class $SellPlanCopyWith<$Res>  {
  factory $SellPlanCopyWith(SellPlan value, $Res Function(SellPlan) _then) = _$SellPlanCopyWithImpl;
@useResult
$Res call({
 PricingStrategy strategy, List<SellPlanLine> lines, List<SellPlanLine> bulkLines, Money bulkThreshold, Money total, Money estimatedNet
});




}
/// @nodoc
class _$SellPlanCopyWithImpl<$Res>
    implements $SellPlanCopyWith<$Res> {
  _$SellPlanCopyWithImpl(this._self, this._then);

  final SellPlan _self;
  final $Res Function(SellPlan) _then;

/// Create a copy of SellPlan
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? strategy = null,Object? lines = null,Object? bulkLines = null,Object? bulkThreshold = null,Object? total = null,Object? estimatedNet = null,}) {
  return _then(SellPlan(
strategy: null == strategy ? _self.strategy : strategy // ignore: cast_nullable_to_non_nullable
as PricingStrategy,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<SellPlanLine>,bulkLines: null == bulkLines ? _self.bulkLines : bulkLines // ignore: cast_nullable_to_non_nullable
as List<SellPlanLine>,bulkThreshold: null == bulkThreshold ? _self.bulkThreshold : bulkThreshold // ignore: cast_nullable_to_non_nullable
as Money,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as Money,estimatedNet: null == estimatedNet ? _self.estimatedNet : estimatedNet // ignore: cast_nullable_to_non_nullable
as Money,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _SellPlan extends SellPlan {
  const _SellPlan({required this.strategy,  List<SellPlanLine> lines = const <SellPlanLine>[],  List<SellPlanLine> bulkLines = const <SellPlanLine>[], this.bulkThreshold = const Money(10), required this.total, required this.estimatedNet}): _lines = lines,_bulkLines = bulkLines,super._();
  factory _SellPlan.fromJson(Map<String, dynamic> json) => _$SellPlanFromJson(json);

@override final  PricingStrategy strategy;
 final  List<SellPlanLine> _lines;
@override@JsonKey() List<SellPlanLine> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}

/// Carte raggruppate nel "Lotto bulk" (sotto soglia, es. 0,10 €).
 final  List<SellPlanLine> _bulkLines;
/// Carte raggruppate nel "Lotto bulk" (sotto soglia, es. 0,10 €).
@override@JsonKey() List<SellPlanLine> get bulkLines {
  if (_bulkLines is EqualUnmodifiableListView) return _bulkLines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_bulkLines);
}

@override@JsonKey() final  Money bulkThreshold;
@override final  Money total;
@override final  Money estimatedNet;

/// Create a copy of SellPlan
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SellPlanCopyWith<_SellPlan> get copyWith => __$SellPlanCopyWithImpl<_SellPlan>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SellPlanToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SellPlan&&(identical(other.strategy, strategy) || other.strategy == strategy)&&const DeepCollectionEquality().equals(other.lines, _lines)&&const DeepCollectionEquality().equals(other.bulkLines, _bulkLines)&&(identical(other.bulkThreshold, bulkThreshold) || other.bulkThreshold == bulkThreshold)&&(identical(other.total, total) || other.total == total)&&(identical(other.estimatedNet, estimatedNet) || other.estimatedNet == estimatedNet));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,strategy,const DeepCollectionEquality().hash(_lines),const DeepCollectionEquality().hash(_bulkLines),bulkThreshold,total,estimatedNet);
}

@override
String toString() {
    return 'SellPlan(strategy: $strategy, lines: $lines, bulkLines: $bulkLines, bulkThreshold: $bulkThreshold, total: $total, estimatedNet: $estimatedNet)';
}


}

/// @nodoc
abstract mixin class _$SellPlanCopyWith<$Res> implements $SellPlanCopyWith<$Res> {
  factory _$SellPlanCopyWith(_SellPlan value, $Res Function(_SellPlan) _then) = __$SellPlanCopyWithImpl;
@override @useResult
$Res call({
 PricingStrategy strategy, List<SellPlanLine> lines, List<SellPlanLine> bulkLines, Money bulkThreshold, Money total, Money estimatedNet
});




}
/// @nodoc
class __$SellPlanCopyWithImpl<$Res>
    implements _$SellPlanCopyWith<$Res> {
  __$SellPlanCopyWithImpl(this._self, this._then);

  final _SellPlan _self;
  final $Res Function(_SellPlan) _then;

/// Create a copy of SellPlan
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? strategy = null,Object? lines = null,Object? bulkLines = null,Object? bulkThreshold = null,Object? total = null,Object? estimatedNet = null,}) {
  return _then(_SellPlan(
strategy: null == strategy ? _self.strategy : strategy // ignore: cast_nullable_to_non_nullable
as PricingStrategy,lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<SellPlanLine>,bulkLines: null == bulkLines ? _self._bulkLines : bulkLines // ignore: cast_nullable_to_non_nullable
as List<SellPlanLine>,bulkThreshold: null == bulkThreshold ? _self.bulkThreshold : bulkThreshold // ignore: cast_nullable_to_non_nullable
as Money,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as Money,estimatedNet: null == estimatedNet ? _self.estimatedNet : estimatedNet // ignore: cast_nullable_to_non_nullable
as Money,
  ));
}


}


/// @nodoc
mixin _$SaleEvent {

 int get id; Marketplace get marketplace; String? get externalOrderId; int? get inventoryItemId; String get cardName; int get quantity; Money? get unitPrice; DateTime get soldAt;/// `true` quando l'utente ha rimosso la copia dall'altro marketplace.
 bool get resolved;
/// Create a copy of SaleEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SaleEventCopyWith<SaleEvent> get copyWith => _$SaleEventCopyWithImpl<SaleEvent>(this as SaleEvent, _$identity);

  /// Serializes this SaleEvent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SaleEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SaleEvent&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.marketplace, _this.marketplace) || other.marketplace == _this.marketplace)&&(identical(other.externalOrderId, _this.externalOrderId) || other.externalOrderId == _this.externalOrderId)&&(identical(other.inventoryItemId, _this.inventoryItemId) || other.inventoryItemId == _this.inventoryItemId)&&(identical(other.cardName, _this.cardName) || other.cardName == _this.cardName)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.unitPrice, _this.unitPrice) || other.unitPrice == _this.unitPrice)&&(identical(other.soldAt, _this.soldAt) || other.soldAt == _this.soldAt)&&(identical(other.resolved, _this.resolved) || other.resolved == _this.resolved));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SaleEvent;
  return Object.hash(runtimeType,_this.id,_this.marketplace,_this.externalOrderId,_this.inventoryItemId,_this.cardName,_this.quantity,_this.unitPrice,_this.soldAt,_this.resolved);
}

@override
String toString() {
  final _this = this as SaleEvent;
  return 'SaleEvent(id: ${_this.id}, marketplace: ${_this.marketplace}, externalOrderId: ${_this.externalOrderId}, inventoryItemId: ${_this.inventoryItemId}, cardName: ${_this.cardName}, quantity: ${_this.quantity}, unitPrice: ${_this.unitPrice}, soldAt: ${_this.soldAt}, resolved: ${_this.resolved})';
}


}

/// @nodoc
abstract mixin class $SaleEventCopyWith<$Res>  {
  factory $SaleEventCopyWith(SaleEvent value, $Res Function(SaleEvent) _then) = _$SaleEventCopyWithImpl;
@useResult
$Res call({
 int id, Marketplace marketplace, String? externalOrderId, int? inventoryItemId, String cardName, int quantity, Money? unitPrice, DateTime soldAt, bool resolved
});




}
/// @nodoc
class _$SaleEventCopyWithImpl<$Res>
    implements $SaleEventCopyWith<$Res> {
  _$SaleEventCopyWithImpl(this._self, this._then);

  final SaleEvent _self;
  final $Res Function(SaleEvent) _then;

/// Create a copy of SaleEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? marketplace = null,Object? externalOrderId = freezed,Object? inventoryItemId = freezed,Object? cardName = null,Object? quantity = null,Object? unitPrice = freezed,Object? soldAt = null,Object? resolved = null,}) {
  return _then(SaleEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,marketplace: null == marketplace ? _self.marketplace : marketplace // ignore: cast_nullable_to_non_nullable
as Marketplace,externalOrderId: freezed == externalOrderId ? _self.externalOrderId : externalOrderId // ignore: cast_nullable_to_non_nullable
as String?,inventoryItemId: freezed == inventoryItemId ? _self.inventoryItemId : inventoryItemId // ignore: cast_nullable_to_non_nullable
as int?,cardName: null == cardName ? _self.cardName : cardName // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,unitPrice: freezed == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as Money?,soldAt: null == soldAt ? _self.soldAt : soldAt // ignore: cast_nullable_to_non_nullable
as DateTime,resolved: null == resolved ? _self.resolved : resolved // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _SaleEvent implements SaleEvent {
  const _SaleEvent({required this.id, required this.marketplace, this.externalOrderId, this.inventoryItemId, required this.cardName, this.quantity = 1, this.unitPrice, required this.soldAt, this.resolved = false});
  factory _SaleEvent.fromJson(Map<String, dynamic> json) => _$SaleEventFromJson(json);

@override final  int id;
@override final  Marketplace marketplace;
@override final  String? externalOrderId;
@override final  int? inventoryItemId;
@override final  String cardName;
@override@JsonKey() final  int quantity;
@override final  Money? unitPrice;
@override final  DateTime soldAt;
/// `true` quando l'utente ha rimosso la copia dall'altro marketplace.
@override@JsonKey() final  bool resolved;

/// Create a copy of SaleEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SaleEventCopyWith<_SaleEvent> get copyWith => __$SaleEventCopyWithImpl<_SaleEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SaleEventToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SaleEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.marketplace, marketplace) || other.marketplace == marketplace)&&(identical(other.externalOrderId, externalOrderId) || other.externalOrderId == externalOrderId)&&(identical(other.inventoryItemId, inventoryItemId) || other.inventoryItemId == inventoryItemId)&&(identical(other.cardName, cardName) || other.cardName == cardName)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.soldAt, soldAt) || other.soldAt == soldAt)&&(identical(other.resolved, resolved) || other.resolved == resolved));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,marketplace,externalOrderId,inventoryItemId,cardName,quantity,unitPrice,soldAt,resolved);
}

@override
String toString() {
    return 'SaleEvent(id: $id, marketplace: $marketplace, externalOrderId: $externalOrderId, inventoryItemId: $inventoryItemId, cardName: $cardName, quantity: $quantity, unitPrice: $unitPrice, soldAt: $soldAt, resolved: $resolved)';
}


}

/// @nodoc
abstract mixin class _$SaleEventCopyWith<$Res> implements $SaleEventCopyWith<$Res> {
  factory _$SaleEventCopyWith(_SaleEvent value, $Res Function(_SaleEvent) _then) = __$SaleEventCopyWithImpl;
@override @useResult
$Res call({
 int id, Marketplace marketplace, String? externalOrderId, int? inventoryItemId, String cardName, int quantity, Money? unitPrice, DateTime soldAt, bool resolved
});




}
/// @nodoc
class __$SaleEventCopyWithImpl<$Res>
    implements _$SaleEventCopyWith<$Res> {
  __$SaleEventCopyWithImpl(this._self, this._then);

  final _SaleEvent _self;
  final $Res Function(_SaleEvent) _then;

/// Create a copy of SaleEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? marketplace = null,Object? externalOrderId = freezed,Object? inventoryItemId = freezed,Object? cardName = null,Object? quantity = null,Object? unitPrice = freezed,Object? soldAt = null,Object? resolved = null,}) {
  return _then(_SaleEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,marketplace: null == marketplace ? _self.marketplace : marketplace // ignore: cast_nullable_to_non_nullable
as Marketplace,externalOrderId: freezed == externalOrderId ? _self.externalOrderId : externalOrderId // ignore: cast_nullable_to_non_nullable
as String?,inventoryItemId: freezed == inventoryItemId ? _self.inventoryItemId : inventoryItemId // ignore: cast_nullable_to_non_nullable
as int?,cardName: null == cardName ? _self.cardName : cardName // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,unitPrice: freezed == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as Money?,soldAt: null == soldAt ? _self.soldAt : soldAt // ignore: cast_nullable_to_non_nullable
as DateTime,resolved: null == resolved ? _self.resolved : resolved // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$MarketplaceOrder {

 String get externalId; Marketplace get marketplace; DateTime get createdAt; List<OrderLine> get lines;
/// Create a copy of MarketplaceOrder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MarketplaceOrderCopyWith<MarketplaceOrder> get copyWith => _$MarketplaceOrderCopyWithImpl<MarketplaceOrder>(this as MarketplaceOrder, _$identity);

  /// Serializes this MarketplaceOrder to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MarketplaceOrder;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MarketplaceOrder&&(identical(other.externalId, _this.externalId) || other.externalId == _this.externalId)&&(identical(other.marketplace, _this.marketplace) || other.marketplace == _this.marketplace)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&const DeepCollectionEquality().equals(other.lines, _this.lines));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MarketplaceOrder;
  return Object.hash(runtimeType,_this.externalId,_this.marketplace,_this.createdAt,const DeepCollectionEquality().hash(_this.lines));
}

@override
String toString() {
  final _this = this as MarketplaceOrder;
  return 'MarketplaceOrder(externalId: ${_this.externalId}, marketplace: ${_this.marketplace}, createdAt: ${_this.createdAt}, lines: ${_this.lines})';
}


}

/// @nodoc
abstract mixin class $MarketplaceOrderCopyWith<$Res>  {
  factory $MarketplaceOrderCopyWith(MarketplaceOrder value, $Res Function(MarketplaceOrder) _then) = _$MarketplaceOrderCopyWithImpl;
@useResult
$Res call({
 String externalId, Marketplace marketplace, DateTime createdAt, List<OrderLine> lines
});




}
/// @nodoc
class _$MarketplaceOrderCopyWithImpl<$Res>
    implements $MarketplaceOrderCopyWith<$Res> {
  _$MarketplaceOrderCopyWithImpl(this._self, this._then);

  final MarketplaceOrder _self;
  final $Res Function(MarketplaceOrder) _then;

/// Create a copy of MarketplaceOrder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? externalId = null,Object? marketplace = null,Object? createdAt = null,Object? lines = null,}) {
  return _then(MarketplaceOrder(
externalId: null == externalId ? _self.externalId : externalId // ignore: cast_nullable_to_non_nullable
as String,marketplace: null == marketplace ? _self.marketplace : marketplace // ignore: cast_nullable_to_non_nullable
as Marketplace,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<OrderLine>,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _MarketplaceOrder implements MarketplaceOrder {
  const _MarketplaceOrder({required this.externalId, required this.marketplace, required this.createdAt,  List<OrderLine> lines = const <OrderLine>[]}): _lines = lines;
  factory _MarketplaceOrder.fromJson(Map<String, dynamic> json) => _$MarketplaceOrderFromJson(json);

@override final  String externalId;
@override final  Marketplace marketplace;
@override final  DateTime createdAt;
 final  List<OrderLine> _lines;
@override@JsonKey() List<OrderLine> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}


/// Create a copy of MarketplaceOrder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MarketplaceOrderCopyWith<_MarketplaceOrder> get copyWith => __$MarketplaceOrderCopyWithImpl<_MarketplaceOrder>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MarketplaceOrderToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MarketplaceOrder&&(identical(other.externalId, externalId) || other.externalId == externalId)&&(identical(other.marketplace, marketplace) || other.marketplace == marketplace)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&const DeepCollectionEquality().equals(other.lines, _lines));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,externalId,marketplace,createdAt,const DeepCollectionEquality().hash(_lines));
}

@override
String toString() {
    return 'MarketplaceOrder(externalId: $externalId, marketplace: $marketplace, createdAt: $createdAt, lines: $lines)';
}


}

/// @nodoc
abstract mixin class _$MarketplaceOrderCopyWith<$Res> implements $MarketplaceOrderCopyWith<$Res> {
  factory _$MarketplaceOrderCopyWith(_MarketplaceOrder value, $Res Function(_MarketplaceOrder) _then) = __$MarketplaceOrderCopyWithImpl;
@override @useResult
$Res call({
 String externalId, Marketplace marketplace, DateTime createdAt, List<OrderLine> lines
});




}
/// @nodoc
class __$MarketplaceOrderCopyWithImpl<$Res>
    implements _$MarketplaceOrderCopyWith<$Res> {
  __$MarketplaceOrderCopyWithImpl(this._self, this._then);

  final _MarketplaceOrder _self;
  final $Res Function(_MarketplaceOrder) _then;

/// Create a copy of MarketplaceOrder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? externalId = null,Object? marketplace = null,Object? createdAt = null,Object? lines = null,}) {
  return _then(_MarketplaceOrder(
externalId: null == externalId ? _self.externalId : externalId // ignore: cast_nullable_to_non_nullable
as String,marketplace: null == marketplace ? _self.marketplace : marketplace // ignore: cast_nullable_to_non_nullable
as Marketplace,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<OrderLine>,
  ));
}


}


/// @nodoc
mixin _$OrderLine {

 String get cardName; String? get scryfallId; int? get blueprintId;/// Id del product venduto (corrisponde a `Listing.externalId`).
 String? get externalProductId; int get quantity; Money? get unitPrice;
/// Create a copy of OrderLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderLineCopyWith<OrderLine> get copyWith => _$OrderLineCopyWithImpl<OrderLine>(this as OrderLine, _$identity);

  /// Serializes this OrderLine to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrderLine;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderLine&&(identical(other.cardName, _this.cardName) || other.cardName == _this.cardName)&&(identical(other.scryfallId, _this.scryfallId) || other.scryfallId == _this.scryfallId)&&(identical(other.blueprintId, _this.blueprintId) || other.blueprintId == _this.blueprintId)&&(identical(other.externalProductId, _this.externalProductId) || other.externalProductId == _this.externalProductId)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.unitPrice, _this.unitPrice) || other.unitPrice == _this.unitPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrderLine;
  return Object.hash(runtimeType,_this.cardName,_this.scryfallId,_this.blueprintId,_this.externalProductId,_this.quantity,_this.unitPrice);
}

@override
String toString() {
  final _this = this as OrderLine;
  return 'OrderLine(cardName: ${_this.cardName}, scryfallId: ${_this.scryfallId}, blueprintId: ${_this.blueprintId}, externalProductId: ${_this.externalProductId}, quantity: ${_this.quantity}, unitPrice: ${_this.unitPrice})';
}


}

/// @nodoc
abstract mixin class $OrderLineCopyWith<$Res>  {
  factory $OrderLineCopyWith(OrderLine value, $Res Function(OrderLine) _then) = _$OrderLineCopyWithImpl;
@useResult
$Res call({
 String cardName, String? scryfallId, int? blueprintId, String? externalProductId, int quantity, Money? unitPrice
});




}
/// @nodoc
class _$OrderLineCopyWithImpl<$Res>
    implements $OrderLineCopyWith<$Res> {
  _$OrderLineCopyWithImpl(this._self, this._then);

  final OrderLine _self;
  final $Res Function(OrderLine) _then;

/// Create a copy of OrderLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? cardName = null,Object? scryfallId = freezed,Object? blueprintId = freezed,Object? externalProductId = freezed,Object? quantity = null,Object? unitPrice = freezed,}) {
  return _then(OrderLine(
cardName: null == cardName ? _self.cardName : cardName // ignore: cast_nullable_to_non_nullable
as String,scryfallId: freezed == scryfallId ? _self.scryfallId : scryfallId // ignore: cast_nullable_to_non_nullable
as String?,blueprintId: freezed == blueprintId ? _self.blueprintId : blueprintId // ignore: cast_nullable_to_non_nullable
as int?,externalProductId: freezed == externalProductId ? _self.externalProductId : externalProductId // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,unitPrice: freezed == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as Money?,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _OrderLine implements OrderLine {
  const _OrderLine({required this.cardName, this.scryfallId, this.blueprintId, this.externalProductId, this.quantity = 1, this.unitPrice});
  factory _OrderLine.fromJson(Map<String, dynamic> json) => _$OrderLineFromJson(json);

@override final  String cardName;
@override final  String? scryfallId;
@override final  int? blueprintId;
/// Id del product venduto (corrisponde a `Listing.externalId`).
@override final  String? externalProductId;
@override@JsonKey() final  int quantity;
@override final  Money? unitPrice;

/// Create a copy of OrderLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderLineCopyWith<_OrderLine> get copyWith => __$OrderLineCopyWithImpl<_OrderLine>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderLineToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderLine&&(identical(other.cardName, cardName) || other.cardName == cardName)&&(identical(other.scryfallId, scryfallId) || other.scryfallId == scryfallId)&&(identical(other.blueprintId, blueprintId) || other.blueprintId == blueprintId)&&(identical(other.externalProductId, externalProductId) || other.externalProductId == externalProductId)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,cardName,scryfallId,blueprintId,externalProductId,quantity,unitPrice);
}

@override
String toString() {
    return 'OrderLine(cardName: $cardName, scryfallId: $scryfallId, blueprintId: $blueprintId, externalProductId: $externalProductId, quantity: $quantity, unitPrice: $unitPrice)';
}


}

/// @nodoc
abstract mixin class _$OrderLineCopyWith<$Res> implements $OrderLineCopyWith<$Res> {
  factory _$OrderLineCopyWith(_OrderLine value, $Res Function(_OrderLine) _then) = __$OrderLineCopyWithImpl;
@override @useResult
$Res call({
 String cardName, String? scryfallId, int? blueprintId, String? externalProductId, int quantity, Money? unitPrice
});




}
/// @nodoc
class __$OrderLineCopyWithImpl<$Res>
    implements _$OrderLineCopyWith<$Res> {
  __$OrderLineCopyWithImpl(this._self, this._then);

  final _OrderLine _self;
  final $Res Function(_OrderLine) _then;

/// Create a copy of OrderLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? cardName = null,Object? scryfallId = freezed,Object? blueprintId = freezed,Object? externalProductId = freezed,Object? quantity = null,Object? unitPrice = freezed,}) {
  return _then(_OrderLine(
cardName: null == cardName ? _self.cardName : cardName // ignore: cast_nullable_to_non_nullable
as String,scryfallId: freezed == scryfallId ? _self.scryfallId : scryfallId // ignore: cast_nullable_to_non_nullable
as String?,blueprintId: freezed == blueprintId ? _self.blueprintId : blueprintId // ignore: cast_nullable_to_non_nullable
as int?,externalProductId: freezed == externalProductId ? _self.externalProductId : externalProductId // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,unitPrice: freezed == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as Money?,
  ));
}


}


/// @nodoc
mixin _$CardTraderAccount {

 int get id; String get username; String? get email;
/// Create a copy of CardTraderAccount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CardTraderAccountCopyWith<CardTraderAccount> get copyWith => _$CardTraderAccountCopyWithImpl<CardTraderAccount>(this as CardTraderAccount, _$identity);

  /// Serializes this CardTraderAccount to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CardTraderAccount;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CardTraderAccount&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.email, _this.email) || other.email == _this.email));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CardTraderAccount;
  return Object.hash(runtimeType,_this.id,_this.username,_this.email);
}

@override
String toString() {
  final _this = this as CardTraderAccount;
  return 'CardTraderAccount(id: ${_this.id}, username: ${_this.username}, email: ${_this.email})';
}


}

/// @nodoc
abstract mixin class $CardTraderAccountCopyWith<$Res>  {
  factory $CardTraderAccountCopyWith(CardTraderAccount value, $Res Function(CardTraderAccount) _then) = _$CardTraderAccountCopyWithImpl;
@useResult
$Res call({
 int id, String username, String? email
});




}
/// @nodoc
class _$CardTraderAccountCopyWithImpl<$Res>
    implements $CardTraderAccountCopyWith<$Res> {
  _$CardTraderAccountCopyWithImpl(this._self, this._then);

  final CardTraderAccount _self;
  final $Res Function(CardTraderAccount) _then;

/// Create a copy of CardTraderAccount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? username = null,Object? email = freezed,}) {
  return _then(CardTraderAccount(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}



/// @nodoc
@JsonSerializable()

class _CardTraderAccount implements CardTraderAccount {
  const _CardTraderAccount({required this.id, required this.username, this.email});
  factory _CardTraderAccount.fromJson(Map<String, dynamic> json) => _$CardTraderAccountFromJson(json);

@override final  int id;
@override final  String username;
@override final  String? email;

/// Create a copy of CardTraderAccount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CardTraderAccountCopyWith<_CardTraderAccount> get copyWith => __$CardTraderAccountCopyWithImpl<_CardTraderAccount>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CardTraderAccountToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CardTraderAccount&&(identical(other.id, id) || other.id == id)&&(identical(other.username, username) || other.username == username)&&(identical(other.email, email) || other.email == email));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,username,email);
}

@override
String toString() {
    return 'CardTraderAccount(id: $id, username: $username, email: $email)';
}


}

/// @nodoc
abstract mixin class _$CardTraderAccountCopyWith<$Res> implements $CardTraderAccountCopyWith<$Res> {
  factory _$CardTraderAccountCopyWith(_CardTraderAccount value, $Res Function(_CardTraderAccount) _then) = __$CardTraderAccountCopyWithImpl;
@override @useResult
$Res call({
 int id, String username, String? email
});




}
/// @nodoc
class __$CardTraderAccountCopyWithImpl<$Res>
    implements _$CardTraderAccountCopyWith<$Res> {
  __$CardTraderAccountCopyWithImpl(this._self, this._then);

  final _CardTraderAccount _self;
  final $Res Function(_CardTraderAccount) _then;

/// Create a copy of CardTraderAccount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? username = null,Object? email = freezed,}) {
  return _then(_CardTraderAccount(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
