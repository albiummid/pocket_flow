import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Where the database key lives. The default keeps it in the platform
/// keystore (Android Keystore, iOS Keychain).
abstract interface class DatabaseKeyStore {
  /// Returns the stored key. When none is stored: creates one if
  /// [allowCreate], otherwise throws [DatabaseKeyLostException].
  Future<String> readOrCreateKey({bool allowCreate = true});
}

/// An encrypted database file exists but its key is gone (for example after
/// a keystore reset). A new key would make the data unreadable forever, so
/// the app stops instead of replacing the file or the key.
final class DatabaseKeyLostException implements Exception {
  const DatabaseKeyLostException();

  @override
  String toString() =>
      'DatabaseKeyLostException: the database exists but its key is missing.';
}

final class SecureDatabaseKeyStore implements DatabaseKeyStore {
  const SecureDatabaseKeyStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  static const _name = 'pocket_flow.db.key';

  @override
  Future<String> readOrCreateKey({bool allowCreate = true}) async {
    final existing = await _storage.read(key: _name);
    if (existing != null && existing.length == 64) return existing;
    if (!allowCreate) throw const DatabaseKeyLostException();
    final rng = Random.secure();
    final key = List.generate(
      32,
      (_) => rng.nextInt(256),
    ).map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    await _storage.write(key: _name, value: key);
    return key;
  }
}

/// Opens the encrypted SQLCipher database in a background isolate.
///
/// Requires the `hooks: user_defines: sqlite3: source: sqlcipher` setting in
/// pubspec.yaml. If the plain SQLite build is loaded instead, this throws
/// rather than quietly writing an unencrypted file.
///
/// [databaseFile] defaults to `pocket_flow.db` in the app support directory; tests
/// pass a temporary file.
QueryExecutor openEncryptedConnection({
  DatabaseKeyStore keys = const SecureDatabaseKeyStore(),
  Future<File> Function()? databaseFile,
}) {
  return LazyDatabase(() async {
    final file = await (databaseFile ?? _defaultFile)();
    // Never mint a new key for a database that already holds data.
    final hasData = file.existsSync() && file.lengthSync() > 0;
    final key = await keys.readOrCreateKey(allowCreate: !hasData);
    return NativeDatabase.createInBackground(
      file,
      setup: (rawDb) {
        final cipher = rawDb.select('PRAGMA cipher_version;');
        if (cipher.isEmpty) {
          throw StateError(
            'SQLCipher is not available; refusing to open an unencrypted database.',
          );
        }
        rawDb.execute('PRAGMA key = "x\'$key\'";');
      },
    );
  });
}

Future<File> _defaultFile() async {
  final dir = await getApplicationSupportDirectory();
  return File(p.join(dir.path, 'pocket_flow.db'));
}
