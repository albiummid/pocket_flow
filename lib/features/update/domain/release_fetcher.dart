import 'package:pocket_flow/features/update/domain/version_manifest.dart';

/// Fetches the latest release manifest and downloads/installs updates.
abstract interface class ReleaseFetcher {
  Future<VersionManifest?> fetchLatestRelease({String? preferredAbi});

  Future<void> downloadAndInstallApk(
    String apkUrl, {
    String? expectedSha256,
    required void Function(double progress) onProgress,
  });
}
