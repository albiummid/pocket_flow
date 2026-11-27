import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/data/database/app_database.dart';
import 'package:pocket_flow/features/accounts/data/drift_account_repository.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/transactions/data/drift_transaction_repository.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

/// The original Dart fold. Kept here as the oracle: the SQL query must match
/// it for every fixture.
Map<String, int> dartFoldNetFlow(List<Transaction> txs) {
  final flow = <String, int>{};
  for (final t in txs) {
    switch (t.kind) {
      case TransactionKind.income:
        flow[t.accountId] = (flow[t.accountId] ?? 0) + t.amountMinor;
      case TransactionKind.expense:
        flow[t.accountId] = (flow[t.accountId] ?? 0) - t.amountMinor;
      case TransactionKind.transfer:
        flow[t.accountId] = (flow[t.accountId] ?? 0) - t.amountMinor;
        final to = t.toAccountId;
        if (to != null) flow[to] = (flow[to] ?? 0) + t.amountMinor;
    }
  }
  return flow;
}

Transaction tx(
  String id,
  TransactionKind kind,
  int amount,
  String account, {
  String? to,
  DateTime? at,
}) => Transaction(
  id: id,
  kind: kind,
  amountMinor: amount,
  currencyCode: 'BDT',
  accountId: account,
  toAccountId: to,
  occurredAt: at ?? DateTime(2026, 11, 20, 12),
  createdAt: DateTime(2026, 11, 20, 12),
);

void main() {
  late AppDatabase db;
  late DriftAccountRepository accounts;
  late DriftTransactionRepository txs;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    accounts = DriftAccountRepository(db);
    txs = DriftTransactionRepository(db);
    for (final id in ['a1', 'a2', 'a3']) {
      await accounts.upsert(
        Account(id: id, name: id, type: AccountType.wallet),
      );
    }
  });

  tearDown(() => db.close());

  final fixture = <Transaction>[
    tx('t1', TransactionKind.income, 50000, 'a1'),
    tx('t2', TransactionKind.expense, 12000, 'a1'),
    tx('t3', TransactionKind.transfer, 30000, 'a1', to: 'a2'),
    tx('t4', TransactionKind.transfer, 5000, 'a2'), // no destination
    tx('t5', TransactionKind.expense, 7000, 'a2'),
  ];

  Future<void> seed(List<Transaction> list) async {
    for (final t in list) {
      await txs.add(t);
    }
  }

  test(
    'SQL net flow matches the Dart fold and the hand-checked values',
    () async {
      await seed(fixture);
      final flow = await txs.watchNetFlowMinorByAccount().first;
      expect(flow, dartFoldNetFlow(fixture));
      // Hand check: a1 = 50000 - 12000 - 30000; a2 = 30000 - 5000 - 7000.
      expect(flow, {'a1': 8000, 'a2': 18000});
    },
  );

  test('empty ledger gives an empty map', () async {
    expect(await txs.watchNetFlowMinorByAccount().first, isEmpty);
  });

  test(
    'each account appears once even when it is both source and destination',
    () async {
      await seed([
        tx('x1', TransactionKind.transfer, 100, 'a1', to: 'a2'),
        tx('x2', TransactionKind.transfer, 40, 'a2', to: 'a1'),
      ]);
      final flow = await txs.watchNetFlowMinorByAccount().first;
      expect(flow.keys.toList()..sort(), ['a1', 'a2']);
      expect(flow, {'a1': -60, 'a2': 60});
    },
  );

  test('re-emits after insert, update and delete', () async {
    final stream = txs.watchNetFlowMinorByAccount();

    Future<void> until(
      bool Function(Map<String, int>) done,
      Future<void> Function() change,
    ) async {
      final seen = stream.firstWhere(done);
      await change();
      await seen;
    }

    await until(
      (m) => m['a1'] == 50000,
      () => txs.add(tx('u1', TransactionKind.income, 50000, 'a1')),
    );
    await until(
      (m) => m['a1'] == 60000,
      () => txs.update(tx('u1', TransactionKind.income, 60000, 'a1')),
    );
    await until(
      (m) => m['a1'] == 48000,
      () => txs.add(tx('u2', TransactionKind.expense, 12000, 'a1')),
    );
    await until((m) => m['a1'] == -12000, () => txs.delete('u1'));
    await until((m) => m.isEmpty, () => txs.delete('u2'));
  });

  group('paging and range totals', () {
    // 250 expenses, one per hour, all on 2026-11-20 and later.
    final start = DateTime(2026, 11, 1);
    final end = DateTime(2026, 12, 1);
    final many = [
      for (var i = 0; i < 250; i++)
        tx(
          'p${i.toString().padLeft(3, '0')}',
          TransactionKind.expense,
          100 + i,
          'a1',
          at: start.add(Duration(hours: i)),
        ),
    ];

    test(
      'limit and offset return the right page in newest-first order',
      () async {
        await seed(many);
        final page = await txs
            .watchRange(start, end, limit: 100, offset: 100)
            .first;
        expect(page.length, 100);
        // Newest first: index 0 is p249, so offset 100 starts at p149.
        expect(page.first.id, 'p149');
        expect(page.last.id, 'p050');
      },
    );

    test('no limit returns the whole range', () async {
      await seed(many);
      expect(await txs.watchRange(start, end).first, hasLength(250));
    });

    test('range totals ignore paging and match the full sum', () async {
      await seed(many);
      final full = await txs
          .watchSumRangeMinor(start, end, currencyCode: 'BDT')
          .first;
      final expected = many.fold<int>(0, (s, t) => s + t.amountMinor);
      expect(full, {TransactionKind.expense: expected});
      // A page does not change the totals: the sum query has no limit.
      final paged = await txs.watchRange(start, end, limit: 1).first;
      expect(paged, hasLength(1));
      expect(
        await txs.watchSumRangeMinor(start, end, currencyCode: 'BDT').first,
        full,
      );
    });

    test('totals respect the currency and the exclusive end', () async {
      await seed([
        tx('s1', TransactionKind.income, 900, 'a1', at: DateTime(2026, 11, 5)),
        tx('s2', TransactionKind.income, 50, 'a1', at: end), // excluded
        tx('s3', TransactionKind.income, 70, 'a1', at: DateTime(2026, 10, 31)),
      ]);
      expect(
        await txs.watchSumRangeMinor(start, end, currencyCode: 'BDT').first,
        {TransactionKind.income: 900},
      );
      expect(
        await txs.watchSumRangeMinor(start, end, currencyCode: 'USD').first,
        isEmpty,
      );
    });
  });
}
