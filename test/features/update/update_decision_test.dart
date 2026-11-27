import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/features/update/domain/update_decision.dart';
import 'package:pocket_flow/features/update/domain/version_manifest.dart';
import 'package:pub_semver/pub_semver.dart';

void main() {
  final manifest = VersionManifest(
    latest: Version(1, 4, 0),
    minSupported: Version(1, 2, 0),
    blocked: [Version(1, 3, 1)],
  );

  UpdateState stateFor(String v) =>
      decideUpdate(current: Version.parse(v), manifest: manifest).state;

  test('four states', () {
    expect(stateFor('1.4.0'), UpdateState.upToDate);
    expect(
      stateFor('1.5.0'),
      UpdateState.upToDate,
    ); // ahead of the manifest (beta)
    expect(stateFor('1.3.0'), UpdateState.optional);
    expect(stateFor('1.1.9'), UpdateState.force);
    expect(stateFor('1.3.1'), UpdateState.blocked);
  });

  test('blocked wins over optional', () {
    // 1.3.1 is also older than latest, but it was pulled.
    expect(stateFor('1.3.1'), isNot(UpdateState.optional));
  });

  test('only up to date and optional can keep using the app', () {
    bool canUse(String v) =>
        decideUpdate(current: Version.parse(v), manifest: manifest).canUseApp;
    expect(canUse('1.4.0'), isTrue);
    expect(canUse('1.3.0'), isTrue);
    expect(canUse('1.1.9'), isFalse);
    expect(canUse('1.3.1'), isFalse);
  });

  test('a backup can always be exported, even when forced or blocked', () {
    for (final v in ['1.4.0', '1.3.0', '1.1.9', '1.3.1']) {
      expect(
        decideUpdate(
          current: Version.parse(v),
          manifest: manifest,
        ).canExportBackup,
        isTrue,
      );
    }
  });

  test('manifest parses from the JSON the app downloads', () {
    final m = VersionManifest.fromJson({
      'latest': '1.4.0',
      'minSupported': '1.2.0',
      'blocked': ['1.3.1'],
      'notes': 'Fixes',
      'storeUrl': 'https://example.com/store',
    });
    expect(m.latest, Version(1, 4, 0));
    expect(m.blocked, [Version(1, 3, 1)]);
    expect(m.notes, 'Fixes');
    expect(m.apkUrl, isNull);
  });

  test('build metadata does not hide a blocked or old version', () {
    expect(stateFor('1.3.1+5'), UpdateState.blocked);
    expect(stateFor('1.1.9+3'), UpdateState.force);
    expect(stateFor('1.4.0+12'), UpdateState.upToDate);
  });
}
