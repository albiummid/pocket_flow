import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/features/update/domain/github_release_parser.dart';
import 'package:pocket_flow/features/update/domain/update_decision.dart';
import 'package:pocket_flow/features/update/domain/version_manifest.dart';
import 'package:pub_semver/pub_semver.dart';

export 'package:pocket_flow/features/update/presentation/update_sheet.dart'
    show showUpdateSheet;

final currentAppVersionProvider = Provider<Version>((_) => Version(0, 1, 0));

final installedAppVersionProvider = FutureProvider<Version>((ref) async {
  try {
    final info = await PackageInfo.fromPlatform();
    return Version.parse(info.version);
  } on Object {
    return ref.read(currentAppVersionProvider);
  }
});

final versionManifestProvider = Provider<VersionManifest?>(
  (_) =>
      VersionManifest(latest: Version(0, 1, 0), minSupported: Version(0, 1, 0)),
);

final latestReleaseProvider = FutureProvider<VersionManifest?>((ref) async {
  String? preferredAbi;
  try {
    final info = await PackageInfo.fromPlatform();
    preferredAbi = abiFromBuildNumber(info.buildNumber);
  } on Object {
    preferredAbi = null;
  }
  return ref
      .watch(releaseFetcherProvider)
      .fetchLatestRelease(preferredAbi: preferredAbi);
});

final updateDecisionProvider = Provider<UpdateDecision>((ref) {
  final installed = ref.watch(installedAppVersionProvider);
  final current = switch (installed) {
    AsyncData(:final value) => value,
    _ => null,
  };
  if (current == null) {
    return const UpdateDecision(UpdateState.upToDate);
  }
  final manifest =
      ref.watch(latestReleaseProvider).value ??
      ref.watch(versionManifestProvider);
  if (manifest == null) {
    return const UpdateDecision(UpdateState.upToDate);
  }
  return decideUpdate(current: current, manifest: manifest);
});
