// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppSettings {

 ThemePreference get theme; bool get pureBlack;/// Masks every amount until its card is tapped.
 bool get hideAmounts; bool get navLabelSelectedOnly; UiStyle get uiStyle;/// ARGB of a user-chosen accent; null means the default crimson.
 int? get accentArgb; CategoryIconStyle get iconStyle; bool get ledgerLines; MinorDisplay get minorDisplay; NumberStyle get numberStyle; MoneyTabStyle get moneyTabStyle; ModernLayout get modernLayout; String get languageCode; String get baseCurrencyCode;
/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppSettingsCopyWith<AppSettings> get copyWith => _$AppSettingsCopyWithImpl<AppSettings>(this as AppSettings, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppSettings&&(identical(other.theme, _this.theme) || other.theme == _this.theme)&&(identical(other.pureBlack, _this.pureBlack) || other.pureBlack == _this.pureBlack)&&(identical(other.hideAmounts, _this.hideAmounts) || other.hideAmounts == _this.hideAmounts)&&(identical(other.navLabelSelectedOnly, _this.navLabelSelectedOnly) || other.navLabelSelectedOnly == _this.navLabelSelectedOnly)&&(identical(other.uiStyle, _this.uiStyle) || other.uiStyle == _this.uiStyle)&&(identical(other.accentArgb, _this.accentArgb) || other.accentArgb == _this.accentArgb)&&(identical(other.iconStyle, _this.iconStyle) || other.iconStyle == _this.iconStyle)&&(identical(other.ledgerLines, _this.ledgerLines) || other.ledgerLines == _this.ledgerLines)&&(identical(other.minorDisplay, _this.minorDisplay) || other.minorDisplay == _this.minorDisplay)&&(identical(other.numberStyle, _this.numberStyle) || other.numberStyle == _this.numberStyle)&&(identical(other.moneyTabStyle, _this.moneyTabStyle) || other.moneyTabStyle == _this.moneyTabStyle)&&(identical(other.modernLayout, _this.modernLayout) || other.modernLayout == _this.modernLayout)&&(identical(other.languageCode, _this.languageCode) || other.languageCode == _this.languageCode)&&(identical(other.baseCurrencyCode, _this.baseCurrencyCode) || other.baseCurrencyCode == _this.baseCurrencyCode));
}


@override
int get hashCode {
  final _this = this as AppSettings;
  return Object.hash(runtimeType,_this.theme,_this.pureBlack,_this.hideAmounts,_this.navLabelSelectedOnly,_this.uiStyle,_this.accentArgb,_this.iconStyle,_this.ledgerLines,_this.minorDisplay,_this.numberStyle,_this.moneyTabStyle,_this.modernLayout,_this.languageCode,_this.baseCurrencyCode);
}

@override
String toString() {
  final _this = this as AppSettings;
  return 'AppSettings(theme: ${_this.theme}, pureBlack: ${_this.pureBlack}, hideAmounts: ${_this.hideAmounts}, navLabelSelectedOnly: ${_this.navLabelSelectedOnly}, uiStyle: ${_this.uiStyle}, accentArgb: ${_this.accentArgb}, iconStyle: ${_this.iconStyle}, ledgerLines: ${_this.ledgerLines}, minorDisplay: ${_this.minorDisplay}, numberStyle: ${_this.numberStyle}, moneyTabStyle: ${_this.moneyTabStyle}, modernLayout: ${_this.modernLayout}, languageCode: ${_this.languageCode}, baseCurrencyCode: ${_this.baseCurrencyCode})';
}


}

/// @nodoc
abstract mixin class $AppSettingsCopyWith<$Res>  {
  factory $AppSettingsCopyWith(AppSettings value, $Res Function(AppSettings) _then) = _$AppSettingsCopyWithImpl;
@useResult
$Res call({
 ThemePreference theme, bool pureBlack, bool hideAmounts, bool navLabelSelectedOnly, UiStyle uiStyle, int? accentArgb, CategoryIconStyle iconStyle, bool ledgerLines, MinorDisplay minorDisplay, NumberStyle numberStyle, MoneyTabStyle moneyTabStyle, ModernLayout modernLayout, String languageCode, String baseCurrencyCode
});




}
/// @nodoc
class _$AppSettingsCopyWithImpl<$Res>
    implements $AppSettingsCopyWith<$Res> {
  _$AppSettingsCopyWithImpl(this._self, this._then);

  final AppSettings _self;
  final $Res Function(AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? theme = null,Object? pureBlack = null,Object? hideAmounts = null,Object? navLabelSelectedOnly = null,Object? uiStyle = null,Object? accentArgb = freezed,Object? iconStyle = null,Object? ledgerLines = null,Object? minorDisplay = null,Object? numberStyle = null,Object? moneyTabStyle = null,Object? modernLayout = null,Object? languageCode = null,Object? baseCurrencyCode = null,}) {
  return _then(AppSettings(
theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as ThemePreference,pureBlack: null == pureBlack ? _self.pureBlack : pureBlack // ignore: cast_nullable_to_non_nullable
as bool,hideAmounts: null == hideAmounts ? _self.hideAmounts : hideAmounts // ignore: cast_nullable_to_non_nullable
as bool,navLabelSelectedOnly: null == navLabelSelectedOnly ? _self.navLabelSelectedOnly : navLabelSelectedOnly // ignore: cast_nullable_to_non_nullable
as bool,uiStyle: null == uiStyle ? _self.uiStyle : uiStyle // ignore: cast_nullable_to_non_nullable
as UiStyle,accentArgb: freezed == accentArgb ? _self.accentArgb : accentArgb // ignore: cast_nullable_to_non_nullable
as int?,iconStyle: null == iconStyle ? _self.iconStyle : iconStyle // ignore: cast_nullable_to_non_nullable
as CategoryIconStyle,ledgerLines: null == ledgerLines ? _self.ledgerLines : ledgerLines // ignore: cast_nullable_to_non_nullable
as bool,minorDisplay: null == minorDisplay ? _self.minorDisplay : minorDisplay // ignore: cast_nullable_to_non_nullable
as MinorDisplay,numberStyle: null == numberStyle ? _self.numberStyle : numberStyle // ignore: cast_nullable_to_non_nullable
as NumberStyle,moneyTabStyle: null == moneyTabStyle ? _self.moneyTabStyle : moneyTabStyle // ignore: cast_nullable_to_non_nullable
as MoneyTabStyle,modernLayout: null == modernLayout ? _self.modernLayout : modernLayout // ignore: cast_nullable_to_non_nullable
as ModernLayout,languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,baseCurrencyCode: null == baseCurrencyCode ? _self.baseCurrencyCode : baseCurrencyCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AppSettings].
extension AppSettingsPatterns on AppSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppSettings value)  $default,){
final _that = this;
switch (_that) {
case _AppSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppSettings value)?  $default,){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ThemePreference theme,  bool pureBlack,  bool hideAmounts,  bool navLabelSelectedOnly,  UiStyle uiStyle,  int? accentArgb,  CategoryIconStyle iconStyle,  bool ledgerLines,  MinorDisplay minorDisplay,  NumberStyle numberStyle,  MoneyTabStyle moneyTabStyle,  ModernLayout modernLayout,  String languageCode,  String baseCurrencyCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.theme,_that.pureBlack,_that.hideAmounts,_that.navLabelSelectedOnly,_that.uiStyle,_that.accentArgb,_that.iconStyle,_that.ledgerLines,_that.minorDisplay,_that.numberStyle,_that.moneyTabStyle,_that.modernLayout,_that.languageCode,_that.baseCurrencyCode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ThemePreference theme,  bool pureBlack,  bool hideAmounts,  bool navLabelSelectedOnly,  UiStyle uiStyle,  int? accentArgb,  CategoryIconStyle iconStyle,  bool ledgerLines,  MinorDisplay minorDisplay,  NumberStyle numberStyle,  MoneyTabStyle moneyTabStyle,  ModernLayout modernLayout,  String languageCode,  String baseCurrencyCode)  $default,) {final _that = this;
switch (_that) {
case _AppSettings():
return $default(_that.theme,_that.pureBlack,_that.hideAmounts,_that.navLabelSelectedOnly,_that.uiStyle,_that.accentArgb,_that.iconStyle,_that.ledgerLines,_that.minorDisplay,_that.numberStyle,_that.moneyTabStyle,_that.modernLayout,_that.languageCode,_that.baseCurrencyCode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ThemePreference theme,  bool pureBlack,  bool hideAmounts,  bool navLabelSelectedOnly,  UiStyle uiStyle,  int? accentArgb,  CategoryIconStyle iconStyle,  bool ledgerLines,  MinorDisplay minorDisplay,  NumberStyle numberStyle,  MoneyTabStyle moneyTabStyle,  ModernLayout modernLayout,  String languageCode,  String baseCurrencyCode)?  $default,) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.theme,_that.pureBlack,_that.hideAmounts,_that.navLabelSelectedOnly,_that.uiStyle,_that.accentArgb,_that.iconStyle,_that.ledgerLines,_that.minorDisplay,_that.numberStyle,_that.moneyTabStyle,_that.modernLayout,_that.languageCode,_that.baseCurrencyCode);case _:
  return null;

}
}

}

/// @nodoc


class _AppSettings implements AppSettings {
  const _AppSettings({this.theme = ThemePreference.auto, this.pureBlack = false, this.hideAmounts = false, this.navLabelSelectedOnly = false, this.uiStyle = UiStyle.material, this.accentArgb, this.iconStyle = CategoryIconStyle.simple, this.ledgerLines = true, this.minorDisplay = MinorDisplay.whenNeeded, this.numberStyle = NumberStyle.lakh, this.moneyTabStyle = MoneyTabStyle.modern, this.modernLayout = ModernLayout.mixed, this.languageCode = 'en', this.baseCurrencyCode = 'BDT'});
  

@override@JsonKey() final  ThemePreference theme;
@override@JsonKey() final  bool pureBlack;
/// Masks every amount until its card is tapped.
@override@JsonKey() final  bool hideAmounts;
@override@JsonKey() final  bool navLabelSelectedOnly;
@override@JsonKey() final  UiStyle uiStyle;
/// ARGB of a user-chosen accent; null means the default crimson.
@override final  int? accentArgb;
@override@JsonKey() final  CategoryIconStyle iconStyle;
@override@JsonKey() final  bool ledgerLines;
@override@JsonKey() final  MinorDisplay minorDisplay;
@override@JsonKey() final  NumberStyle numberStyle;
@override@JsonKey() final  MoneyTabStyle moneyTabStyle;
@override@JsonKey() final  ModernLayout modernLayout;
@override@JsonKey() final  String languageCode;
@override@JsonKey() final  String baseCurrencyCode;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppSettingsCopyWith<_AppSettings> get copyWith => __$AppSettingsCopyWithImpl<_AppSettings>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppSettings&&(identical(other.theme, theme) || other.theme == theme)&&(identical(other.pureBlack, pureBlack) || other.pureBlack == pureBlack)&&(identical(other.hideAmounts, hideAmounts) || other.hideAmounts == hideAmounts)&&(identical(other.navLabelSelectedOnly, navLabelSelectedOnly) || other.navLabelSelectedOnly == navLabelSelectedOnly)&&(identical(other.uiStyle, uiStyle) || other.uiStyle == uiStyle)&&(identical(other.accentArgb, accentArgb) || other.accentArgb == accentArgb)&&(identical(other.iconStyle, iconStyle) || other.iconStyle == iconStyle)&&(identical(other.ledgerLines, ledgerLines) || other.ledgerLines == ledgerLines)&&(identical(other.minorDisplay, minorDisplay) || other.minorDisplay == minorDisplay)&&(identical(other.numberStyle, numberStyle) || other.numberStyle == numberStyle)&&(identical(other.moneyTabStyle, moneyTabStyle) || other.moneyTabStyle == moneyTabStyle)&&(identical(other.modernLayout, modernLayout) || other.modernLayout == modernLayout)&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode)&&(identical(other.baseCurrencyCode, baseCurrencyCode) || other.baseCurrencyCode == baseCurrencyCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,theme,pureBlack,hideAmounts,navLabelSelectedOnly,uiStyle,accentArgb,iconStyle,ledgerLines,minorDisplay,numberStyle,moneyTabStyle,modernLayout,languageCode,baseCurrencyCode);
}

@override
String toString() {
    return 'AppSettings(theme: $theme, pureBlack: $pureBlack, hideAmounts: $hideAmounts, navLabelSelectedOnly: $navLabelSelectedOnly, uiStyle: $uiStyle, accentArgb: $accentArgb, iconStyle: $iconStyle, ledgerLines: $ledgerLines, minorDisplay: $minorDisplay, numberStyle: $numberStyle, moneyTabStyle: $moneyTabStyle, modernLayout: $modernLayout, languageCode: $languageCode, baseCurrencyCode: $baseCurrencyCode)';
}


}

/// @nodoc
abstract mixin class _$AppSettingsCopyWith<$Res> implements $AppSettingsCopyWith<$Res> {
  factory _$AppSettingsCopyWith(_AppSettings value, $Res Function(_AppSettings) _then) = __$AppSettingsCopyWithImpl;
@override @useResult
$Res call({
 ThemePreference theme, bool pureBlack, bool hideAmounts, bool navLabelSelectedOnly, UiStyle uiStyle, int? accentArgb, CategoryIconStyle iconStyle, bool ledgerLines, MinorDisplay minorDisplay, NumberStyle numberStyle, MoneyTabStyle moneyTabStyle, ModernLayout modernLayout, String languageCode, String baseCurrencyCode
});




}
/// @nodoc
class __$AppSettingsCopyWithImpl<$Res>
    implements _$AppSettingsCopyWith<$Res> {
  __$AppSettingsCopyWithImpl(this._self, this._then);

  final _AppSettings _self;
  final $Res Function(_AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? theme = null,Object? pureBlack = null,Object? hideAmounts = null,Object? navLabelSelectedOnly = null,Object? uiStyle = null,Object? accentArgb = freezed,Object? iconStyle = null,Object? ledgerLines = null,Object? minorDisplay = null,Object? numberStyle = null,Object? moneyTabStyle = null,Object? modernLayout = null,Object? languageCode = null,Object? baseCurrencyCode = null,}) {
  return _then(_AppSettings(
theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as ThemePreference,pureBlack: null == pureBlack ? _self.pureBlack : pureBlack // ignore: cast_nullable_to_non_nullable
as bool,hideAmounts: null == hideAmounts ? _self.hideAmounts : hideAmounts // ignore: cast_nullable_to_non_nullable
as bool,navLabelSelectedOnly: null == navLabelSelectedOnly ? _self.navLabelSelectedOnly : navLabelSelectedOnly // ignore: cast_nullable_to_non_nullable
as bool,uiStyle: null == uiStyle ? _self.uiStyle : uiStyle // ignore: cast_nullable_to_non_nullable
as UiStyle,accentArgb: freezed == accentArgb ? _self.accentArgb : accentArgb // ignore: cast_nullable_to_non_nullable
as int?,iconStyle: null == iconStyle ? _self.iconStyle : iconStyle // ignore: cast_nullable_to_non_nullable
as CategoryIconStyle,ledgerLines: null == ledgerLines ? _self.ledgerLines : ledgerLines // ignore: cast_nullable_to_non_nullable
as bool,minorDisplay: null == minorDisplay ? _self.minorDisplay : minorDisplay // ignore: cast_nullable_to_non_nullable
as MinorDisplay,numberStyle: null == numberStyle ? _self.numberStyle : numberStyle // ignore: cast_nullable_to_non_nullable
as NumberStyle,moneyTabStyle: null == moneyTabStyle ? _self.moneyTabStyle : moneyTabStyle // ignore: cast_nullable_to_non_nullable
as MoneyTabStyle,modernLayout: null == modernLayout ? _self.modernLayout : modernLayout // ignore: cast_nullable_to_non_nullable
as ModernLayout,languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,baseCurrencyCode: null == baseCurrencyCode ? _self.baseCurrencyCode : baseCurrencyCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
