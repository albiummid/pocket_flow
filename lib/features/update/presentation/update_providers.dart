import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_flow/features/update/domain/update_decision.dart';
import 'package:pocket_flow/features/update/domain/version_manifest.dart';
import 'package:pub_semver/pub_semver.dart';

final currentAppVersionProvider = Provider<Version>((_) => Version(0, 1, 0));

final versionManifestProvider = Provider<VersionManifest?>(
  (_) =>
      VersionManifest(latest: Version(0, 1, 0), minSupported: Version(0, 1, 0)),
);

final updateDecisionProvider = Provider<UpdateDecision>((ref) {
  final current = ref.watch(currentAppVersionProvider);
  final manifest = ref.watch(versionManifestProvider);
  if (manifest == null) {
    return const UpdateDecision(UpdateState.upToDate);
  }
  return decideUpdate(current: current, manifest: manifest);
});
