// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transaction.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Transaction {

 String get id; TransactionKind get kind; int get amountMinor; String get currencyCode; String get accountId; DateTime get occurredAt; DateTime get createdAt;/// Destination account; only for transfers.
 String? get toAccountId; String? get categoryId; String get title; String get note; TransactionSource get source; String? get importBatchId; String? get recurringId;
/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransactionCopyWith<Transaction> get copyWith => _$TransactionCopyWithImpl<Transaction>(this as Transaction, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Transaction;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Transaction&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.amountMinor, _this.amountMinor) || other.amountMinor == _this.amountMinor)&&(identical(other.currencyCode, _this.currencyCode) || other.currencyCode == _this.currencyCode)&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId)&&(identical(other.occurredAt, _this.occurredAt) || other.occurredAt == _this.occurredAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.toAccountId, _this.toAccountId) || other.toAccountId == _this.toAccountId)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.importBatchId, _this.importBatchId) || other.importBatchId == _this.importBatchId)&&(identical(other.recurringId, _this.recurringId) || other.recurringId == _this.recurringId));
}


@override
int get hashCode {
  final _this = this as Transaction;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.amountMinor,_this.currencyCode,_this.accountId,_this.occurredAt,_this.createdAt,_this.toAccountId,_this.categoryId,_this.title,_this.note,_this.source,_this.importBatchId,_this.recurringId);
}

@override
String toString() {
  final _this = this as Transaction;
  return 'Transaction(id: ${_this.id}, kind: ${_this.kind}, amountMinor: ${_this.amountMinor}, currencyCode: ${_this.currencyCode}, accountId: ${_this.accountId}, occurredAt: ${_this.occurredAt}, createdAt: ${_this.createdAt}, toAccountId: ${_this.toAccountId}, categoryId: ${_this.categoryId}, title: ${_this.title}, note: ${_this.note}, source: ${_this.source}, importBatchId: ${_this.importBatchId}, recurringId: ${_this.recurringId})';
}


}

/// @nodoc
abstract mixin class $TransactionCopyWith<$Res>  {
  factory $TransactionCopyWith(Transaction value, $Res Function(Transaction) _then) = _$TransactionCopyWithImpl;
@useResult
$Res call({
 String id, TransactionKind kind, int amountMinor, String currencyCode, String accountId, DateTime occurredAt, DateTime createdAt, String? toAccountId, String? categoryId, String title, String note, TransactionSource source, String? importBatchId, String? recurringId
});




}
/// @nodoc
class _$TransactionCopyWithImpl<$Res>
    implements $TransactionCopyWith<$Res> {
  _$TransactionCopyWithImpl(this._self, this._then);

  final Transaction _self;
  final $Res Function(Transaction) _then;

/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? amountMinor = null,Object? currencyCode = null,Object? accountId = null,Object? occurredAt = null,Object? createdAt = null,Object? toAccountId = freezed,Object? categoryId = freezed,Object? title = null,Object? note = null,Object? source = null,Object? importBatchId = freezed,Object? recurringId = freezed,}) {
  return _then(Transaction(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as TransactionKind,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,toAccountId: freezed == toAccountId ? _self.toAccountId : toAccountId // ignore: cast_nullable_to_non_nullable
as String?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as TransactionSource,importBatchId: freezed == importBatchId ? _self.importBatchId : importBatchId // ignore: cast_nullable_to_non_nullable
as String?,recurringId: freezed == recurringId ? _self.recurringId : recurringId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Transaction].
extension TransactionPatterns on Transaction {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Transaction value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Transaction() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Transaction value)  $default,){
final _that = this;
switch (_that) {
case _Transaction():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Transaction value)?  $default,){
final _that = this;
switch (_that) {
case _Transaction() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  TransactionKind kind,  int amountMinor,  String currencyCode,  String accountId,  DateTime occurredAt,  DateTime createdAt,  String? toAccountId,  String? categoryId,  String title,  String note,  TransactionSource source,  String? importBatchId,  String? recurringId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Transaction() when $default != null:
return $default(_that.id,_that.kind,_that.amountMinor,_that.currencyCode,_that.accountId,_that.occurredAt,_that.createdAt,_that.toAccountId,_that.categoryId,_that.title,_that.note,_that.source,_that.importBatchId,_that.recurringId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  TransactionKind kind,  int amountMinor,  String currencyCode,  String accountId,  DateTime occurredAt,  DateTime createdAt,  String? toAccountId,  String? categoryId,  String title,  String note,  TransactionSource source,  String? importBatchId,  String? recurringId)  $default,) {final _that = this;
switch (_that) {
case _Transaction():
return $default(_that.id,_that.kind,_that.amountMinor,_that.currencyCode,_that.accountId,_that.occurredAt,_that.createdAt,_that.toAccountId,_that.categoryId,_that.title,_that.note,_that.source,_that.importBatchId,_that.recurringId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  TransactionKind kind,  int amountMinor,  String currencyCode,  String accountId,  DateTime occurredAt,  DateTime createdAt,  String? toAccountId,  String? categoryId,  String title,  String note,  TransactionSource source,  String? importBatchId,  String? recurringId)?  $default,) {final _that = this;
switch (_that) {
case _Transaction() when $default != null:
return $default(_that.id,_that.kind,_that.amountMinor,_that.currencyCode,_that.accountId,_that.occurredAt,_that.createdAt,_that.toAccountId,_that.categoryId,_that.title,_that.note,_that.source,_that.importBatchId,_that.recurringId);case _:
  return null;

}
}

}

/// @nodoc


class _Transaction extends Transaction {
  const _Transaction({required this.id, required this.kind, required this.amountMinor, required this.currencyCode, required this.accountId, required this.occurredAt, required this.createdAt, this.toAccountId, this.categoryId, this.title = '', this.note = '', this.source = TransactionSource.manual, this.importBatchId, this.recurringId}): super._();
  

@override final  String id;
@override final  TransactionKind kind;
@override final  int amountMinor;
@override final  String currencyCode;
@override final  String accountId;
@override final  DateTime occurredAt;
@override final  DateTime createdAt;
/// Destination account; only for transfers.
@override final  String? toAccountId;
@override final  String? categoryId;
@override@JsonKey() final  String title;
@override@JsonKey() final  String note;
@override@JsonKey() final  TransactionSource source;
@override final  String? importBatchId;
@override final  String? recurringId;

/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransactionCopyWith<_Transaction> get copyWith => __$TransactionCopyWithImpl<_Transaction>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Transaction&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.occurredAt, occurredAt) || other.occurredAt == occurredAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.toAccountId, toAccountId) || other.toAccountId == toAccountId)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.title, title) || other.title == title)&&(identical(other.note, note) || other.note == note)&&(identical(other.source, source) || other.source == source)&&(identical(other.importBatchId, importBatchId) || other.importBatchId == importBatchId)&&(identical(other.recurringId, recurringId) || other.recurringId == recurringId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,amountMinor,currencyCode,accountId,occurredAt,createdAt,toAccountId,categoryId,title,note,source,importBatchId,recurringId);
}

@override
String toString() {
    return 'Transaction(id: $id, kind: $kind, amountMinor: $amountMinor, currencyCode: $currencyCode, accountId: $accountId, occurredAt: $occurredAt, createdAt: $createdAt, toAccountId: $toAccountId, categoryId: $categoryId, title: $title, note: $note, source: $source, importBatchId: $importBatchId, recurringId: $recurringId)';
}


}

/// @nodoc
abstract mixin class _$TransactionCopyWith<$Res> implements $TransactionCopyWith<$Res> {
  factory _$TransactionCopyWith(_Transaction value, $Res Function(_Transaction) _then) = __$TransactionCopyWithImpl;
@override @useResult
$Res call({
 String id, TransactionKind kind, int amountMinor, String currencyCode, String accountId, DateTime occurredAt, DateTime createdAt, String? toAccountId, String? categoryId, String title, String note, TransactionSource source, String? importBatchId, String? recurringId
});




}
/// @nodoc
class __$TransactionCopyWithImpl<$Res>
    implements _$TransactionCopyWith<$Res> {
  __$TransactionCopyWithImpl(this._self, this._then);

  final _Transaction _self;
  final $Res Function(_Transaction) _then;

/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? amountMinor = null,Object? currencyCode = null,Object? accountId = null,Object? occurredAt = null,Object? createdAt = null,Object? toAccountId = freezed,Object? categoryId = freezed,Object? title = null,Object? note = null,Object? source = null,Object? importBatchId = freezed,Object? recurringId = freezed,}) {
  return _then(_Transaction(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as TransactionKind,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,toAccountId: freezed == toAccountId ? _self.toAccountId : toAccountId // ignore: cast_nullable_to_non_nullable
as String?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as TransactionSource,importBatchId: freezed == importBatchId ? _self.importBatchId : importBatchId // ignore: cast_nullable_to_non_nullable
as String?,recurringId: freezed == recurringId ? _self.recurringId : recurringId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
