import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pocket_flow/core/formatting.dart';

part 'app_settings.freezed.dart';

enum ThemePreference { auto, light, dark }

enum CategoryIconStyle { classic, simple }

enum MoneyTabStyle { classic, modern }

enum ModernLayout { bento, stack, mixed }

@freezed
abstract class AppSettings with _$AppSettings {
  const factory AppSettings({
    @Default(ThemePreference.auto) ThemePreference theme,
    @Default(false) bool pureBlack,

    /// Masks every amount until its card is tapped.
    @Default(false) bool hideAmounts,

    /// ARGB of a user-chosen accent; null means the default crimson.
    int? accentArgb,
    @Default(CategoryIconStyle.simple) CategoryIconStyle iconStyle,
    @Default(true) bool ledgerLines,
    @Default(MinorDisplay.whenNeeded) MinorDisplay minorDisplay,
    @Default(NumberStyle.lakh) NumberStyle numberStyle,
    @Default(MoneyTabStyle.modern) MoneyTabStyle moneyTabStyle,
    @Default(ModernLayout.mixed) ModernLayout modernLayout,
    @Default('en') String languageCode,
    @Default('BDT') String baseCurrencyCode,
  }) = _AppSettings;
}
