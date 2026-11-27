import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/core/clock.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/core/result.dart';
import 'package:pocket_flow/data/database/app_database.dart';
import 'package:pocket_flow/data/seed.dart';
import 'package:pocket_flow/features/accounts/data/drift_account_repository.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/accounts/domain/account_balances.dart';
import 'package:pocket_flow/features/categories/data/drift_category_repository.dart';
import 'package:pocket_flow/features/transactions/data/drift_transaction_repository.dart';
import 'package:pocket_flow/features/transactions/domain/add_transaction.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

void main() {
  late AppDatabase db;
  late DriftAccountRepository accounts;
  late DriftTransactionRepository txs;
  final today = DateTime(2026, 11, 25, 12);
  const bdt = Currency.bdt;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    accounts = DriftAccountRepository(db);
    txs = DriftTransactionRepository(db);
  });
  tearDown(() => db.close());

  Future<List<AccountWithBalance>> balances() async => withBalances(
    await accounts.watchAll().first,
    await txs.watchNetFlowMinorByAccount().first,
  );

  test('the sample seed reproduces the design figures exactly', () async {
    await seedSampleData(db, today: today);
    final b = await balances();
    expect(spendableTotal(b, bdt), const Money(24835000, bdt)); // ৳ 2,48,350
    expect(creditCardDues(b, bdt), const Money(840000, bdt)); // ৳ 8,400
    expect(savingsTotal(b, bdt), const Money(12000000, bdt)); // ৳ 1,20,000
  });

  test('seeding twice changes nothing', () async {
    await seedSampleData(db, today: today);
    await seedSampleData(db, today: today);
    expect((await accounts.watchAll().first).length, 7);
    expect(
      (await DriftCategoryRepository(db).watchAll().first).length,
      defaultCategories.length,
    );
  });

  test('accounts round trip through the database, enums included', () async {
    const a = Account(
      id: 'a1',
      name: 'Rocket',
      type: AccountType.wallet,
      openingMinor: 12345,
      ownerId: 'wife',
      excludeFromTotals: true,
    );
    await accounts.upsert(a);
    expect(await accounts.byId('a1'), a);
    await accounts.setArchived('a1', archived: true);
    expect((await accounts.byId('a1'))!.archived, isTrue);
    expect(await accounts.byId('missing'), isNull);
  });

  test(
    'use case to repository: an expense lowers the account balance',
    () async {
      await seedSampleData(db, today: today);
      final before = spendableTotal(await balances(), bdt);
      final add = AddTransaction(
        repository: txs,
        clock: FixedClock(today),
        newId: () => 'tx_new',
      );
      final r = await add(
        AddTransactionInput(
          kind: TransactionKind.expense,
          amount: const Money(50000, bdt),
          accountId: 'acc_cash',
          categoryId: 'cat_groceries',
          title: 'Vegetables',
        ),
      );
      expect(r, isA<Ok<Transaction>>());
      expect(
        spendableTotal(await balances(), bdt),
        before - const Money(50000, bdt),
      );
    },
  );

  test(
    'a transfer between spendable accounts leaves the total unchanged',
    () async {
      await seedSampleData(db, today: today);
      final before = spendableTotal(await balances(), bdt);
      final add = AddTransaction(
        repository: txs,
        clock: FixedClock(today),
        newId: () => 'tx_t',
      );
      await add(
        AddTransactionInput(
          kind: TransactionKind.transfer,
          amount: const Money(100000, bdt),
          accountId: 'acc_dbbl',
          toAccountId: 'acc_bkash',
        ),
      );
      final after = await balances();
      expect(spendableTotal(after, bdt), before);
      expect(
        after.firstWhere((i) => i.account.id == 'acc_bkash').balance.minor,
        4235000 + 100000,
      );
    },
  );

  test('watchRange returns only that day, newest first', () async {
    await seedSampleData(db, today: today);
    final start = DateTime(2026, 11, 25);
    final rows = await txs
        .watchRange(start, start.add(const Duration(days: 1)))
        .first;
    expect(rows.map((t) => t.title), ['Weekly bazar', 'Lunch']);
  });

  test(
    'delete removes the transaction and its effect on the balance',
    () async {
      await seedSampleData(db, today: today);
      final before = spendableTotal(await balances(), bdt);
      await txs.delete('tx_bazar');
      expect(
        spendableTotal(await balances(), bdt),
        before + const Money(124000, bdt),
      );
    },
  );

  test('foreign keys are enforced: a transaction cannot point at a missing account', () async {
    final add = AddTransaction(
      repository: txs,
      clock: FixedClock(today),
      newId: () => 'tx_bad',
    );
    await expectLater(
      add(
        AddTransactionInput(
          kind: TransactionKind.expense,
          amount: const Money(100, bdt),
          accountId: 'nope',
        ),
      ),
      throwsA(anything),
    );
  });
}
