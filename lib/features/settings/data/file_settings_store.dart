import 'dart:convert';
import 'dart:io';

import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/features/settings/domain/app_settings.dart';
import 'package:pocket_flow/features/settings/domain/settings_store.dart';

/// Keeps settings as one small JSON file. Unknown or invalid values fall back
/// to the defaults, so a damaged or older file never blocks the app.
final class FileSettingsStore implements SettingsStore {
  FileSettingsStore(this._locate);

  /// Resolves the file lazily, since the app support folder is found async.
  final Future<File> Function() _locate;

  @override
  Future<AppSettings> load() async {
    try {
      final file = await _locate();
      if (!await file.exists()) return const AppSettings();
      final json = jsonDecode(await file.readAsString());
      if (json is! Map<String, dynamic>) return const AppSettings();
      return settingsFromJson(json);
    } on Object {
      return const AppSettings();
    }
  }

  @override
  Future<void> save(AppSettings settings) async {
    final file = await _locate();
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode(settingsToJson(settings)));
  }
}

T _enum<T extends Enum>(List<T> values, Object? name, T fallback) {
  for (final v in values) {
    if (v.name == name) return v;
  }
  return fallback;
}

Map<String, Object?> settingsToJson(AppSettings s) => {
  'theme': s.theme.name,
  'pureBlack': s.pureBlack,
  'hideAmounts': s.hideAmounts,
  'navLabelSelectedOnly': s.navLabelSelectedOnly,
  'uiStyle': s.uiStyle.name,
  'accentArgb': s.accentArgb,
  'iconStyle': s.iconStyle.name,
  'ledgerLines': s.ledgerLines,
  'minorDisplay': s.minorDisplay.name,
  'numberStyle': s.numberStyle.name,
  'moneyTabStyle': s.moneyTabStyle.name,
  'modernLayout': s.modernLayout.name,
  'languageCode': s.languageCode,
  'baseCurrencyCode': s.baseCurrencyCode,
};

AppSettings settingsFromJson(Map<String, Object?> j) {
  const d = AppSettings();
  return AppSettings(
    theme: _enum(ThemePreference.values, j['theme'], d.theme),
    pureBlack: j['pureBlack'] is bool ? j['pureBlack']! as bool : d.pureBlack,
    hideAmounts: j['hideAmounts'] is bool
        ? j['hideAmounts']! as bool
        : d.hideAmounts,
    navLabelSelectedOnly: j['navLabelSelectedOnly'] is bool
        ? j['navLabelSelectedOnly']! as bool
        : d.navLabelSelectedOnly,
    uiStyle: _enum(UiStyle.values, j['uiStyle'], d.uiStyle),
    accentArgb: j['accentArgb'] is int ? j['accentArgb']! as int : null,
    iconStyle: _enum(CategoryIconStyle.values, j['iconStyle'], d.iconStyle),
    ledgerLines: j['ledgerLines'] is bool
        ? j['ledgerLines']! as bool
        : d.ledgerLines,
    minorDisplay: _enum(MinorDisplay.values, j['minorDisplay'], d.minorDisplay),
    numberStyle: _enum(NumberStyle.values, j['numberStyle'], d.numberStyle),
    moneyTabStyle: _enum(
      MoneyTabStyle.values,
      j['moneyTabStyle'],
      d.moneyTabStyle,
    ),
    modernLayout: _enum(ModernLayout.values, j['modernLayout'], d.modernLayout),
    languageCode: j['languageCode'] is String
        ? j['languageCode']! as String
        : d.languageCode,
    baseCurrencyCode: j['baseCurrencyCode'] is String
        ? j['baseCurrencyCode']! as String
        : d.baseCurrencyCode,
  );
}
