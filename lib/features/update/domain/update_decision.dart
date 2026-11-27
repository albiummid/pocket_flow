import 'package:pocket_flow/features/update/domain/version_manifest.dart';
import 'package:pub_semver/pub_semver.dart';

enum UpdateState {
  /// Running the latest version.
  upToDate,

  /// A newer version exists; the user may keep going.
  optional,

  /// Older than the minimum supported version; update before continuing.
  force,

  /// This exact version was pulled; update before continuing.
  blocked,
}

final class UpdateDecision {
  const UpdateDecision(this.state);

  final UpdateState state;

  bool get canUseApp =>
      state == UpdateState.upToDate || state == UpdateState.optional;

  /// Always true: a forced or blocked app must still let people take their
  /// data with them.
  bool get canExportBackup => true;
}

UpdateDecision decideUpdate({
  required Version current,
  required VersionManifest manifest,
}) {
  // Build metadata (`1.3.1+5`) never identifies a different release.
  final running = _withoutBuild(current);
  if (manifest.blocked.any((v) => _withoutBuild(v) == running)) {
    return const UpdateDecision(UpdateState.blocked);
  }
  if (running < manifest.minSupported) {
    return const UpdateDecision(UpdateState.force);
  }
  if (running < manifest.latest) {
    return const UpdateDecision(UpdateState.optional);
  }
  return const UpdateDecision(UpdateState.upToDate);
}

Version _withoutBuild(Version v) => Version(
  v.major,
  v.minor,
  v.patch,
  pre: v.preRelease.isEmpty ? null : v.preRelease.join('.'),
);
