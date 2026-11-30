import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pocket_flow/features/update/domain/github_release_parser.dart';
import 'package:pocket_flow/features/update/domain/release_fetcher.dart';
import 'package:pocket_flow/features/update/domain/version_manifest.dart';

const String kGitHubRepoSlug = 'albiummid/pocket_flow';

/// Queries GitHub Releases for app updates and downloads Android `.apk` assets.
final class GitHubReleaseService implements ReleaseFetcher {
  GitHubReleaseService({
    http.Client? client,
    this.repoSlug = kGitHubRepoSlug,
    Future<Directory> Function()? tempDirectoryProvider,
    Future<void> Function(String path)? installApk,
  }) : _client = client ?? http.Client(),
       _tempDirectoryProvider = tempDirectoryProvider ?? getTemporaryDirectory,
       _installApk = installApk ?? _defaultInstallApk;

  final http.Client _client;
  final String repoSlug;
  final Future<Directory> Function() _tempDirectoryProvider;
  final Future<void> Function(String path) _installApk;

  static Future<void> _defaultInstallApk(String path) async {
    final openResult = await OpenFilex.open(path);
    if (openResult.type != ResultType.done) {
      throw StateError(openResult.message);
    }
  }

  Future<String?> _fetchTextAsset(String url) async {
    final res = await _client.get(Uri.parse(url));
    return res.statusCode == 200 ? res.body : null;
  }

  @override
  Future<VersionManifest?> fetchLatestRelease({String? preferredAbi}) async {
    try {
      final uri = Uri.https(
        'api.github.com',
        '/repos/$repoSlug/releases/latest',
      );
      final response = await _client.get(
        uri,
        headers: const {'Accept': 'application/vnd.github+json'},
      );
      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, Object?>) return null;

      String? versionJsonText;
      String? sha256SumsText;
      final assets = decoded['assets'];
      if (assets is List) {
        for (final asset in assets) {
          if (asset is! Map) continue;
          final name = asset['name'];
          final url = asset['browser_download_url'];
          if (url is! String) continue;
          if (name == 'version.json' && versionJsonText == null) {
            versionJsonText = await _fetchTextAsset(url);
          } else if (name == 'SHA256SUMS.txt' && sha256SumsText == null) {
            sha256SumsText = await _fetchTextAsset(url);
          }
        }
      }

      return parseGitHubReleaseToManifest(
        decoded,
        versionJsonAssetText: versionJsonText,
        preferredAbi: preferredAbi,
        sha256SumsText: sha256SumsText,
      );
    } on Object {
      return null;
    }
  }

  @override
  Future<void> downloadAndInstallApk(
    String apkUrl, {
    String? expectedSha256,
    required void Function(double progress) onProgress,
  }) async {
    final req = http.Request('GET', Uri.parse(apkUrl));
    final res = await _client.send(req);
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw HttpException('Failed to download APK (${res.statusCode})');
    }
    final dir = await _tempDirectoryProvider();
    final file = File(p.join(dir.path, 'pocket_flow_update.apk'));
    final sink = file.openWrite();
    final digestSink = _SingleDigestSink();
    final hasher = sha256.startChunkedConversion(digestSink);
    final total = res.contentLength ?? 0;
    var received = 0;
    var lastReportedPercent = -1;
    try {
      await for (final chunk in res.stream) {
        sink.add(chunk);
        hasher.add(chunk);
        received += chunk.length;
        if (total > 0) {
          final progress = (received / total).clamp(0.0, 1.0);
          final percent = (progress * 100).floor();
          if (percent != lastReportedPercent) {
            lastReportedPercent = percent;
            onProgress(progress);
          }
        }
      }
      await sink.flush();
      hasher.close();
    } finally {
      await sink.close();
    }

    if (expectedSha256 != null && expectedSha256.trim().isNotEmpty) {
      final actual = digestSink.digest.toString().toLowerCase();
      final expected = expectedSha256.trim().toLowerCase();
      if (actual != expected) {
        if (file.existsSync()) {
          await file.delete();
        }
        throw StateError(
          'Downloaded APK checksum mismatch (expected $expected, got $actual)',
        );
      }
    }

    await _installApk(file.path);
  }
}

final class _SingleDigestSink implements Sink<Digest> {
  Digest? _digest;

  Digest get digest => _digest!;

  @override
  void add(Digest data) => _digest = data;

  @override
  void close() {}
}
