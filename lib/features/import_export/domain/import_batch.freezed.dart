// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'import_batch.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ImportBatch {

 String get id; String get sourceApp; String get fileName; DateTime get createdAt; int get rowCount;
/// Create a copy of ImportBatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImportBatchCopyWith<ImportBatch> get copyWith => _$ImportBatchCopyWithImpl<ImportBatch>(this as ImportBatch, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ImportBatch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportBatch&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.sourceApp, _this.sourceApp) || other.sourceApp == _this.sourceApp)&&(identical(other.fileName, _this.fileName) || other.fileName == _this.fileName)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.rowCount, _this.rowCount) || other.rowCount == _this.rowCount));
}


@override
int get hashCode {
  final _this = this as ImportBatch;
  return Object.hash(runtimeType,_this.id,_this.sourceApp,_this.fileName,_this.createdAt,_this.rowCount);
}

@override
String toString() {
  final _this = this as ImportBatch;
  return 'ImportBatch(id: ${_this.id}, sourceApp: ${_this.sourceApp}, fileName: ${_this.fileName}, createdAt: ${_this.createdAt}, rowCount: ${_this.rowCount})';
}


}

/// @nodoc
abstract mixin class $ImportBatchCopyWith<$Res>  {
  factory $ImportBatchCopyWith(ImportBatch value, $Res Function(ImportBatch) _then) = _$ImportBatchCopyWithImpl;
@useResult
$Res call({
 String id, String sourceApp, String fileName, DateTime createdAt, int rowCount
});




}
/// @nodoc
class _$ImportBatchCopyWithImpl<$Res>
    implements $ImportBatchCopyWith<$Res> {
  _$ImportBatchCopyWithImpl(this._self, this._then);

  final ImportBatch _self;
  final $Res Function(ImportBatch) _then;

/// Create a copy of ImportBatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? sourceApp = null,Object? fileName = null,Object? createdAt = null,Object? rowCount = null,}) {
  return _then(ImportBatch(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sourceApp: null == sourceApp ? _self.sourceApp : sourceApp // ignore: cast_nullable_to_non_nullable
as String,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,rowCount: null == rowCount ? _self.rowCount : rowCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ImportBatch].
extension ImportBatchPatterns on ImportBatch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImportBatch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImportBatch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImportBatch value)  $default,){
final _that = this;
switch (_that) {
case _ImportBatch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImportBatch value)?  $default,){
final _that = this;
switch (_that) {
case _ImportBatch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String sourceApp,  String fileName,  DateTime createdAt,  int rowCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImportBatch() when $default != null:
return $default(_that.id,_that.sourceApp,_that.fileName,_that.createdAt,_that.rowCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String sourceApp,  String fileName,  DateTime createdAt,  int rowCount)  $default,) {final _that = this;
switch (_that) {
case _ImportBatch():
return $default(_that.id,_that.sourceApp,_that.fileName,_that.createdAt,_that.rowCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String sourceApp,  String fileName,  DateTime createdAt,  int rowCount)?  $default,) {final _that = this;
switch (_that) {
case _ImportBatch() when $default != null:
return $default(_that.id,_that.sourceApp,_that.fileName,_that.createdAt,_that.rowCount);case _:
  return null;

}
}

}

/// @nodoc


class _ImportBatch implements ImportBatch {
  const _ImportBatch({required this.id, required this.sourceApp, required this.fileName, required this.createdAt, required this.rowCount});
  

@override final  String id;
@override final  String sourceApp;
@override final  String fileName;
@override final  DateTime createdAt;
@override final  int rowCount;

/// Create a copy of ImportBatch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImportBatchCopyWith<_ImportBatch> get copyWith => __$ImportBatchCopyWithImpl<_ImportBatch>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImportBatch&&(identical(other.id, id) || other.id == id)&&(identical(other.sourceApp, sourceApp) || other.sourceApp == sourceApp)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.rowCount, rowCount) || other.rowCount == rowCount));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,sourceApp,fileName,createdAt,rowCount);
}

@override
String toString() {
    return 'ImportBatch(id: $id, sourceApp: $sourceApp, fileName: $fileName, createdAt: $createdAt, rowCount: $rowCount)';
}


}

/// @nodoc
abstract mixin class _$ImportBatchCopyWith<$Res> implements $ImportBatchCopyWith<$Res> {
  factory _$ImportBatchCopyWith(_ImportBatch value, $Res Function(_ImportBatch) _then) = __$ImportBatchCopyWithImpl;
@override @useResult
$Res call({
 String id, String sourceApp, String fileName, DateTime createdAt, int rowCount
});




}
/// @nodoc
class __$ImportBatchCopyWithImpl<$Res>
    implements _$ImportBatchCopyWith<$Res> {
  __$ImportBatchCopyWithImpl(this._self, this._then);

  final _ImportBatch _self;
  final $Res Function(_ImportBatch) _then;

/// Create a copy of ImportBatch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? sourceApp = null,Object? fileName = null,Object? createdAt = null,Object? rowCount = null,}) {
  return _then(_ImportBatch(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sourceApp: null == sourceApp ? _self.sourceApp : sourceApp // ignore: cast_nullable_to_non_nullable
as String,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,rowCount: null == rowCount ? _self.rowCount : rowCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
