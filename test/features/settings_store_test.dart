import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/features/settings/data/file_settings_store.dart';
import 'package:pocket_flow/features/settings/domain/app_settings.dart';

void main() {
  late Directory dir;
  late File file;
  late FileSettingsStore store;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('pf_settings');
    file = File('${dir.path}/nested/settings.json');
    store = FileSettingsStore(() async => file);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  test('missing file gives defaults', () async {
    expect(await store.load(), const AppSettings());
  });

  test('saved settings round trip', () async {
    const s = AppSettings(
      theme: ThemePreference.dark,
      pureBlack: true,
      hideAmounts: true,
      uiStyle: UiStyle.cupertino,
      accentArgb: 0xFF4338CA,
      numberStyle: NumberStyle.international,
      languageCode: 'bn',
    );
    await store.save(s);
    expect(await store.load(), s);
  });

  test('damaged or unknown values fall back to defaults', () async {
    file.createSync(recursive: true);
    file.writeAsStringSync('{"theme":"neon","hideAmounts":"yes","x":1}');
    expect(await store.load(), const AppSettings());
    file.writeAsStringSync('not json');
    expect(await store.load(), const AppSettings());
  });
}
