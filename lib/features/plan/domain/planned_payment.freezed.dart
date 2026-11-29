// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'planned_payment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlannedPayment {

 String get id; String get title; TransactionKind get kind; int get amountMinor; String get currencyCode; String get accountId; String? get categoryId; DateTime get dueDate; RepeatRule get repeat; bool get autoRecord; List<int> get remindOffsets; PlannedStatus get status; DateTime? get paidAt;
/// Create a copy of PlannedPayment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlannedPaymentCopyWith<PlannedPayment> get copyWith => _$PlannedPaymentCopyWithImpl<PlannedPayment>(this as PlannedPayment, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlannedPayment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlannedPayment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.amountMinor, _this.amountMinor) || other.amountMinor == _this.amountMinor)&&(identical(other.currencyCode, _this.currencyCode) || other.currencyCode == _this.currencyCode)&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.dueDate, _this.dueDate) || other.dueDate == _this.dueDate)&&(identical(other.repeat, _this.repeat) || other.repeat == _this.repeat)&&(identical(other.autoRecord, _this.autoRecord) || other.autoRecord == _this.autoRecord)&&const DeepCollectionEquality().equals(other.remindOffsets, _this.remindOffsets)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.paidAt, _this.paidAt) || other.paidAt == _this.paidAt));
}


@override
int get hashCode {
  final _this = this as PlannedPayment;
  return Object.hash(runtimeType,_this.id,_this.title,_this.kind,_this.amountMinor,_this.currencyCode,_this.accountId,_this.categoryId,_this.dueDate,_this.repeat,_this.autoRecord,const DeepCollectionEquality().hash(_this.remindOffsets),_this.status,_this.paidAt);
}

@override
String toString() {
  final _this = this as PlannedPayment;
  return 'PlannedPayment(id: ${_this.id}, title: ${_this.title}, kind: ${_this.kind}, amountMinor: ${_this.amountMinor}, currencyCode: ${_this.currencyCode}, accountId: ${_this.accountId}, categoryId: ${_this.categoryId}, dueDate: ${_this.dueDate}, repeat: ${_this.repeat}, autoRecord: ${_this.autoRecord}, remindOffsets: ${_this.remindOffsets}, status: ${_this.status}, paidAt: ${_this.paidAt})';
}


}

/// @nodoc
abstract mixin class $PlannedPaymentCopyWith<$Res>  {
  factory $PlannedPaymentCopyWith(PlannedPayment value, $Res Function(PlannedPayment) _then) = _$PlannedPaymentCopyWithImpl;
@useResult
$Res call({
 String id, String title, TransactionKind kind, int amountMinor, String currencyCode, String accountId, String? categoryId, DateTime dueDate, RepeatRule repeat, bool autoRecord, List<int> remindOffsets, PlannedStatus status, DateTime? paidAt
});




}
/// @nodoc
class _$PlannedPaymentCopyWithImpl<$Res>
    implements $PlannedPaymentCopyWith<$Res> {
  _$PlannedPaymentCopyWithImpl(this._self, this._then);

  final PlannedPayment _self;
  final $Res Function(PlannedPayment) _then;

/// Create a copy of PlannedPayment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? kind = null,Object? amountMinor = null,Object? currencyCode = null,Object? accountId = null,Object? categoryId = freezed,Object? dueDate = null,Object? repeat = null,Object? autoRecord = null,Object? remindOffsets = null,Object? status = null,Object? paidAt = freezed,}) {
  return _then(PlannedPayment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as TransactionKind,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,dueDate: null == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime,repeat: null == repeat ? _self.repeat : repeat // ignore: cast_nullable_to_non_nullable
as RepeatRule,autoRecord: null == autoRecord ? _self.autoRecord : autoRecord // ignore: cast_nullable_to_non_nullable
as bool,remindOffsets: null == remindOffsets ? _self.remindOffsets : remindOffsets // ignore: cast_nullable_to_non_nullable
as List<int>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PlannedStatus,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [PlannedPayment].
extension PlannedPaymentPatterns on PlannedPayment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlannedPayment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlannedPayment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlannedPayment value)  $default,){
final _that = this;
switch (_that) {
case _PlannedPayment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlannedPayment value)?  $default,){
final _that = this;
switch (_that) {
case _PlannedPayment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  TransactionKind kind,  int amountMinor,  String currencyCode,  String accountId,  String? categoryId,  DateTime dueDate,  RepeatRule repeat,  bool autoRecord,  List<int> remindOffsets,  PlannedStatus status,  DateTime? paidAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlannedPayment() when $default != null:
return $default(_that.id,_that.title,_that.kind,_that.amountMinor,_that.currencyCode,_that.accountId,_that.categoryId,_that.dueDate,_that.repeat,_that.autoRecord,_that.remindOffsets,_that.status,_that.paidAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  TransactionKind kind,  int amountMinor,  String currencyCode,  String accountId,  String? categoryId,  DateTime dueDate,  RepeatRule repeat,  bool autoRecord,  List<int> remindOffsets,  PlannedStatus status,  DateTime? paidAt)  $default,) {final _that = this;
switch (_that) {
case _PlannedPayment():
return $default(_that.id,_that.title,_that.kind,_that.amountMinor,_that.currencyCode,_that.accountId,_that.categoryId,_that.dueDate,_that.repeat,_that.autoRecord,_that.remindOffsets,_that.status,_that.paidAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  TransactionKind kind,  int amountMinor,  String currencyCode,  String accountId,  String? categoryId,  DateTime dueDate,  RepeatRule repeat,  bool autoRecord,  List<int> remindOffsets,  PlannedStatus status,  DateTime? paidAt)?  $default,) {final _that = this;
switch (_that) {
case _PlannedPayment() when $default != null:
return $default(_that.id,_that.title,_that.kind,_that.amountMinor,_that.currencyCode,_that.accountId,_that.categoryId,_that.dueDate,_that.repeat,_that.autoRecord,_that.remindOffsets,_that.status,_that.paidAt);case _:
  return null;

}
}

}

/// @nodoc


class _PlannedPayment extends PlannedPayment {
  const _PlannedPayment({required this.id, required this.title, required this.kind, required this.amountMinor, this.currencyCode = 'BDT', required this.accountId, this.categoryId, required this.dueDate, this.repeat = RepeatRule.once, this.autoRecord = false,  List<int> remindOffsets = const <int>[0, 1], this.status = PlannedStatus.pending, this.paidAt}): _remindOffsets = remindOffsets,super._();
  

@override final  String id;
@override final  String title;
@override final  TransactionKind kind;
@override final  int amountMinor;
@override@JsonKey() final  String currencyCode;
@override final  String accountId;
@override final  String? categoryId;
@override final  DateTime dueDate;
@override@JsonKey() final  RepeatRule repeat;
@override@JsonKey() final  bool autoRecord;
 final  List<int> _remindOffsets;
@override@JsonKey() List<int> get remindOffsets {
  if (_remindOffsets is EqualUnmodifiableListView) return _remindOffsets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_remindOffsets);
}

@override@JsonKey() final  PlannedStatus status;
@override final  DateTime? paidAt;

/// Create a copy of PlannedPayment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlannedPaymentCopyWith<_PlannedPayment> get copyWith => __$PlannedPaymentCopyWithImpl<_PlannedPayment>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlannedPayment&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.repeat, repeat) || other.repeat == repeat)&&(identical(other.autoRecord, autoRecord) || other.autoRecord == autoRecord)&&const DeepCollectionEquality().equals(other.remindOffsets, _remindOffsets)&&(identical(other.status, status) || other.status == status)&&(identical(other.paidAt, paidAt) || other.paidAt == paidAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,title,kind,amountMinor,currencyCode,accountId,categoryId,dueDate,repeat,autoRecord,const DeepCollectionEquality().hash(_remindOffsets),status,paidAt);
}

@override
String toString() {
    return 'PlannedPayment(id: $id, title: $title, kind: $kind, amountMinor: $amountMinor, currencyCode: $currencyCode, accountId: $accountId, categoryId: $categoryId, dueDate: $dueDate, repeat: $repeat, autoRecord: $autoRecord, remindOffsets: $remindOffsets, status: $status, paidAt: $paidAt)';
}


}

/// @nodoc
abstract mixin class _$PlannedPaymentCopyWith<$Res> implements $PlannedPaymentCopyWith<$Res> {
  factory _$PlannedPaymentCopyWith(_PlannedPayment value, $Res Function(_PlannedPayment) _then) = __$PlannedPaymentCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, TransactionKind kind, int amountMinor, String currencyCode, String accountId, String? categoryId, DateTime dueDate, RepeatRule repeat, bool autoRecord, List<int> remindOffsets, PlannedStatus status, DateTime? paidAt
});




}
/// @nodoc
class __$PlannedPaymentCopyWithImpl<$Res>
    implements _$PlannedPaymentCopyWith<$Res> {
  __$PlannedPaymentCopyWithImpl(this._self, this._then);

  final _PlannedPayment _self;
  final $Res Function(_PlannedPayment) _then;

/// Create a copy of PlannedPayment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? kind = null,Object? amountMinor = null,Object? currencyCode = null,Object? accountId = null,Object? categoryId = freezed,Object? dueDate = null,Object? repeat = null,Object? autoRecord = null,Object? remindOffsets = null,Object? status = null,Object? paidAt = freezed,}) {
  return _then(_PlannedPayment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as TransactionKind,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,dueDate: null == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime,repeat: null == repeat ? _self.repeat : repeat // ignore: cast_nullable_to_non_nullable
as RepeatRule,autoRecord: null == autoRecord ? _self.autoRecord : autoRecord // ignore: cast_nullable_to_non_nullable
as bool,remindOffsets: null == remindOffsets ? _self._remindOffsets : remindOffsets // ignore: cast_nullable_to_non_nullable
as List<int>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PlannedStatus,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
