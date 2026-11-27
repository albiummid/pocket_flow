import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/data/database/app_database.dart';
import 'package:pocket_flow/data/database/connection.dart';

final class _FixedKey implements DatabaseKeyStore {
  const _FixedKey(this.key);

  final String key;

  @override
  Future<String> readOrCreateKey({bool allowCreate = true}) async => key;
}

/// A key store whose key is gone (keystore reset).
final class _LostKey implements DatabaseKeyStore {
  const _LostKey();

  @override
  Future<String> readOrCreateKey({bool allowCreate = true}) async {
    if (!allowCreate) throw const DatabaseKeyLostException();
    return 'c3' * 32;
  }
}

void main() {
  // These tests deliberately open the same file more than once, one after
  // another (never at the same time).
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory dir;
  late File file;
  final keyA = 'a1' * 32; // 64 hex characters
  final keyB = 'b2' * 32;

  AppDatabase open(String key) => AppDatabase(
    openEncryptedConnection(
      keys: _FixedKey(key),
      databaseFile: () async => file,
    ),
  );

  setUp(() {
    dir = Directory.systemTemp.createTempSync('pocket_flow_enc');
    file = File('${dir.path}/test.db');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  test(
    'the file on disk is encrypted: no SQLite header, no readable data',
    () async {
      final db = open(keyA);
      await db
          .into(db.accounts)
          .insert(
            AccountsCompanion.insert(
              id: 'a',
              name: 'Secret account name',
              type: 'cash',
            ),
          );
      await db.close();

      final bytes = file.readAsBytesSync();
      expect(bytes, isNotEmpty);
      expect(latin1.decode(bytes.take(15).toList()), isNot('SQLite format 3'));
      expect(
        latin1.decode(bytes, allowInvalid: true),
        isNot(contains('Secret account name')),
      );
    },
  );

  test('the right key reads the data back; a wrong key cannot', () async {
    var db = open(keyA);
    await db
        .into(db.accounts)
        .insert(
          AccountsCompanion.insert(id: 'a', name: 'Savings', type: 'bank'),
        );
    await db.close();

    db = open(keyA);
    expect((await db.select(db.accounts).get()).single.name, 'Savings');
    await db.close();

    db = open(keyB);
    await expectLater(db.select(db.accounts).get(), throwsA(anything));
    // Windows keeps the file locked until the failed connection is closed.
    await db.close().catchError((Object _) {});
  });

  test('an existing database never gets a new key minted for it', () async {
    final db = open(keyA);
    await db
        .into(db.accounts)
        .insert(AccountsCompanion.insert(id: 'a', name: 'A', type: 'cash'));
    await db.close();

    final lost = AppDatabase(
      openEncryptedConnection(
        keys: const _LostKey(),
        databaseFile: () async => file,
      ),
    );
    await expectLater(
      lost.select(lost.accounts).get(),
      throwsA(isA<DatabaseKeyLostException>()),
    );
    await lost.close().catchError((Object _) {});
  });
}
