import 'dart:convert';
import 'dart:io';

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
  GitHubReleaseService({http.Client? client, this.repoSlug = kGitHubRepoSlug})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String repoSlug;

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
      final assets = decoded['assets'];
      if (assets is List) {
        for (final asset in assets) {
          if (asset is Map &&
              asset['name'] == 'version.json' &&
              asset['browser_download_url'] is String) {
            final assetUri = Uri.parse(asset['browser_download_url'] as String);
            final assetRes = await _client.get(assetUri);
            if (assetRes.statusCode == 200) {
              versionJsonText = assetRes.body;
            }
            break;
          }
        }
      }

      return parseGitHubReleaseToManifest(
        decoded,
        versionJsonAssetText: versionJsonText,
        preferredAbi: preferredAbi,
      );
    } on Object {
      return null;
    }
  }

  @override
  Future<void> downloadAndInstallApk(
    String apkUrl, {
    required void Function(double progress) onProgress,
  }) async {
    final req = http.Request('GET', Uri.parse(apkUrl));
    final res = await _client.send(req);
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw HttpException('Failed to download APK (${res.statusCode})');
    }
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, 'pocket_flow_update.apk'));
    final sink = file.openWrite();
    final total = res.contentLength ?? 0;
    var received = 0;
    var lastReportedPercent = -1;
    try {
      await for (final chunk in res.stream) {
        sink.add(chunk);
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
    } finally {
      await sink.close();
    }
    final openResult = await OpenFilex.open(file.path);
    if (openResult.type != ResultType.done) {
      throw StateError(openResult.message);
    }
  }
}
