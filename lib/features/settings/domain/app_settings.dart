import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pocket_flow/core/formatting.dart';

part 'app_settings.freezed.dart';

enum ThemePreference { auto, light, dark }

enum CategoryIconStyle { classic, simple }

/// Platform look: Material (ripples, solid nav bar, Android transitions and
/// scrolling) or Cupertino (iOS-style highlights, frosted nav bar, swipe-back
/// transitions, bouncing scroll).
enum UiStyle { material, cupertino }

enum MoneyTabStyle { classic, modern }

enum NavbarStyle { modern, classic }

enum BackupFrequency { daily, weekly }

@freezed
abstract class AppSettings with _$AppSettings {
  const factory AppSettings({
    @Default(ThemePreference.auto) ThemePreference theme,
    @Default(false) bool pureBlack,

    /// Masks every amount until its card is tapped.
    @Default(false) bool hideAmounts,
    @Default(false) bool navLabelSelectedOnly,
    @Default(UiStyle.material) UiStyle uiStyle,
    @Default(NavbarStyle.modern) NavbarStyle navbarStyle,

    /// ARGB of a user-chosen accent; null means the default crimson.
    int? accentArgb,
    @Default(CategoryIconStyle.simple) CategoryIconStyle iconStyle,
    @Default(true) bool ledgerLines,
    @Default(MinorDisplay.whenNeeded) MinorDisplay minorDisplay,
    @Default(NumberStyle.lakh) NumberStyle numberStyle,
    @Default(MoneyTabStyle.modern) MoneyTabStyle moneyTabStyle,
    @Default(true) bool autoBackup,
    @Default(BackupFrequency.daily) BackupFrequency backupFrequency,
    DateTime? lastBackupAt,
    @Default('en') String languageCode,
    @Default('BDT') String baseCurrencyCode,
  }) = _AppSettings;
}
