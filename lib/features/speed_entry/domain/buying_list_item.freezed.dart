// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'buying_list_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BuyingListItem {

 String get id; String get name; String get unit; int get unitPriceMinor; int get qty; bool get done; String get currencyCode;
/// Create a copy of BuyingListItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BuyingListItemCopyWith<BuyingListItem> get copyWith => _$BuyingListItemCopyWithImpl<BuyingListItem>(this as BuyingListItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BuyingListItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BuyingListItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.unitPriceMinor, _this.unitPriceMinor) || other.unitPriceMinor == _this.unitPriceMinor)&&(identical(other.qty, _this.qty) || other.qty == _this.qty)&&(identical(other.done, _this.done) || other.done == _this.done)&&(identical(other.currencyCode, _this.currencyCode) || other.currencyCode == _this.currencyCode));
}


@override
int get hashCode {
  final _this = this as BuyingListItem;
  return Object.hash(runtimeType,_this.id,_this.name,_this.unit,_this.unitPriceMinor,_this.qty,_this.done,_this.currencyCode);
}

@override
String toString() {
  final _this = this as BuyingListItem;
  return 'BuyingListItem(id: ${_this.id}, name: ${_this.name}, unit: ${_this.unit}, unitPriceMinor: ${_this.unitPriceMinor}, qty: ${_this.qty}, done: ${_this.done}, currencyCode: ${_this.currencyCode})';
}


}

/// @nodoc
abstract mixin class $BuyingListItemCopyWith<$Res>  {
  factory $BuyingListItemCopyWith(BuyingListItem value, $Res Function(BuyingListItem) _then) = _$BuyingListItemCopyWithImpl;
@useResult
$Res call({
 String id, String name, String unit, int unitPriceMinor, int qty, bool done, String currencyCode
});




}
/// @nodoc
class _$BuyingListItemCopyWithImpl<$Res>
    implements $BuyingListItemCopyWith<$Res> {
  _$BuyingListItemCopyWithImpl(this._self, this._then);

  final BuyingListItem _self;
  final $Res Function(BuyingListItem) _then;

/// Create a copy of BuyingListItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? unit = null,Object? unitPriceMinor = null,Object? qty = null,Object? done = null,Object? currencyCode = null,}) {
  return _then(BuyingListItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,unitPriceMinor: null == unitPriceMinor ? _self.unitPriceMinor : unitPriceMinor // ignore: cast_nullable_to_non_nullable
as int,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as bool,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [BuyingListItem].
extension BuyingListItemPatterns on BuyingListItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BuyingListItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BuyingListItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BuyingListItem value)  $default,){
final _that = this;
switch (_that) {
case _BuyingListItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BuyingListItem value)?  $default,){
final _that = this;
switch (_that) {
case _BuyingListItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String unit,  int unitPriceMinor,  int qty,  bool done,  String currencyCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BuyingListItem() when $default != null:
return $default(_that.id,_that.name,_that.unit,_that.unitPriceMinor,_that.qty,_that.done,_that.currencyCode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String unit,  int unitPriceMinor,  int qty,  bool done,  String currencyCode)  $default,) {final _that = this;
switch (_that) {
case _BuyingListItem():
return $default(_that.id,_that.name,_that.unit,_that.unitPriceMinor,_that.qty,_that.done,_that.currencyCode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String unit,  int unitPriceMinor,  int qty,  bool done,  String currencyCode)?  $default,) {final _that = this;
switch (_that) {
case _BuyingListItem() when $default != null:
return $default(_that.id,_that.name,_that.unit,_that.unitPriceMinor,_that.qty,_that.done,_that.currencyCode);case _:
  return null;

}
}

}

/// @nodoc


class _BuyingListItem extends BuyingListItem {
  const _BuyingListItem({required this.id, required this.name, this.unit = '', required this.unitPriceMinor, this.qty = 1, this.done = false, this.currencyCode = 'BDT'}): super._();
  

@override final  String id;
@override final  String name;
@override@JsonKey() final  String unit;
@override final  int unitPriceMinor;
@override@JsonKey() final  int qty;
@override@JsonKey() final  bool done;
@override@JsonKey() final  String currencyCode;

/// Create a copy of BuyingListItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BuyingListItemCopyWith<_BuyingListItem> get copyWith => __$BuyingListItemCopyWithImpl<_BuyingListItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BuyingListItem&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.unitPriceMinor, unitPriceMinor) || other.unitPriceMinor == unitPriceMinor)&&(identical(other.qty, qty) || other.qty == qty)&&(identical(other.done, done) || other.done == done)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,unit,unitPriceMinor,qty,done,currencyCode);
}

@override
String toString() {
    return 'BuyingListItem(id: $id, name: $name, unit: $unit, unitPriceMinor: $unitPriceMinor, qty: $qty, done: $done, currencyCode: $currencyCode)';
}


}

/// @nodoc
abstract mixin class _$BuyingListItemCopyWith<$Res> implements $BuyingListItemCopyWith<$Res> {
  factory _$BuyingListItemCopyWith(_BuyingListItem value, $Res Function(_BuyingListItem) _then) = __$BuyingListItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String unit, int unitPriceMinor, int qty, bool done, String currencyCode
});




}
/// @nodoc
class __$BuyingListItemCopyWithImpl<$Res>
    implements _$BuyingListItemCopyWith<$Res> {
  __$BuyingListItemCopyWithImpl(this._self, this._then);

  final _BuyingListItem _self;
  final $Res Function(_BuyingListItem) _then;

/// Create a copy of BuyingListItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? unit = null,Object? unitPriceMinor = null,Object? qty = null,Object? done = null,Object? currencyCode = null,}) {
  return _then(_BuyingListItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,unitPriceMinor: null == unitPriceMinor ? _self.unitPriceMinor : unitPriceMinor // ignore: cast_nullable_to_non_nullable
as int,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as bool,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
