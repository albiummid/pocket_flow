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
import 'package:pocket_flow/features/import_export/data/drift_import_batch_repository.dart';
import 'package:pocket_flow/features/import_export/domain/import_batch.dart';
import 'package:pocket_flow/features/jewelry/data/drift_jewelry_repository.dart';
import 'package:pocket_flow/features/jewelry/domain/gold_rate.dart';
import 'package:pocket_flow/features/jewelry/domain/jewelry_item.dart';
import 'package:pocket_flow/features/loans/data/drift_loan_repository.dart';
import 'package:pocket_flow/features/loans/domain/loan.dart';
import 'package:pocket_flow/features/plan/data/drift_budget_repository.dart';
import 'package:pocket_flow/features/plan/data/drift_goal_repository.dart';
import 'package:pocket_flow/features/plan/data/drift_planned_payment_repository.dart';
import 'package:pocket_flow/features/plan/domain/budget.dart';
import 'package:pocket_flow/features/plan/domain/goal.dart';
import 'package:pocket_flow/features/plan/domain/planned_payment.dart';
import 'package:pocket_flow/features/speed_entry/data/drift_buying_list_repository.dart';
import 'package:pocket_flow/features/speed_entry/domain/buying_list_item.dart';
import 'package:pocket_flow/features/transactions/data/drift_transaction_repository.dart';
import 'package:pocket_flow/features/transactions/domain/add_transaction.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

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
        accounts: accounts,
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
        accounts: accounts,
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
      accounts: accounts,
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

  test(
    'update and watchByAccount reflect edited and transfer transactions',
    () async {
      await seedSampleData(db, today: today);
      final original = (await txs.byId('tx_bazar'))!;
      await txs.update(
        original.copyWith(title: 'Updated bazar', amountMinor: 200000),
      );
      final updated = await txs.byId('tx_bazar');
      expect(updated?.title, 'Updated bazar');
      expect(updated?.amountMinor, 200000);

      final bkashTxs = await txs.watchByAccount('acc_bkash').first;
      expect(bkashTxs.map((t) => t.id), containsAll(['tx_bazar', 'tx_desco']));
      expect(bkashTxs.any((t) => t.id == 'tx_rent'), isFalse);
    },
  );

  test('migrates v1 database to v2 with loans table intact', () async {
    final raw = sql.sqlite3.openInMemory();
    raw.execute('''
      CREATE TABLE accounts (
        id TEXT NOT NULL PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        currency_code TEXT NOT NULL DEFAULT 'BDT',
        opening_minor INTEGER NOT NULL DEFAULT 0,
        owner_id TEXT NOT NULL DEFAULT 'household',
        exclude_from_totals INTEGER NOT NULL DEFAULT 0,
        archived INTEGER NOT NULL DEFAULT 0,
        color_key TEXT NULL
      );
      CREATE TABLE categories (
        id TEXT NOT NULL PRIMARY KEY,
        name_en TEXT NOT NULL,
        name_bn TEXT NOT NULL,
        kind TEXT NOT NULL,
        icon_key TEXT NOT NULL,
        color_key TEXT NOT NULL,
        parent_id TEXT NULL
      );
      CREATE TABLE transactions (
        id TEXT NOT NULL PRIMARY KEY,
        kind TEXT NOT NULL,
        amount_minor INTEGER NOT NULL,
        currency_code TEXT NOT NULL,
        account_id TEXT NOT NULL REFERENCES accounts (id),
        to_account_id TEXT NULL REFERENCES accounts (id),
        category_id TEXT NULL REFERENCES categories (id),
        title TEXT NOT NULL DEFAULT '',
        note TEXT NOT NULL DEFAULT '',
        occurred_at INTEGER NOT NULL,
        created_at INTEGER NOT NULL,
        source TEXT NOT NULL DEFAULT 'manual',
        import_batch_id TEXT NULL,
        recurring_id TEXT NULL
      );
      INSERT INTO accounts (id, name, type, opening_minor)
        VALUES ('acc_1', 'Cash', 'cash', 50000);
      PRAGMA user_version = 1;
    ''');

    final migratedDb = AppDatabase(NativeDatabase.opened(raw));
    addTearDown(migratedDb.close);

    final migratedAccounts = await DriftAccountRepository(migratedDb)
        .watchAll()
        .first;
    expect(migratedAccounts.single.name, 'Cash');

    final loanRepo = DriftLoanRepository(migratedDb);
    final loan = Loan(
      id: 'loan_1',
      personName: 'Karim',
      direction: LoanDirection.lent,
      principalMinor: 1000000,
      dueDate: DateTime(2026, 12, 10),
      createdAt: today,
    );
    await loanRepo.upsert(loan);
    await loanRepo.recordPayment('loan_1', 250000);
    final loans = await loanRepo.watchAll().first;
    expect(loans.single.paidMinor, 250000);
    expect(loans.single.remainingMinor, 750000);
  });

  test(
    'migrates v2 database to v3 with planned_payments, budgets, and goals',
    () async {
      final raw = sql.sqlite3.openInMemory();
      raw.execute('''
      CREATE TABLE accounts (
        id TEXT NOT NULL PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        currency_code TEXT NOT NULL DEFAULT 'BDT',
        opening_minor INTEGER NOT NULL DEFAULT 0,
        owner_id TEXT NOT NULL DEFAULT 'household',
        exclude_from_totals INTEGER NOT NULL DEFAULT 0,
        archived INTEGER NOT NULL DEFAULT 0,
        color_key TEXT NULL
      );
      CREATE TABLE categories (
        id TEXT NOT NULL PRIMARY KEY,
        name_en TEXT NOT NULL,
        name_bn TEXT NOT NULL,
        kind TEXT NOT NULL,
        icon_key TEXT NOT NULL,
        color_key TEXT NOT NULL,
        parent_id TEXT NULL
      );
      CREATE TABLE transactions (
        id TEXT NOT NULL PRIMARY KEY,
        kind TEXT NOT NULL,
        amount_minor INTEGER NOT NULL,
        currency_code TEXT NOT NULL,
        account_id TEXT NOT NULL REFERENCES accounts (id),
        to_account_id TEXT NULL REFERENCES accounts (id),
        category_id TEXT NULL REFERENCES categories (id),
        title TEXT NOT NULL DEFAULT '',
        note TEXT NOT NULL DEFAULT '',
        occurred_at INTEGER NOT NULL,
        created_at INTEGER NOT NULL,
        source TEXT NOT NULL DEFAULT 'manual',
        import_batch_id TEXT NULL,
        recurring_id TEXT NULL
      );
      CREATE TABLE loans (
        id TEXT NOT NULL PRIMARY KEY,
        person_name TEXT NOT NULL,
        direction TEXT NOT NULL,
        principal_minor INTEGER NOT NULL,
        paid_minor INTEGER NOT NULL DEFAULT 0,
        currency_code TEXT NOT NULL DEFAULT 'BDT',
        due_date INTEGER NULL,
        note TEXT NOT NULL DEFAULT '',
        created_at INTEGER NOT NULL
      );
      INSERT INTO loans (id, person_name, direction, principal_minor, created_at)
        VALUES ('loan_v2', 'Rahim', 'lent', 500000, 1700000000);
      PRAGMA user_version = 2;
    ''');

      final migratedDb = AppDatabase(NativeDatabase.opened(raw));
      addTearDown(migratedDb.close);

      final existingLoans = await DriftLoanRepository(migratedDb)
          .watchAll()
          .first;
      expect(existingLoans.single.personName, 'Rahim');

      final plannedRepo = DriftPlannedPaymentRepository(migratedDb);
      final budgetRepo = DriftBudgetRepository(migratedDb);
      final goalRepo = DriftGoalRepository(migratedDb);

      await plannedRepo.upsert(
        PlannedPayment(
          id: 'pp_1',
          title: 'Internet',
          kind: TransactionKind.expense,
          amountMinor: 100000,
          accountId: 'acc_1',
          dueDate: DateTime(2026, 11, 27, 9),
          repeat: RepeatRule.monthly,
          autoRecord: true,
        ),
      );
      await budgetRepo.upsert(
        const Budget(
          id: 'bud_1',
          categoryId: 'cat_groceries',
          limitMinor: 1500000,
        ),
      );
      await goalRepo.upsert(
        const Goal(
          id: 'goal_1',
          name: 'Emergency fund',
          targetMinor: 5000000,
          savedMinor: 2100000,
          colorKey: 'indigo',
        ),
      );

      final pps = await plannedRepo.watchAll().first;
      expect(pps.single.title, 'Internet');
      expect(pps.single.repeat, RepeatRule.monthly);
      expect(pps.single.autoRecord, isTrue);

      final budgets = await budgetRepo.watchAll().first;
      expect(budgets.single.limitMinor, 1500000);

      final goals = await goalRepo.watchAll().first;
      expect(goals.single.savedMinor, 2100000);
    },
  );

  test('migrates v3 database to v4 with buying_list_items intact', () async {
    final raw = sql.sqlite3.openInMemory();
    raw.execute('''
      CREATE TABLE accounts (
        id TEXT NOT NULL PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        currency_code TEXT NOT NULL DEFAULT 'BDT',
        opening_minor INTEGER NOT NULL DEFAULT 0,
        owner_id TEXT NOT NULL DEFAULT 'household',
        exclude_from_totals INTEGER NOT NULL DEFAULT 0,
        archived INTEGER NOT NULL DEFAULT 0,
        color_key TEXT NULL
      );
      CREATE TABLE categories (
        id TEXT NOT NULL PRIMARY KEY,
        name_en TEXT NOT NULL,
        name_bn TEXT NOT NULL,
        kind TEXT NOT NULL,
        icon_key TEXT NOT NULL,
        color_key TEXT NOT NULL,
        parent_id TEXT NULL
      );
      CREATE TABLE transactions (
        id TEXT NOT NULL PRIMARY KEY,
        kind TEXT NOT NULL,
        amount_minor INTEGER NOT NULL,
        currency_code TEXT NOT NULL,
        account_id TEXT NOT NULL REFERENCES accounts (id),
        to_account_id TEXT NULL REFERENCES accounts (id),
        category_id TEXT NULL REFERENCES categories (id),
        title TEXT NOT NULL DEFAULT '',
        note TEXT NOT NULL DEFAULT '',
        occurred_at INTEGER NOT NULL,
        created_at INTEGER NOT NULL,
        source TEXT NOT NULL DEFAULT 'manual',
        import_batch_id TEXT NULL,
        recurring_id TEXT NULL
      );
      CREATE TABLE loans (
        id TEXT NOT NULL PRIMARY KEY,
        person_name TEXT NOT NULL,
        direction TEXT NOT NULL,
        principal_minor INTEGER NOT NULL,
        paid_minor INTEGER NOT NULL DEFAULT 0,
        currency_code TEXT NOT NULL DEFAULT 'BDT',
        due_date INTEGER NULL,
        note TEXT NOT NULL DEFAULT '',
        created_at INTEGER NOT NULL
      );
      CREATE TABLE planned_payments (
        id TEXT NOT NULL PRIMARY KEY,
        title TEXT NOT NULL,
        kind TEXT NOT NULL,
        amount_minor INTEGER NOT NULL,
        currency_code TEXT NOT NULL DEFAULT 'BDT',
        account_id TEXT NOT NULL,
        category_id TEXT NULL,
        due_date INTEGER NOT NULL,
        repeat TEXT NOT NULL DEFAULT 'once',
        auto_record INTEGER NOT NULL DEFAULT 0,
        status TEXT NOT NULL DEFAULT 'pending',
        paid_at INTEGER NULL
      );
      CREATE TABLE budgets (
        id TEXT NOT NULL PRIMARY KEY,
        category_id TEXT NOT NULL,
        limit_minor INTEGER NOT NULL,
        currency_code TEXT NOT NULL DEFAULT 'BDT'
      );
      CREATE TABLE goals (
        id TEXT NOT NULL PRIMARY KEY,
        name TEXT NOT NULL,
        target_minor INTEGER NOT NULL,
        saved_minor INTEGER NOT NULL DEFAULT 0,
        currency_code TEXT NOT NULL DEFAULT 'BDT',
        account_id TEXT NULL,
        color_key TEXT NOT NULL DEFAULT 'violet',
        deadline INTEGER NULL
      );
      INSERT INTO budgets (id, category_id, limit_minor)
        VALUES ('bud_v3', 'cat_groceries', 1200000);
      PRAGMA user_version = 3;
    ''');

    final migratedDb = AppDatabase(NativeDatabase.opened(raw));
    addTearDown(migratedDb.close);

    final existingBudgets = await DriftBudgetRepository(migratedDb)
        .watchAll()
        .first;
    expect(existingBudgets.single.id, 'bud_v3');

    final buyingRepo = DriftBuyingListRepository(migratedDb);
    await buyingRepo.upsert(
      const BuyingListItem(
        id: 'buy_1',
        name: 'Rice',
        unit: '5 kg bag',
        unitPriceMinor: 42000,
        qty: 1,
        done: true,
      ),
    );
    await buyingRepo.upsert(
      const BuyingListItem(
        id: 'buy_2',
        name: 'Onion',
        unit: 'per kg',
        unitPriceMinor: 9000,
        qty: 2,
        done: false,
      ),
    );

    final items = await buyingRepo.watchAll().first;
    expect(items.length, 2);
    expect(items.firstWhere((i) => i.id == 'buy_2').lineMinor, 18000);

    await buyingRepo.clearDone();
    final remaining = await buyingRepo.watchAll().first;
    expect(remaining.single.id, 'buy_2');

    await buyingRepo.delete('buy_2');
    expect(await buyingRepo.watchAll().first, isEmpty);
  });

  test(
    'migrates v4 database to v5 with jewelry_items and gold_rates',
    () async {
      final raw = sql.sqlite3.openInMemory();
      raw.execute('''
      CREATE TABLE accounts (
        id TEXT NOT NULL PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        currency_code TEXT NOT NULL DEFAULT 'BDT',
        opening_minor INTEGER NOT NULL DEFAULT 0,
        owner_id TEXT NOT NULL DEFAULT 'household',
        exclude_from_totals INTEGER NOT NULL DEFAULT 0,
        archived INTEGER NOT NULL DEFAULT 0,
        color_key TEXT NULL
      );
      CREATE TABLE categories (
        id TEXT NOT NULL PRIMARY KEY,
        name_en TEXT NOT NULL,
        name_bn TEXT NOT NULL,
        kind TEXT NOT NULL,
        icon_key TEXT NOT NULL,
        color_key TEXT NOT NULL,
        parent_id TEXT NULL
      );
      CREATE TABLE transactions (
        id TEXT NOT NULL PRIMARY KEY,
        kind TEXT NOT NULL,
        amount_minor INTEGER NOT NULL,
        currency_code TEXT NOT NULL,
        account_id TEXT NOT NULL REFERENCES accounts (id),
        to_account_id TEXT NULL REFERENCES accounts (id),
        category_id TEXT NULL REFERENCES categories (id),
        title TEXT NOT NULL DEFAULT '',
        note TEXT NOT NULL DEFAULT '',
        occurred_at INTEGER NOT NULL,
        created_at INTEGER NOT NULL,
        source TEXT NOT NULL DEFAULT 'manual',
        import_batch_id TEXT NULL,
        recurring_id TEXT NULL
      );
      CREATE TABLE loans (
        id TEXT NOT NULL PRIMARY KEY,
        person_name TEXT NOT NULL,
        direction TEXT NOT NULL,
        principal_minor INTEGER NOT NULL,
        paid_minor INTEGER NOT NULL DEFAULT 0,
        currency_code TEXT NOT NULL DEFAULT 'BDT',
        due_date INTEGER NULL,
        note TEXT NOT NULL DEFAULT '',
        created_at INTEGER NOT NULL
      );
      CREATE TABLE planned_payments (
        id TEXT NOT NULL PRIMARY KEY,
        title TEXT NOT NULL,
        kind TEXT NOT NULL,
        amount_minor INTEGER NOT NULL,
        currency_code TEXT NOT NULL DEFAULT 'BDT',
        account_id TEXT NOT NULL,
        category_id TEXT NULL,
        due_date INTEGER NOT NULL,
        repeat TEXT NOT NULL DEFAULT 'once',
        auto_record INTEGER NOT NULL DEFAULT 0,
        status TEXT NOT NULL DEFAULT 'pending',
        paid_at INTEGER NULL
      );
      CREATE TABLE budgets (
        id TEXT NOT NULL PRIMARY KEY,
        category_id TEXT NOT NULL,
        limit_minor INTEGER NOT NULL,
        currency_code TEXT NOT NULL DEFAULT 'BDT'
      );
      CREATE TABLE goals (
        id TEXT NOT NULL PRIMARY KEY,
        name TEXT NOT NULL,
        target_minor INTEGER NOT NULL,
        saved_minor INTEGER NOT NULL DEFAULT 0,
        currency_code TEXT NOT NULL DEFAULT 'BDT',
        account_id TEXT NULL,
        color_key TEXT NOT NULL DEFAULT 'violet',
        deadline INTEGER NULL
      );
      CREATE TABLE buying_list_items (
        id TEXT NOT NULL PRIMARY KEY,
        name TEXT NOT NULL,
        unit TEXT NOT NULL DEFAULT '',
        unit_price_minor INTEGER NOT NULL,
        qty INTEGER NOT NULL DEFAULT 1,
        done INTEGER NOT NULL DEFAULT 0,
        currency_code TEXT NOT NULL DEFAULT 'BDT'
      );
      INSERT INTO buying_list_items (id, name, unit_price_minor)
        VALUES ('buy_v4', 'Rice', 42000);
      PRAGMA user_version = 4;
    ''');

      final migratedDb = AppDatabase(NativeDatabase.opened(raw));
      addTearDown(migratedDb.close);

      final existingBuying = await DriftBuyingListRepository(migratedDb)
          .watchAll()
          .first;
      expect(existingBuying.single.name, 'Rice');

      final jewelryRepo = DriftJewelryRepository(migratedDb);
      final rateRepo = DriftGoldRateRepository(migratedDb);

      await rateRepo.upsert(
        GoldRate(
          id: 'rate_gold',
          metal: Metal.gold,
          ratePerGramMinor: 1000000,
          updatedAt: today,
        ),
      );
      await jewelryRepo.upsert(
        const JewelryItem(
          id: 'jwl_1',
          name: 'Wedding necklace',
          metal: Metal.gold,
          purity: '22K',
          weightMg: 11664,
          ownerId: 'wife',
        ),
      );

      final rates = await rateRepo.watchAll().first;
      expect(rates.single.ratePerGramMinor, 1000000);
      final items = await jewelryRepo.watchAll().first;
      expect(items.single.name, 'Wedding necklace');
      expect((await jewelryRepo.byId('jwl_1'))?.weightMg, 11664);

      await jewelryRepo.delete('jwl_1');
      expect(await jewelryRepo.watchAll().first, isEmpty);
    },
  );

  test('migrates v5 database to v6 with import_batches table', () async {
    final raw = sql.sqlite3.openInMemory();
    raw.execute('''
      CREATE TABLE accounts (
        id TEXT NOT NULL PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        currency_code TEXT NOT NULL DEFAULT 'BDT',
        opening_minor INTEGER NOT NULL DEFAULT 0,
        owner_id TEXT NOT NULL DEFAULT 'household',
        exclude_from_totals INTEGER NOT NULL DEFAULT 0,
        archived INTEGER NOT NULL DEFAULT 0,
        color_key TEXT NULL
      );
      CREATE TABLE categories (
        id TEXT NOT NULL PRIMARY KEY,
        name_en TEXT NOT NULL,
        name_bn TEXT NOT NULL,
        kind TEXT NOT NULL,
        icon_key TEXT NOT NULL,
        color_key TEXT NOT NULL,
        parent_id TEXT NULL
      );
      CREATE TABLE transactions (
        id TEXT NOT NULL PRIMARY KEY,
        kind TEXT NOT NULL,
        amount_minor INTEGER NOT NULL,
        currency_code TEXT NOT NULL,
        account_id TEXT NOT NULL REFERENCES accounts (id),
        to_account_id TEXT NULL REFERENCES accounts (id),
        category_id TEXT NULL REFERENCES categories (id),
        title TEXT NOT NULL DEFAULT '',
        note TEXT NOT NULL DEFAULT '',
        occurred_at INTEGER NOT NULL,
        created_at INTEGER NOT NULL,
        source TEXT NOT NULL DEFAULT 'manual',
        import_batch_id TEXT NULL,
        recurring_id TEXT NULL
      );
      CREATE TABLE loans (
        id TEXT NOT NULL PRIMARY KEY,
        person_name TEXT NOT NULL,
        direction TEXT NOT NULL,
        principal_minor INTEGER NOT NULL,
        paid_minor INTEGER NOT NULL DEFAULT 0,
        currency_code TEXT NOT NULL DEFAULT 'BDT',
        due_date INTEGER NULL,
        note TEXT NOT NULL DEFAULT '',
        created_at INTEGER NOT NULL
      );
      CREATE TABLE planned_payments (
        id TEXT NOT NULL PRIMARY KEY,
        title TEXT NOT NULL,
        kind TEXT NOT NULL,
        amount_minor INTEGER NOT NULL,
        currency_code TEXT NOT NULL DEFAULT 'BDT',
        account_id TEXT NOT NULL,
        category_id TEXT NULL,
        due_date INTEGER NOT NULL,
        repeat TEXT NOT NULL DEFAULT 'once',
        auto_record INTEGER NOT NULL DEFAULT 0,
        status TEXT NOT NULL DEFAULT 'pending',
        paid_at INTEGER NULL
      );
      CREATE TABLE budgets (
        id TEXT NOT NULL PRIMARY KEY,
        category_id TEXT NOT NULL,
        limit_minor INTEGER NOT NULL,
        currency_code TEXT NOT NULL DEFAULT 'BDT'
      );
      CREATE TABLE goals (
        id TEXT NOT NULL PRIMARY KEY,
        name TEXT NOT NULL,
        target_minor INTEGER NOT NULL,
        saved_minor INTEGER NOT NULL DEFAULT 0,
        currency_code TEXT NOT NULL DEFAULT 'BDT',
        account_id TEXT NULL,
        color_key TEXT NOT NULL DEFAULT 'violet',
        deadline INTEGER NULL
      );
      CREATE TABLE buying_list_items (
        id TEXT NOT NULL PRIMARY KEY,
        name TEXT NOT NULL,
        unit TEXT NOT NULL DEFAULT '',
        unit_price_minor INTEGER NOT NULL,
        qty INTEGER NOT NULL DEFAULT 1,
        done INTEGER NOT NULL DEFAULT 0,
        currency_code TEXT NOT NULL DEFAULT 'BDT'
      );
      CREATE TABLE jewelry_items (
        id TEXT NOT NULL PRIMARY KEY,
        name TEXT NOT NULL,
        metal TEXT NOT NULL,
        purity TEXT NOT NULL,
        weight_mg INTEGER NOT NULL,
        stone_weight_mg INTEGER NOT NULL DEFAULT 0,
        making_charge_minor INTEGER NULL,
        purchase_price_minor INTEGER NULL,
        purchased_at INTEGER NULL,
        owner_id TEXT NOT NULL DEFAULT 'household',
        location TEXT NULL,
        photos_json TEXT NOT NULL DEFAULT '[]',
        model3d_ref TEXT NULL,
        nfc_tag_id TEXT NULL,
        notes TEXT NOT NULL DEFAULT ''
      );
      CREATE TABLE gold_rates (
        id TEXT NOT NULL PRIMARY KEY,
        metal TEXT NOT NULL,
        rate_per_gram_minor INTEGER NOT NULL,
        currency_code TEXT NOT NULL DEFAULT 'BDT',
        updated_at INTEGER NOT NULL
      );
      PRAGMA user_version = 5;
    ''');

    final migratedDb = AppDatabase(NativeDatabase.opened(raw));
    addTearDown(migratedDb.close);

    final batchRepo = DriftImportBatchRepository(migratedDb);
    await batchRepo.commitBatch(
      batch: ImportBatch(
        id: 'b_v6',
        sourceApp: 'Monefy',
        fileName: 'monefy.csv',
        createdAt: today,
        rowCount: 0,
      ),
      newAccounts: const [],
      transactions: const [],
    );

    final batches = await batchRepo.watchAll().first;
    expect(batches.single.sourceApp, 'Monefy');
  });
}
