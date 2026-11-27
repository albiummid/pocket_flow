// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'gold_rate.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GoldRate {

 String get id; Metal get metal; int get ratePerGramMinor; String get currencyCode; DateTime get updatedAt;
/// Create a copy of GoldRate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GoldRateCopyWith<GoldRate> get copyWith => _$GoldRateCopyWithImpl<GoldRate>(this as GoldRate, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GoldRate;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GoldRate&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.metal, _this.metal) || other.metal == _this.metal)&&(identical(other.ratePerGramMinor, _this.ratePerGramMinor) || other.ratePerGramMinor == _this.ratePerGramMinor)&&(identical(other.currencyCode, _this.currencyCode) || other.currencyCode == _this.currencyCode)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}


@override
int get hashCode {
  final _this = this as GoldRate;
  return Object.hash(runtimeType,_this.id,_this.metal,_this.ratePerGramMinor,_this.currencyCode,_this.updatedAt);
}

@override
String toString() {
  final _this = this as GoldRate;
  return 'GoldRate(id: ${_this.id}, metal: ${_this.metal}, ratePerGramMinor: ${_this.ratePerGramMinor}, currencyCode: ${_this.currencyCode}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $GoldRateCopyWith<$Res>  {
  factory $GoldRateCopyWith(GoldRate value, $Res Function(GoldRate) _then) = _$GoldRateCopyWithImpl;
@useResult
$Res call({
 String id, Metal metal, int ratePerGramMinor, String currencyCode, DateTime updatedAt
});




}
/// @nodoc
class _$GoldRateCopyWithImpl<$Res>
    implements $GoldRateCopyWith<$Res> {
  _$GoldRateCopyWithImpl(this._self, this._then);

  final GoldRate _self;
  final $Res Function(GoldRate) _then;

/// Create a copy of GoldRate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? metal = null,Object? ratePerGramMinor = null,Object? currencyCode = null,Object? updatedAt = null,}) {
  return _then(GoldRate(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,metal: null == metal ? _self.metal : metal // ignore: cast_nullable_to_non_nullable
as Metal,ratePerGramMinor: null == ratePerGramMinor ? _self.ratePerGramMinor : ratePerGramMinor // ignore: cast_nullable_to_non_nullable
as int,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [GoldRate].
extension GoldRatePatterns on GoldRate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GoldRate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GoldRate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GoldRate value)  $default,){
final _that = this;
switch (_that) {
case _GoldRate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GoldRate value)?  $default,){
final _that = this;
switch (_that) {
case _GoldRate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  Metal metal,  int ratePerGramMinor,  String currencyCode,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GoldRate() when $default != null:
return $default(_that.id,_that.metal,_that.ratePerGramMinor,_that.currencyCode,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  Metal metal,  int ratePerGramMinor,  String currencyCode,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _GoldRate():
return $default(_that.id,_that.metal,_that.ratePerGramMinor,_that.currencyCode,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  Metal metal,  int ratePerGramMinor,  String currencyCode,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _GoldRate() when $default != null:
return $default(_that.id,_that.metal,_that.ratePerGramMinor,_that.currencyCode,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc


class _GoldRate extends GoldRate {
  const _GoldRate({required this.id, required this.metal, required this.ratePerGramMinor, this.currencyCode = 'BDT', required this.updatedAt}): super._();
  

@override final  String id;
@override final  Metal metal;
@override final  int ratePerGramMinor;
@override@JsonKey() final  String currencyCode;
@override final  DateTime updatedAt;

/// Create a copy of GoldRate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GoldRateCopyWith<_GoldRate> get copyWith => __$GoldRateCopyWithImpl<_GoldRate>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GoldRate&&(identical(other.id, id) || other.id == id)&&(identical(other.metal, metal) || other.metal == metal)&&(identical(other.ratePerGramMinor, ratePerGramMinor) || other.ratePerGramMinor == ratePerGramMinor)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,metal,ratePerGramMinor,currencyCode,updatedAt);
}

@override
String toString() {
    return 'GoldRate(id: $id, metal: $metal, ratePerGramMinor: $ratePerGramMinor, currencyCode: $currencyCode, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$GoldRateCopyWith<$Res> implements $GoldRateCopyWith<$Res> {
  factory _$GoldRateCopyWith(_GoldRate value, $Res Function(_GoldRate) _then) = __$GoldRateCopyWithImpl;
@override @useResult
$Res call({
 String id, Metal metal, int ratePerGramMinor, String currencyCode, DateTime updatedAt
});




}
/// @nodoc
class __$GoldRateCopyWithImpl<$Res>
    implements _$GoldRateCopyWith<$Res> {
  __$GoldRateCopyWithImpl(this._self, this._then);

  final _GoldRate _self;
  final $Res Function(_GoldRate) _then;

/// Create a copy of GoldRate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? metal = null,Object? ratePerGramMinor = null,Object? currencyCode = null,Object? updatedAt = null,}) {
  return _then(_GoldRate(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,metal: null == metal ? _self.metal : metal // ignore: cast_nullable_to_non_nullable
as Metal,ratePerGramMinor: null == ratePerGramMinor ? _self.ratePerGramMinor : ratePerGramMinor // ignore: cast_nullable_to_non_nullable
as int,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
