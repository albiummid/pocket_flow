// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'jewelry_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$JewelryItem {

 String get id; String get name; Metal get metal;/// `24K`, `22K`, `21K`, `18K`. Others have no factor and cannot be valued.
 String get purity;/// Gross weight in milligrams.
 int get weightMg;/// Weight of stones, which is not metal.
 int get stoneWeightMg; int? get makingChargeMinor; int? get purchasePriceMinor; DateTime? get purchasedAt; String get ownerId; String? get location; List<String> get photos; String? get model3dRef; String? get nfcTagId; String get notes;
/// Create a copy of JewelryItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JewelryItemCopyWith<JewelryItem> get copyWith => _$JewelryItemCopyWithImpl<JewelryItem>(this as JewelryItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as JewelryItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JewelryItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.metal, _this.metal) || other.metal == _this.metal)&&(identical(other.purity, _this.purity) || other.purity == _this.purity)&&(identical(other.weightMg, _this.weightMg) || other.weightMg == _this.weightMg)&&(identical(other.stoneWeightMg, _this.stoneWeightMg) || other.stoneWeightMg == _this.stoneWeightMg)&&(identical(other.makingChargeMinor, _this.makingChargeMinor) || other.makingChargeMinor == _this.makingChargeMinor)&&(identical(other.purchasePriceMinor, _this.purchasePriceMinor) || other.purchasePriceMinor == _this.purchasePriceMinor)&&(identical(other.purchasedAt, _this.purchasedAt) || other.purchasedAt == _this.purchasedAt)&&(identical(other.ownerId, _this.ownerId) || other.ownerId == _this.ownerId)&&(identical(other.location, _this.location) || other.location == _this.location)&&const DeepCollectionEquality().equals(other.photos, _this.photos)&&(identical(other.model3dRef, _this.model3dRef) || other.model3dRef == _this.model3dRef)&&(identical(other.nfcTagId, _this.nfcTagId) || other.nfcTagId == _this.nfcTagId)&&(identical(other.notes, _this.notes) || other.notes == _this.notes));
}


@override
int get hashCode {
  final _this = this as JewelryItem;
  return Object.hash(runtimeType,_this.id,_this.name,_this.metal,_this.purity,_this.weightMg,_this.stoneWeightMg,_this.makingChargeMinor,_this.purchasePriceMinor,_this.purchasedAt,_this.ownerId,_this.location,const DeepCollectionEquality().hash(_this.photos),_this.model3dRef,_this.nfcTagId,_this.notes);
}

@override
String toString() {
  final _this = this as JewelryItem;
  return 'JewelryItem(id: ${_this.id}, name: ${_this.name}, metal: ${_this.metal}, purity: ${_this.purity}, weightMg: ${_this.weightMg}, stoneWeightMg: ${_this.stoneWeightMg}, makingChargeMinor: ${_this.makingChargeMinor}, purchasePriceMinor: ${_this.purchasePriceMinor}, purchasedAt: ${_this.purchasedAt}, ownerId: ${_this.ownerId}, location: ${_this.location}, photos: ${_this.photos}, model3dRef: ${_this.model3dRef}, nfcTagId: ${_this.nfcTagId}, notes: ${_this.notes})';
}


}

/// @nodoc
abstract mixin class $JewelryItemCopyWith<$Res>  {
  factory $JewelryItemCopyWith(JewelryItem value, $Res Function(JewelryItem) _then) = _$JewelryItemCopyWithImpl;
@useResult
$Res call({
 String id, String name, Metal metal, String purity, int weightMg, int stoneWeightMg, int? makingChargeMinor, int? purchasePriceMinor, DateTime? purchasedAt, String ownerId, String? location, List<String> photos, String? model3dRef, String? nfcTagId, String notes
});




}
/// @nodoc
class _$JewelryItemCopyWithImpl<$Res>
    implements $JewelryItemCopyWith<$Res> {
  _$JewelryItemCopyWithImpl(this._self, this._then);

  final JewelryItem _self;
  final $Res Function(JewelryItem) _then;

/// Create a copy of JewelryItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? metal = null,Object? purity = null,Object? weightMg = null,Object? stoneWeightMg = null,Object? makingChargeMinor = freezed,Object? purchasePriceMinor = freezed,Object? purchasedAt = freezed,Object? ownerId = null,Object? location = freezed,Object? photos = null,Object? model3dRef = freezed,Object? nfcTagId = freezed,Object? notes = null,}) {
  return _then(JewelryItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,metal: null == metal ? _self.metal : metal // ignore: cast_nullable_to_non_nullable
as Metal,purity: null == purity ? _self.purity : purity // ignore: cast_nullable_to_non_nullable
as String,weightMg: null == weightMg ? _self.weightMg : weightMg // ignore: cast_nullable_to_non_nullable
as int,stoneWeightMg: null == stoneWeightMg ? _self.stoneWeightMg : stoneWeightMg // ignore: cast_nullable_to_non_nullable
as int,makingChargeMinor: freezed == makingChargeMinor ? _self.makingChargeMinor : makingChargeMinor // ignore: cast_nullable_to_non_nullable
as int?,purchasePriceMinor: freezed == purchasePriceMinor ? _self.purchasePriceMinor : purchasePriceMinor // ignore: cast_nullable_to_non_nullable
as int?,purchasedAt: freezed == purchasedAt ? _self.purchasedAt : purchasedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<String>,model3dRef: freezed == model3dRef ? _self.model3dRef : model3dRef // ignore: cast_nullable_to_non_nullable
as String?,nfcTagId: freezed == nfcTagId ? _self.nfcTagId : nfcTagId // ignore: cast_nullable_to_non_nullable
as String?,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [JewelryItem].
extension JewelryItemPatterns on JewelryItem {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JewelryItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JewelryItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JewelryItem value)  $default,){
final _that = this;
switch (_that) {
case _JewelryItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JewelryItem value)?  $default,){
final _that = this;
switch (_that) {
case _JewelryItem() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  Metal metal,  String purity,  int weightMg,  int stoneWeightMg,  int? makingChargeMinor,  int? purchasePriceMinor,  DateTime? purchasedAt,  String ownerId,  String? location,  List<String> photos,  String? model3dRef,  String? nfcTagId,  String notes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JewelryItem() when $default != null:
return $default(_that.id,_that.name,_that.metal,_that.purity,_that.weightMg,_that.stoneWeightMg,_that.makingChargeMinor,_that.purchasePriceMinor,_that.purchasedAt,_that.ownerId,_that.location,_that.photos,_that.model3dRef,_that.nfcTagId,_that.notes);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  Metal metal,  String purity,  int weightMg,  int stoneWeightMg,  int? makingChargeMinor,  int? purchasePriceMinor,  DateTime? purchasedAt,  String ownerId,  String? location,  List<String> photos,  String? model3dRef,  String? nfcTagId,  String notes)  $default,) {final _that = this;
switch (_that) {
case _JewelryItem():
return $default(_that.id,_that.name,_that.metal,_that.purity,_that.weightMg,_that.stoneWeightMg,_that.makingChargeMinor,_that.purchasePriceMinor,_that.purchasedAt,_that.ownerId,_that.location,_that.photos,_that.model3dRef,_that.nfcTagId,_that.notes);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  Metal metal,  String purity,  int weightMg,  int stoneWeightMg,  int? makingChargeMinor,  int? purchasePriceMinor,  DateTime? purchasedAt,  String ownerId,  String? location,  List<String> photos,  String? model3dRef,  String? nfcTagId,  String notes)?  $default,) {final _that = this;
switch (_that) {
case _JewelryItem() when $default != null:
return $default(_that.id,_that.name,_that.metal,_that.purity,_that.weightMg,_that.stoneWeightMg,_that.makingChargeMinor,_that.purchasePriceMinor,_that.purchasedAt,_that.ownerId,_that.location,_that.photos,_that.model3dRef,_that.nfcTagId,_that.notes);case _:
  return null;

}
}

}

/// @nodoc


class _JewelryItem extends JewelryItem {
  const _JewelryItem({required this.id, required this.name, required this.metal, required this.purity, required this.weightMg, this.stoneWeightMg = 0, this.makingChargeMinor, this.purchasePriceMinor, this.purchasedAt, this.ownerId = 'household', this.location,  List<String> photos = const <String>[], this.model3dRef, this.nfcTagId, this.notes = ''}): _photos = photos,super._();
  

@override final  String id;
@override final  String name;
@override final  Metal metal;
/// `24K`, `22K`, `21K`, `18K`. Others have no factor and cannot be valued.
@override final  String purity;
/// Gross weight in milligrams.
@override final  int weightMg;
/// Weight of stones, which is not metal.
@override@JsonKey() final  int stoneWeightMg;
@override final  int? makingChargeMinor;
@override final  int? purchasePriceMinor;
@override final  DateTime? purchasedAt;
@override@JsonKey() final  String ownerId;
@override final  String? location;
 final  List<String> _photos;
@override@JsonKey() List<String> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}

@override final  String? model3dRef;
@override final  String? nfcTagId;
@override@JsonKey() final  String notes;

/// Create a copy of JewelryItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JewelryItemCopyWith<_JewelryItem> get copyWith => __$JewelryItemCopyWithImpl<_JewelryItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JewelryItem&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.metal, metal) || other.metal == metal)&&(identical(other.purity, purity) || other.purity == purity)&&(identical(other.weightMg, weightMg) || other.weightMg == weightMg)&&(identical(other.stoneWeightMg, stoneWeightMg) || other.stoneWeightMg == stoneWeightMg)&&(identical(other.makingChargeMinor, makingChargeMinor) || other.makingChargeMinor == makingChargeMinor)&&(identical(other.purchasePriceMinor, purchasePriceMinor) || other.purchasePriceMinor == purchasePriceMinor)&&(identical(other.purchasedAt, purchasedAt) || other.purchasedAt == purchasedAt)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.location, location) || other.location == location)&&const DeepCollectionEquality().equals(other.photos, _photos)&&(identical(other.model3dRef, model3dRef) || other.model3dRef == model3dRef)&&(identical(other.nfcTagId, nfcTagId) || other.nfcTagId == nfcTagId)&&(identical(other.notes, notes) || other.notes == notes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,metal,purity,weightMg,stoneWeightMg,makingChargeMinor,purchasePriceMinor,purchasedAt,ownerId,location,const DeepCollectionEquality().hash(_photos),model3dRef,nfcTagId,notes);
}

@override
String toString() {
    return 'JewelryItem(id: $id, name: $name, metal: $metal, purity: $purity, weightMg: $weightMg, stoneWeightMg: $stoneWeightMg, makingChargeMinor: $makingChargeMinor, purchasePriceMinor: $purchasePriceMinor, purchasedAt: $purchasedAt, ownerId: $ownerId, location: $location, photos: $photos, model3dRef: $model3dRef, nfcTagId: $nfcTagId, notes: $notes)';
}


}

/// @nodoc
abstract mixin class _$JewelryItemCopyWith<$Res> implements $JewelryItemCopyWith<$Res> {
  factory _$JewelryItemCopyWith(_JewelryItem value, $Res Function(_JewelryItem) _then) = __$JewelryItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, Metal metal, String purity, int weightMg, int stoneWeightMg, int? makingChargeMinor, int? purchasePriceMinor, DateTime? purchasedAt, String ownerId, String? location, List<String> photos, String? model3dRef, String? nfcTagId, String notes
});




}
/// @nodoc
class __$JewelryItemCopyWithImpl<$Res>
    implements _$JewelryItemCopyWith<$Res> {
  __$JewelryItemCopyWithImpl(this._self, this._then);

  final _JewelryItem _self;
  final $Res Function(_JewelryItem) _then;

/// Create a copy of JewelryItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? metal = null,Object? purity = null,Object? weightMg = null,Object? stoneWeightMg = null,Object? makingChargeMinor = freezed,Object? purchasePriceMinor = freezed,Object? purchasedAt = freezed,Object? ownerId = null,Object? location = freezed,Object? photos = null,Object? model3dRef = freezed,Object? nfcTagId = freezed,Object? notes = null,}) {
  return _then(_JewelryItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,metal: null == metal ? _self.metal : metal // ignore: cast_nullable_to_non_nullable
as Metal,purity: null == purity ? _self.purity : purity // ignore: cast_nullable_to_non_nullable
as String,weightMg: null == weightMg ? _self.weightMg : weightMg // ignore: cast_nullable_to_non_nullable
as int,stoneWeightMg: null == stoneWeightMg ? _self.stoneWeightMg : stoneWeightMg // ignore: cast_nullable_to_non_nullable
as int,makingChargeMinor: freezed == makingChargeMinor ? _self.makingChargeMinor : makingChargeMinor // ignore: cast_nullable_to_non_nullable
as int?,purchasePriceMinor: freezed == purchasePriceMinor ? _self.purchasePriceMinor : purchasePriceMinor // ignore: cast_nullable_to_non_nullable
as int?,purchasedAt: freezed == purchasedAt ? _self.purchasedAt : purchasedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<String>,model3dRef: freezed == model3dRef ? _self.model3dRef : model3dRef // ignore: cast_nullable_to_non_nullable
as String?,nfcTagId: freezed == nfcTagId ? _self.nfcTagId : nfcTagId // ignore: cast_nullable_to_non_nullable
as String?,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
