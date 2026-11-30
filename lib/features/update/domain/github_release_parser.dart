import 'dart:convert';

import 'package:pocket_flow/features/update/domain/version_manifest.dart';
import 'package:pub_semver/pub_semver.dart';

/// Derives a [VersionManifest] from a GitHub `releases/latest` payload.
///
/// Prefers an attached `version.json` asset when [versionJsonAssetText] is
/// provided, falling back to `tag_name`, release `body` markers
/// (`minSupported: X.Y.Z` / `[force]`), `html_url`, and any `.apk` asset.
VersionManifest? parseGitHubReleaseToManifest(
  Map<String, Object?> releaseJson, {
  String? versionJsonAssetText,
  String? preferredAbi,
  String? sha256SumsText,
}) {
  final htmlUrl = releaseJson['html_url'] as String?;
  final apkAsset = _findApkAsset(
    releaseJson['assets'],
    preferredAbi: preferredAbi,
  );
  final apkUrl = apkAsset?.url;
  final sums = sha256SumsText != null && sha256SumsText.trim().isNotEmpty
      ? parseSha256Sums(sha256SumsText)
      : const <String, String>{};
  final assetSha256 = _lookupApkSha256(sums, assetName: apkAsset?.name);

  if (versionJsonAssetText != null && versionJsonAssetText.trim().isNotEmpty) {
    final decoded = jsonDecode(versionJsonAssetText);
    if (decoded is Map<String, Object?>) {
      final parsed = VersionManifest.fromJson(decoded);
      return VersionManifest(
        latest: parsed.latest,
        minSupported: parsed.minSupported,
        blocked: parsed.blocked,
        notes: parsed.notes,
        storeUrl: parsed.storeUrl ?? htmlUrl,
        apkUrl: parsed.apkUrl ?? apkUrl,
        apkSha256: parsed.apkSha256 ?? assetSha256,
      );
    }
  }

  final rawTag = releaseJson['tag_name'] as String?;
  if (rawTag == null || rawTag.trim().isEmpty) return null;
  final normalizedTag = rawTag.trim().replaceFirst(RegExp(r'^[vV]'), '');
  final Version latest;
  try {
    latest = Version.parse(normalizedTag);
  } on FormatException {
    return null;
  }

  final body = (releaseJson['body'] as String? ?? '').trim();
  final minMatch = RegExp(
    r'minSupported\s*:\s*v?(\d+\.\d+\.\d+(?:[-+][^\s]+)?)',
    caseSensitive: false,
  ).firstMatch(body);
  final isForce = RegExp(r'\[force\]', caseSensitive: false).hasMatch(body);

  Version minSupported = Version(0, 0, 0);
  if (minMatch != null) {
    try {
      minSupported = Version.parse(minMatch.group(1)!);
    } on FormatException {
      minSupported = isForce ? latest : Version(0, 0, 0);
    }
  } else if (isForce) {
    minSupported = latest;
  }

  return VersionManifest(
    latest: latest,
    minSupported: minSupported,
    notes: body,
    storeUrl: htmlUrl,
    apkUrl: apkUrl,
    apkSha256: assetSha256,
  );
}

/// Parses a `SHA256SUMS.txt` file into a map of filename -> lowercase hex digest.
Map<String, String> parseSha256Sums(String text) {
  final result = <String, String>{};
  final linePattern = RegExp(r'^([a-fA-F0-9]{64})\s+[* ]?(.+)$');
  for (final rawLine in const LineSplitter().convert(text)) {
    final line = rawLine.trim();
    if (line.isEmpty) continue;
    final match = linePattern.firstMatch(line);
    if (match == null) continue;
    final digest = match.group(1)!.toLowerCase();
    final filename = match.group(2)!.trim();
    if (filename.isNotEmpty) {
      result[filename] = digest;
    }
  }
  return result;
}

String? _lookupApkSha256(Map<String, String> sums, {String? assetName}) {
  if (sums.isEmpty || assetName == null) return null;
  return sums[assetName];
}

/// Infers the split-APK ABI from Flutter's Android `versionCode` (`buildNumber`).
///
/// Flutter's `--split-per-abi` adds `1000 * abiCode` to `flutter.versionCode`:
/// `1` = `armeabi-v7a`, `2` = `arm64-v8a`, `3` = `x86_64`.
/// Returns `null` for universal (all-in-one) builds or unparseable values.
String? abiFromBuildNumber(String buildNumber) {
  final code = int.tryParse(buildNumber.trim());
  if (code == null || code < 1000) return null;
  return switch (code ~/ 1000) {
    1 => 'armeabi-v7a',
    2 => 'arm64-v8a',
    3 => 'x86_64',
    _ => null,
  };
}

final _universalApkNamePattern = RegExp(
  r'^(?:pocket_flow-(?:v?\d+\.\d+\.\d+(?:\+\d+)?-)?release|app-release)\.apk$',
  caseSensitive: false,
);

({String name, String url})? _findApkAsset(
  Object? assets, {
  String? preferredAbi,
}) {
  if (assets is! List) return null;
  final abiPattern = preferredAbi == null || preferredAbi.isEmpty
      ? null
      : RegExp(
          '-${RegExp.escape(preferredAbi)}(?:-release)?\\.apk\$',
          caseSensitive: false,
        );
  ({String name, String url})? universalAsset;
  ({String name, String url})? fallbackAsset;
  for (final item in assets) {
    if (item is! Map) continue;
    final name = item['name'];
    final url = item['browser_download_url'];
    if (name is String &&
        name.toLowerCase().endsWith('.apk') &&
        url is String &&
        url.isNotEmpty) {
      if (abiPattern != null && abiPattern.hasMatch(name)) {
        return (name: name, url: url);
      }
      if (universalAsset == null && _universalApkNamePattern.hasMatch(name)) {
        universalAsset = (name: name, url: url);
      }
      fallbackAsset ??= (name: name, url: url);
    }
  }
  return universalAsset ?? fallbackAsset;
}
