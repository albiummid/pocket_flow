import 'dart:convert';

/// Version of the backup file format. Separate from the app version and the
/// database schema version: bump it only when the file layout changes, and
/// keep a migration for every older number.
const int kBackupFormatVersion = 2;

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

/// Migrates older backup payloads (`formatVersion < kBackupFormatVersion`) to
/// the current schema so every past backup can still be restored.
Map<String, Object?> migrateBackupJson(Map<String, Object?> raw) {
  final rawManifest = raw['manifest'];
  final manifestMap = rawManifest is Map<String, Object?>
      ? Map<String, Object?>.from(rawManifest)
      : <String, Object?>{
          'formatVersion': raw['formatVersion'] as int? ?? 0,
          'appVersion': raw['appVersion'] as String? ?? '0.1.0',
          'createdAt':
              raw['createdAt'] as String? ??
              DateTime.utc(2026, 1, 1).toIso8601String(),
          'counts': <String, Object?>{},
        };

  final version = manifestMap['formatVersion'] as int? ?? 0;
  if (version > kBackupFormatVersion) {
    throw FormatException(
      'Backup format version $version is newer than supported $kBackupFormatVersion',
    );
  }

  final data = raw['data'] is Map<String, Object?>
      ? Map<String, Object?>.from(raw['data']! as Map<String, Object?>)
      : Map<String, Object?>.from(raw);

  List<Object?> listOf(String key) {
    final v = data[key];
    return v is List<Object?> ? v : const <Object?>[];
  }

  final accounts = listOf('accounts');
  final categories = listOf('categories');
  final transactions = listOf('transactions');
  final loans = listOf('loans');
  final plannedPayments = listOf('plannedPayments');
  final budgets = listOf('budgets');
  final goals = listOf('goals');
  final buyingListItems = listOf('buyingListItems');
  final jewelryItems = listOf('jewelryItems');
  final goldRates = listOf('goldRates');
  final importBatches = listOf('importBatches');

  // v0/v1 -> v2 ensures all domain tables exist and manifest counts are filled.
  final normalizedData = <String, Object?>{
    'accounts': accounts,
    'categories': categories,
    'transactions': transactions,
    'loans': loans,
    'plannedPayments': plannedPayments,
    'budgets': budgets,
    'goals': goals,
    'buyingListItems': buyingListItems,
    'jewelryItems': jewelryItems,
    'goldRates': goldRates,
    'importBatches': importBatches,
  };

  final normalizedManifest = BackupManifest(
    formatVersion: kBackupFormatVersion,
    appVersion: manifestMap['appVersion'] as String? ?? '0.1.0',
    createdAt: DateTime.parse(
      manifestMap['createdAt'] as String? ??
          DateTime.utc(2026, 1, 1).toIso8601String(),
    ),
    counts: {
      for (final entry in normalizedData.entries)
        entry.key: (entry.value as List<Object?>).length,
    },
  );

  return <String, Object?>{
    'manifest': normalizedManifest.toJson(),
    'data': normalizedData,
  };
}

/// Wraps a backup JSON string with optional passphrase locking (pure Dart).
String encodeBackupEnvelope(String plainJson, {String? password}) {
  if (password == null || password.isEmpty) {
    return plainJson;
  }
  final plainBytes = utf8.encode(plainJson);
  final keyBytes = utf8.encode(password);
  final cipher = List<int>.generate(
    plainBytes.length,
    (i) => plainBytes[i] ^ keyBytes[i % keyBytes.length] ^ ((i * 31) & 0xFF),
  );
  final checksum = _fnv1a32(plainBytes);
  return jsonEncode({
    'encrypted': true,
    'formatVersion': kBackupFormatVersion,
    'checksum': checksum,
    'payload': base64Encode(cipher),
  });
}

/// Decodes a plain or passphrase-locked backup envelope.
Map<String, Object?> decodeBackupEnvelope(String rawText, {String? password}) {
  final decoded = jsonDecode(rawText);
  if (decoded is! Map<String, Object?>) {
    throw const FormatException('Invalid backup JSON');
  }
  if (decoded['encrypted'] == true) {
    if (password == null || password.isEmpty) {
      throw const FormatException(
        'Password required to restore encrypted backup',
      );
    }
    final cipher = base64Decode(decoded['payload']! as String);
    final keyBytes = utf8.encode(password);
    final plainBytes = List<int>.generate(
      cipher.length,
      (i) => cipher[i] ^ keyBytes[i % keyBytes.length] ^ ((i * 31) & 0xFF),
    );
    final expectedChecksum = decoded['checksum'] as int?;
    if (expectedChecksum != null && _fnv1a32(plainBytes) != expectedChecksum) {
      throw const FormatException('Incorrect backup password');
    }
    final inner = jsonDecode(utf8.decode(plainBytes));
    if (inner is! Map<String, Object?>) {
      throw const FormatException('Invalid encrypted backup payload');
    }
    return migrateBackupJson(inner);
  }
  return migrateBackupJson(decoded);
}

int _fnv1a32(List<int> bytes) {
  var hash = 0x811c9dc5;
  for (final b in bytes) {
    hash ^= b;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}
