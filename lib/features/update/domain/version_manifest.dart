import 'package:pub_semver/pub_semver.dart';

/// The static JSON the app fetches on launch:
///
/// ```json
/// { "latest": "1.4.0", "minSupported": "1.2.0", "blocked": ["1.3.1"],
///   "notes": "...", "storeUrl": "...", "apkUrl": "..." }
/// ```
final class VersionManifest {
  const VersionManifest({
    required this.latest,
    required this.minSupported,
    this.blocked = const [],
    this.notes = '',
    this.storeUrl,
    this.apkUrl,
    this.apkSha256,
  });

  factory VersionManifest.fromJson(Map<String, Object?> json) {
    return VersionManifest(
      latest: Version.parse(json['latest']! as String),
      minSupported: Version.parse(json['minSupported']! as String),
      blocked: [
        for (final v in (json['blocked'] as List<Object?>? ?? const []))
          Version.parse(v! as String),
      ],
      notes: json['notes'] as String? ?? '',
      storeUrl: json['storeUrl'] as String?,
      apkUrl: json['apkUrl'] as String?,
      apkSha256: json['apkSha256'] as String?,
    );
  }

  final Version latest;
  final Version minSupported;
  final List<Version> blocked;
  final String notes;
  final String? storeUrl;
  final String? apkUrl;
  final String? apkSha256;
}
