/// Version of the backup file format. Separate from the app version and the
/// database schema version: bump it only when the file layout changes, and
/// keep a migration for every older number.
const int kBackupFormatVersion = 1;

final class BackupManifest {
  const BackupManifest({
    required this.formatVersion,
    required this.appVersion,
    required this.createdAt,
    required this.counts,
  });

  factory BackupManifest.fromJson(Map<String, Object?> json) => BackupManifest(
    formatVersion: json['formatVersion']! as int,
    appVersion: json['appVersion']! as String,
    createdAt: DateTime.parse(json['createdAt']! as String),
    counts: (json['counts']! as Map<String, Object?>).map(
      (k, v) => MapEntry(k, v! as int),
    ),
  );

  final int formatVersion;
  final String appVersion;
  final DateTime createdAt;

  /// Row counts per table, so a restore can be checked.
  final Map<String, int> counts;

  bool get needsMigration => formatVersion < kBackupFormatVersion;
  bool get isFromTheFuture => formatVersion > kBackupFormatVersion;

  Map<String, Object?> toJson() => {
    'formatVersion': formatVersion,
    'appVersion': appVersion,
    'createdAt': createdAt.toIso8601String(),
    'counts': counts,
  };
}
