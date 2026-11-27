import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/core/clock.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/data/database/app_database.dart';
import 'package:pocket_flow/data/seed.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/import_export/data/drift_backup_repository.dart';
import 'package:pocket_flow/features/import_export/data/drift_import_batch_repository.dart';
import 'package:pocket_flow/features/import_export/domain/backup_format.dart';
import 'package:pocket_flow/features/import_export/domain/csv_export.dart';
import 'package:pocket_flow/features/import_export/domain/import_adapter.dart';
import 'package:pocket_flow/features/import_export/domain/import_adapters.dart';
import 'package:pocket_flow/features/import_export/domain/import_batch.dart';
import 'package:pocket_flow/features/transactions/data/drift_transaction_repository.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

void main() {
  test('IvyWalletImportAdapter parses expense, income and transfer rows', () {
    const csv =
        'Date,Title,Category,Account,Amount,Currency,Type,To Account,Description\n'
        '2026-11-20T10:00:00,Bazar,Groceries,bKash,-1240,BDT,Expense,,Weekly veggies\n'
        '2026-11-01T09:00:00,Salary,Salary,DBBL,85000,BDT,Income,,Nov salary\n'
        '2026-11-05T14:00:00,Topup,,DBBL,5000,BDT,Transfer,bKash,\n';

    const adapter = IvyWalletImportAdapter();
    const source = ImportSource(fileName: 'ivy.csv', text: csv);
    expect(adapter.canRead(source), isTrue);

    final preview = adapter.preview(source);
    expect(preview.errors, isEmpty);
    expect(preview.rows.length, 3);
    expect(preview.rows[0].kind, TransactionKind.expense);
    expect(preview.rows[0].amount, const Money(124000, Currency.bdt));
    expect(preview.rows[1].kind, TransactionKind.income);
    expect(preview.rows[2].kind, TransactionKind.transfer);
    expect(preview.rows[2].toAccountName, 'bKash');
  });

  test('MonefyImportAdapter parses dd/MM/yyyy and signed amounts', () {
    const csv =
        'date,account,category,amount,currency,description\n'
        '20/11/2026,Cash,Food,-320.50,BDT,"Lunch, tea"\n'
        '01/11/2026,DBBL,Salary,85000,BDT,Monthly pay\n';

    const adapter = MonefyImportAdapter();
    final preview = adapter.preview(
      const ImportSource(fileName: 'monefy.csv', text: csv),
    );
    expect(preview.errors, isEmpty);
    expect(preview.rows.length, 2);
    expect(preview.rows[0].kind, TransactionKind.expense);
    expect(preview.rows[0].amount, const Money(32050, Currency.bdt));
    expect(preview.rows[0].title, 'Lunch, tea');
    expect(preview.rows[1].kind, TransactionKind.income);
  });

  test('GenericCsvImportAdapter auto-detects columns and flags duplicates', () {
    const csv =
        'Occurred,Memo,Sum,Kind,Wallet\n'
        '2026-11-25,Weekly bazar,-1240,expense,bKash\n'
        '2026-11-26,Coffee,-150,expense,Cash\n';

    const adapter = GenericCsvImportAdapter();
    final preview = adapter.preview(
      const ImportSource(fileName: 'bank.csv', text: csv),
    );
    expect(preview.rows.length, 2);

    final existing = [
      Transaction(
        id: 'tx_1',
        kind: TransactionKind.expense,
        amountMinor: 124000,
        currencyCode: 'BDT',
        accountId: 'bkash',
        title: 'Weekly bazar',
        occurredAt: DateTime(2026, 11, 25, 19),
        createdAt: DateTime(2026, 11, 25, 19),
      ),
    ];
    final dups = findDuplicateImportIndices(preview.rows, existing);
    expect(dups, {0});
  });

  test('exportTransactionsCsv escapes commas and quotes', () {
    final csv = exportTransactionsCsv(
      [
        Transaction(
          id: 't1',
          kind: TransactionKind.expense,
          amountMinor: 12550,
          currencyCode: 'BDT',
          accountId: 'acc_1',
          title: 'Tea, snacks',
          note: 'With "friends"',
          occurredAt: DateTime(2026, 11, 25, 12),
          createdAt: DateTime(2026, 11, 25, 12),
        ),
      ],
      accounts: const {
        'acc_1': Account(id: 'acc_1', name: 'Cash', type: AccountType.cash),
      },
    );
    expect(csv, contains('"Tea, snacks"'));
    expect(csv, contains('"With ""friends"""'));
    expect(csv, contains('125.5'));
  });

  test('backup migration upgrades v1 payload and supports password lock', () {
    final v1Json = jsonEncode({
      'manifest': {
        'formatVersion': 1,
        'appVersion': '0.0.9',
        'createdAt': '2026-11-01T10:00:00.000Z',
        'counts': {'accounts': 1},
      },
      'data': {
        'accounts': [
          {'id': 'a1', 'name': 'Cash', 'type': 'cash'},
        ],
      },
    });

    final locked = encodeBackupEnvelope(v1Json, password: 'secret');
    expect(() => decodeBackupEnvelope(locked), throwsFormatException);
    expect(
      () => decodeBackupEnvelope(locked, password: 'wrong'),
      throwsFormatException,
    );

    final restored = decodeBackupEnvelope(locked, password: 'secret');
    final manifest = BackupManifest.fromJson(
      restored['manifest']! as Map<String, Object?>,
    );
    expect(manifest.formatVersion, kBackupFormatVersion);
    expect(manifest.counts['accounts'], 1);
    expect(manifest.counts['jewelryItems'], 0);
  });

  test('DriftBackupRepository round-trips full DB and ImportBatch commits/undoes atomically', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final today = DateTime(2026, 11, 25, 12);
    await seedSampleData(db, today: today);

    final backupRepo = DriftBackupRepository(db, FixedClock(today));
    final payload = await backupRepo.exportBackupJson(password: 'pass123');

    final batchRepo = DriftImportBatchRepository(db);
    final txRepo = DriftTransactionRepository(db);
    final beforeCount =
        (await txRepo.watchRange(DateTime(2020), DateTime(2030)).first).length;

    final batch = ImportBatch(
      id: 'batch_1',
      sourceApp: 'Monefy',
      fileName: 'monefy.csv',
      createdAt: today,
      rowCount: 1,
    );
    await batchRepo.commitBatch(
      batch: batch,
      newAccounts: const [],
      transactions: [
        Transaction(
          id: 'imp_1',
          kind: TransactionKind.expense,
          amountMinor: 50000,
          currencyCode: 'BDT',
          accountId: 'acc_cash',
          title: 'Imported tea',
          occurredAt: today,
          createdAt: today,
          source: TransactionSource.import,
          importBatchId: 'batch_1',
        ),
      ],
    );

    final afterCommit = await txRepo
        .watchRange(DateTime(2020), DateTime(2030))
        .first;
    expect(afterCommit.length, beforeCount + 1);

    await batchRepo.undoBatch('batch_1');
    final afterUndo = await txRepo
        .watchRange(DateTime(2020), DateTime(2030))
        .first;
    expect(afterUndo.length, beforeCount);

    final restoredCounts = await backupRepo.restoreBackupJson(
      payload,
      password: 'pass123',
    );
    expect(restoredCounts['accounts'], 7);
    expect(restoredCounts['jewelryItems'], 4);
  });
}
