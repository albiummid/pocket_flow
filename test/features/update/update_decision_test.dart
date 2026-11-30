import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pocket_flow/features/update/data/github_release_service.dart';
import 'package:pocket_flow/features/update/domain/github_release_parser.dart';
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

  group('parseGitHubReleaseToManifest', () {
    test(
      'prefers version.json asset and fills apkUrl/storeUrl from release',
      () {
        final manifest = parseGitHubReleaseToManifest(
          {
            'tag_name': 'v1.5.0',
            'html_url': 'https://github.com/org/repo/releases/tag/v1.5.0',
            'assets': [
              {
                'name': 'pocket-flow-v1.5.0.apk',
                'browser_download_url': 'https://example.com/app.apk',
              },
            ],
          },
          versionJsonAssetText: '{"latest":"1.5.0","minSupported":"1.3.0","blocked":["1.4.1"],"notes":"Faster sync"}',
        );
        expect(manifest, isNotNull);
        expect(manifest!.latest, Version(1, 5, 0));
        expect(manifest.minSupported, Version(1, 3, 0));
        expect(manifest.blocked, [Version(1, 4, 1)]);
        expect(manifest.apkUrl, 'https://example.com/app.apk');
        expect(
          manifest.storeUrl,
          'https://github.com/org/repo/releases/tag/v1.5.0',
        );
      },
    );

    test('falls back to tag_name, [force], and minSupported in body', () {
      final forced = parseGitHubReleaseToManifest({
        'tag_name': 'v2.0.0',
        'body': '[force] Critical security fix',
        'html_url': 'https://github.com/org/repo/releases/tag/v2.0.0',
      });
      expect(forced, isNotNull);
      expect(forced!.latest, Version(2, 0, 0));
      expect(forced.minSupported, Version(2, 0, 0));
      expect(
        decideUpdate(current: Version(1, 9, 0), manifest: forced).state,
        UpdateState.force,
      );

      final withMin = parseGitHubReleaseToManifest({
        'tag_name': 'v1.6.0',
        'body': 'minSupported: 1.4.0\nBug fixes',
      });
      expect(withMin!.minSupported, Version(1, 4, 0));
      expect(
        decideUpdate(current: Version(1, 5, 0), manifest: withMin).state,
        UpdateState.optional,
      );
    });

    test('prefers universal release APK when split APKs are present', () {
      final manifest = parseGitHubReleaseToManifest({
        'tag_name': 'v1.7.0',
        'assets': [
          {
            'name': 'pocket_flow-v1.7.0-arm64-v8a-release.apk',
            'browser_download_url': 'https://example.com/arm64.apk',
          },
          {
            'name': 'pocket_flow-v1.7.0-release.apk',
            'browser_download_url': 'https://example.com/universal.apk',
          },
          {
            'name': 'pocket_flow-v1.7.0-x86_64-release.apk',
            'browser_download_url': 'https://example.com/x86_64.apk',
          },
        ],
      });
      expect(manifest, isNotNull);
      expect(manifest!.apkUrl, 'https://example.com/universal.apk');
    });

    test('still recognizes unversioned universal release APK', () {
      final manifest = parseGitHubReleaseToManifest({
        'tag_name': 'v1.7.0',
        'assets': [
          {
            'name': 'pocket_flow-arm64-v8a-release.apk',
            'browser_download_url': 'https://example.com/arm64.apk',
          },
          {
            'name': 'pocket_flow-release.apk',
            'browser_download_url': 'https://example.com/universal.apk',
          },
        ],
      });
      expect(manifest, isNotNull);
      expect(manifest!.apkUrl, 'https://example.com/universal.apk');
    });

    test('selects matching split-ABI APK when preferredAbi is set', () {
      final manifest = parseGitHubReleaseToManifest(
        {
          'tag_name': 'v1.7.0',
          'assets': [
            {
              'name': 'pocket_flow-v1.7.0-release.apk',
              'browser_download_url': 'https://example.com/universal.apk',
            },
            {
              'name': 'pocket_flow-v1.7.0-armeabi-v7a-release.apk',
              'browser_download_url': 'https://example.com/armv7.apk',
            },
            {
              'name': 'pocket_flow-v1.7.0-arm64-v8a-release.apk',
              'browser_download_url': 'https://example.com/arm64.apk',
            },
            {
              'name': 'pocket_flow-v1.7.0-x86_64-release.apk',
              'browser_download_url': 'https://example.com/x86_64.apk',
            },
          ],
        },
        preferredAbi: 'arm64-v8a',
      );
      expect(manifest, isNotNull);
      expect(manifest!.apkUrl, 'https://example.com/arm64.apk');
    });

    test('falls back to universal APK when preferredAbi asset is missing', () {
      final manifest = parseGitHubReleaseToManifest(
        {
          'tag_name': 'v1.7.0',
          'assets': [
            {
              'name': 'pocket_flow-v1.7.0-release.apk',
              'browser_download_url': 'https://example.com/universal.apk',
            },
            {
              'name': 'pocket_flow-v1.7.0-x86_64-release.apk',
              'browser_download_url': 'https://example.com/x86_64.apk',
            },
          ],
        },
        preferredAbi: 'arm64-v8a',
      );
      expect(manifest, isNotNull);
      expect(manifest!.apkUrl, 'https://example.com/universal.apk');
    });

    test('abiFromBuildNumber maps Flutter split-ABI version codes', () {
      expect(abiFromBuildNumber('4'), isNull);
      expect(abiFromBuildNumber('5'), isNull);
      expect(abiFromBuildNumber('1004'), 'armeabi-v7a');
      expect(abiFromBuildNumber('2004'), 'arm64-v8a');
      expect(abiFromBuildNumber('3004'), 'x86_64');
      expect(abiFromBuildNumber(''), isNull);
      expect(abiFromBuildNumber('invalid'), isNull);
    });

    test('parses SHA256SUMS.txt and attaches apkSha256 for matched APK', () {
      const expectedHash =
          'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855';
      const sumsText =
          '$expectedHash  pocket_flow-v1.7.0-arm64-v8a-release.apk\n'
          'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa  pocket_flow-v1.7.0-release.apk\n';

      final parsed = parseSha256Sums(sumsText);
      expect(
        parsed['pocket_flow-v1.7.0-arm64-v8a-release.apk'],
        expectedHash,
      );

      final manifest = parseGitHubReleaseToManifest(
        {
          'tag_name': 'v1.7.0',
          'assets': [
            {
              'name': 'pocket_flow-v1.7.0-release.apk',
              'browser_download_url':
                  'https://example.com/pocket_flow-v1.7.0-release.apk',
            },
            {
              'name': 'pocket_flow-v1.7.0-arm64-v8a-release.apk',
              'browser_download_url':
                  'https://example.com/pocket_flow-v1.7.0-arm64-v8a-release.apk',
            },
          ],
        },
        preferredAbi: 'arm64-v8a',
        sha256SumsText: sumsText,
      );
      expect(manifest, isNotNull);
      expect(manifest!.apkSha256, expectedHash);
    });
  });

  group('GitHubReleaseService checksum verification', () {
    test(
      'installs APK when SHA-256 matches SHA256SUMS.txt and rejects mismatch',
      () async {
        final apkBytes = utf8.encode('fake-apk-binary-payload');
        final validHash = sha256.convert(apkBytes).toString();
        final tempDir = await Directory.systemTemp.createTemp('pf_update_test');
        addTearDown(() => tempDir.delete(recursive: true));

        final openedPaths = <String>[];
        final client = MockClient((request) async {
          if (request.url.path.endsWith('/releases/latest')) {
            return http.Response(
              jsonEncode({
                'tag_name': 'v1.8.0',
                'html_url': 'https://github.com/org/repo/releases/tag/v1.8.0',
                'assets': [
                  {
                    'name': 'pocket_flow-v1.8.0-arm64-v8a-release.apk',
                    'browser_download_url':
                        'https://example.com/pocket_flow-v1.8.0-arm64-v8a-release.apk',
                  },
                  {
                    'name': 'SHA256SUMS.txt',
                    'browser_download_url': 'https://example.com/SHA256SUMS.txt',
                  },
                ],
              }),
              200,
            );
          }
          if (request.url.path.endsWith('/SHA256SUMS.txt')) {
            return http.Response(
              '$validHash  pocket_flow-v1.8.0-arm64-v8a-release.apk\n',
              200,
            );
          }
          if (request.url.path.endsWith('.apk')) {
            return http.Response.bytes(apkBytes, 200);
          }
          return http.Response('Not found', 404);
        });

        final service = GitHubReleaseService(
          client: client,
          tempDirectoryProvider: () async => tempDir,
          installApk: (path) async => openedPaths.add(path),
        );

        final manifest = await service.fetchLatestRelease(
          preferredAbi: 'arm64-v8a',
        );
        expect(manifest, isNotNull);
        expect(manifest!.apkSha256, validHash);

        await service.downloadAndInstallApk(
          manifest.apkUrl!,
          expectedSha256: manifest.apkSha256,
          onProgress: (_) {},
        );
        expect(openedPaths, hasLength(1));

        // Now verify a mismatched checksum deletes the file and skips installer.
        openedPaths.clear();
        await expectLater(
          service.downloadAndInstallApk(
            manifest.apkUrl!,
            expectedSha256:
                '0000000000000000000000000000000000000000000000000000000000000000',
            onProgress: (_) {},
          ),
          throwsStateError,
        );
        expect(openedPaths, isEmpty);
        expect(
          File('${tempDir.path}/pocket_flow_update.apk').existsSync(),
          isFalse,
        );
      },
    );
  });
}
