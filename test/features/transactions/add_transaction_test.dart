import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/core/clock.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/core/result.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/transactions/domain/add_transaction.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

import '../../support/fakes.dart';

void main() {
  final now = DateTime(2026, 11, 25, 19, 40);
  late InMemoryTransactionRepository repo;
  late AddTransaction add;
  var seq = 0;

  setUp(() {
    repo = InMemoryTransactionRepository();
    seq = 0;
    add = AddTransaction(
      repository: repo,
      accounts: InMemoryAccountRepository(),
      clock: FixedClock(now),
      newId: () => 'id${++seq}',
    );
  });

  Money tk(int taka) => Money(taka * 100, Currency.bdt);

  test(
    'records an expense with the clock time, a fresh id and a trimmed title',
    () async {
      final r = await add(
        AddTransactionInput(
          kind: TransactionKind.expense,
          amount: tk(1240),
          accountId: 'bkash',
          categoryId: 'cat_groceries',
          title: '  Weekly bazar  ',
        ),
      );
      expect(r, isA<Ok<Transaction>>());
      final tx = (r as Ok<Transaction>).value;
      expect(tx.id, 'id1');
      expect(tx.title, 'Weekly bazar');
      expect(tx.occurredAt, now);
      expect(tx.createdAt, now);
      expect(tx.amount, tk(1240));
      expect(repo.items, [tx]);
    },
  );

  test('an explicit date wins over the clock', () async {
    final when = DateTime(2026, 11, 1);
    final r = await add(
      AddTransactionInput(
        kind: TransactionKind.income,
        amount: tk(85000),
        accountId: 'dbbl',
        occurredAt: when,
      ),
    );
    expect((r as Ok<Transaction>).value.occurredAt, when);
  });

  test(
    'zero and negative amounts are refused and nothing is written',
    () async {
      for (final amount in [tk(0), tk(-5)]) {
        final r = await add(
          AddTransactionInput(
            kind: TransactionKind.expense,
            amount: amount,
            accountId: 'a',
          ),
        );
        expect((r as Err<Transaction>).failure.code, FailureCode.invalidAmount);
      }
      expect(repo.items, isEmpty);
    },
  );

  test('a transfer needs a different destination account', () async {
    var r = await add(
      AddTransactionInput(
        kind: TransactionKind.transfer,
        amount: tk(100),
        accountId: 'a',
      ),
    );
    expect(
      (r as Err<Transaction>).failure.code,
      FailureCode.missingDestination,
    );

    r = await add(
      AddTransactionInput(
        kind: TransactionKind.transfer,
        amount: tk(100),
        accountId: 'a',
        toAccountId: 'a',
      ),
    );
    expect(
      (r as Err<Transaction>).failure.code,
      FailureCode.sameAccountTransfer,
    );
    expect(repo.items, isEmpty);
  });

  test(
    'a transfer drops the category; other kinds drop the destination',
    () async {
      final t = await add(
        AddTransactionInput(
          kind: TransactionKind.transfer,
          amount: tk(500),
          accountId: 'bkash',
          toAccountId: 'cash',
          categoryId: 'cat_x',
        ),
      );
      final tx = (t as Ok<Transaction>).value;
      expect(tx.categoryId, isNull);
      expect(tx.toAccountId, 'cash');

      final e = await add(
        AddTransactionInput(
          kind: TransactionKind.expense,
          amount: tk(10),
          accountId: 'bkash',
          toAccountId: 'cash',
        ),
      );
      expect((e as Ok<Transaction>).value.toAccountId, isNull);
    },
  );

  test(
    'net flow: a transfer moves money between accounts and totals stay equal',
    () async {
      await add(
        AddTransactionInput(
          kind: TransactionKind.income,
          amount: tk(1000),
          accountId: 'bank',
        ),
      );
      await add(
        AddTransactionInput(
          kind: TransactionKind.expense,
          amount: tk(200),
          accountId: 'bank',
        ),
      );
      await add(
        AddTransactionInput(
          kind: TransactionKind.transfer,
          amount: tk(300),
          accountId: 'bank',
          toAccountId: 'cash',
        ),
      );
      final flow = await repo.watchNetFlowMinorByAccount().first;
      expect(flow['bank'], 50000);
      expect(flow['cash'], 30000);
    },
  );

  group('currency check', () {
    Account acct(String id, String currency) => Account(
      id: id,
      name: id,
      type: AccountType.bank,
      currencyCode: currency,
    );

    AddTransaction withAccounts(List<Account> accounts) => AddTransaction(
      repository: repo,
      accounts: InMemoryAccountRepository(accounts),
      clock: FixedClock(now),
      newId: () => 'id${++seq}',
    );

    test('an amount in another currency than the account is refused', () async {
      final r = await withAccounts([acct('usd', 'USD')])(
        AddTransactionInput(
          kind: TransactionKind.expense,
          amount: tk(10),
          accountId: 'usd',
        ),
      );
      expect(
        (r as Err<Transaction>).failure.code,
        FailureCode.currencyMismatch,
      );
      expect(repo.items, isEmpty);
    });

    test(
      'a transfer between accounts of different currency is refused',
      () async {
        final r = await withAccounts([acct('bdt', 'BDT'), acct('usd', 'USD')])(
          AddTransactionInput(
            kind: TransactionKind.transfer,
            amount: tk(10),
            accountId: 'bdt',
            toAccountId: 'usd',
          ),
        );
        expect(
          (r as Err<Transaction>).failure.code,
          FailureCode.currencyMismatch,
        );
      },
    );

    test('matching currency is accepted', () async {
      final r = await withAccounts([acct('bdt', 'BDT')])(
        AddTransactionInput(
          kind: TransactionKind.expense,
          amount: tk(10),
          accountId: 'bdt',
        ),
      );
      expect(r, isA<Ok<Transaction>>());
    });
  });
}
