import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/core/clock.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/core/result.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/plan/domain/budget.dart';
import 'package:pocket_flow/features/plan/domain/goal.dart';
import 'package:pocket_flow/features/plan/domain/pay_planned_payment.dart';
import 'package:pocket_flow/features/plan/domain/planned_payment.dart';
import 'package:pocket_flow/features/transactions/domain/add_transaction.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

import '../../support/fakes.dart';

void main() {
  group('nextDueDate', () {
    test('returns same date for once', () {
      final d = DateTime(2026, 11, 25, 20, 30);
      expect(nextDueDate(d, RepeatRule.once), d);
    });

    test('advances daily and weekly preserving time', () {
      final d = DateTime(2026, 11, 25, 20, 30);
      expect(nextDueDate(d, RepeatRule.daily), DateTime(2026, 11, 26, 20, 30));
      expect(nextDueDate(d, RepeatRule.weekly), DateTime(2026, 12, 2, 20, 30));
    });

    test(
      'advances monthly and clamps end-of-month across non-leap and leap Feb',
      () {
        expect(
          nextDueDate(DateTime(2026, 1, 31, 9, 15), RepeatRule.monthly),
          DateTime(2026, 2, 28, 9, 15),
        );
        expect(
          nextDueDate(DateTime(2024, 1, 31, 9, 15), RepeatRule.monthly),
          DateTime(2024, 2, 29, 9, 15),
        );
        expect(
          nextDueDate(DateTime(2026, 12, 15, 8, 0), RepeatRule.monthly),
          DateTime(2027, 1, 15, 8, 0),
        );
      },
    );
  });

  group('computeBudgetProgress', () {
    test('computes per-budget and overall totals, counts, and ratios', () {
      final budgets = [
        const Budget(
          id: 'b1',
          categoryId: 'cat_groceries',
          limitMinor: 1500000,
        ),
        const Budget(
          id: 'b2',
          categoryId: 'cat_eating_out',
          limitMinor: 500000,
        ),
        const Budget(id: 'b3', categoryId: 'cat_transport', limitMinor: 600000),
        // Non-base currency budget is skipped.
        const Budget(
          id: 'b4',
          categoryId: 'cat_other',
          limitMinor: 10000,
          currencyCode: 'USD',
        ),
      ];
      final now = DateTime(2026, 11, 25);
      final txs = [
        Transaction(
          id: 't1',
          kind: TransactionKind.expense,
          amountMinor: 1380000,
          currencyCode: 'BDT',
          accountId: 'bkash',
          categoryId: 'cat_groceries',
          occurredAt: now,
          createdAt: now,
        ),
        Transaction(
          id: 't2',
          kind: TransactionKind.expense,
          amountMinor: 640000,
          currencyCode: 'BDT',
          accountId: 'cash',
          categoryId: 'cat_eating_out',
          occurredAt: now,
          createdAt: now,
        ),
        // Income in same category does not count as expense.
        Transaction(
          id: 't3',
          kind: TransactionKind.income,
          amountMinor: 500000,
          currencyCode: 'BDT',
          accountId: 'bkash',
          categoryId: 'cat_groceries',
          occurredAt: now,
          createdAt: now,
        ),
      ];

      final summary = computeBudgetProgress(budgets, txs, Currency.bdt);
      expect(summary.items.length, 3);
      expect(summary.onTrackCount, 2);
      expect(summary.overCount, 1);
      expect(summary.totalSpent, const Money(2020000, Currency.bdt));
      expect(summary.totalLimit, const Money(2600000, Currency.bdt));

      final groceries = summary.items[0];
      expect(groceries.spentMinor, 1380000);
      expect(groceries.remainingMinor, 120000);
      expect(groceries.isOver, isFalse);
      expect(groceries.ratio, closeTo(0.92, 0.001));

      final eatingOut = summary.items[1];
      expect(eatingOut.spentMinor, 640000);
      expect(eatingOut.remainingMinor, -140000);
      expect(eatingOut.isOver, isTrue);
      expect(eatingOut.ratio, 1.0);
    });
  });

  group('goalProgressRatio', () {
    test('clamps between 0.0 and 1.0 and handles zero target', () {
      expect(
        goalProgressRatio(
          const Goal(id: 'g1', name: 'Zero', targetMinor: 0, savedMinor: 500),
        ),
        0.0,
      );
      expect(
        goalProgressRatio(
          const Goal(
            id: 'g2',
            name: 'Emergency',
            targetMinor: 5000000,
            savedMinor: 2100000,
          ),
        ),
        closeTo(0.42, 0.001),
      );
      expect(
        goalProgressRatio(
          const Goal(
            id: 'g3',
            name: 'Done',
            targetMinor: 1000,
            savedMinor: 1500,
          ),
        ),
        1.0,
      );
      expect(
        goalProgressRatio(
          const Goal(
            id: 'g4',
            name: 'Neg',
            targetMinor: 1000,
            savedMinor: -100,
          ),
        ),
        0.0,
      );
    });
  });

  group('PayPlannedPayment', () {
    late InMemoryPlannedPaymentRepository plannedRepo;
    late InMemoryTransactionRepository txRepo;
    late InMemoryAccountRepository accountRepo;
    late PayPlannedPayment useCase;
    final now = DateTime(2026, 11, 25, 20);

    setUp(() {
      plannedRepo = InMemoryPlannedPaymentRepository();
      txRepo = InMemoryTransactionRepository();
      accountRepo = InMemoryAccountRepository(const [
        Account(id: 'bkash', name: 'bKash', type: AccountType.wallet),
        Account(id: 'cash', name: 'Cash', type: AccountType.cash),
      ]);
      var seq = 0;
      useCase = PayPlannedPayment(
        repository: plannedRepo,
        addTransaction: AddTransaction(
          repository: txRepo,
          accounts: accountRepo,
          clock: FixedClock(now),
          newId: () => 'tx_${++seq}',
        ),
        clock: FixedClock(now),
      );
    });

    test('marks one-off payment paid and records transaction', () async {
      final p = PlannedPayment(
        id: 'p1',
        title: 'Gas bill',
        kind: TransactionKind.expense,
        amountMinor: 108000,
        accountId: 'bkash',
        categoryId: 'cat_bills',
        dueDate: DateTime(2026, 11, 25, 18),
        repeat: RepeatRule.once,
      );
      await plannedRepo.upsert(p);

      final result = await useCase(p, accountId: 'cash', amountMinor: 110000);
      expect(result, isA<Ok<Transaction>>());

      expect(txRepo.items.length, 1);
      expect(txRepo.items.single.accountId, 'cash');
      expect(txRepo.items.single.amountMinor, 110000);
      expect(txRepo.items.single.source, TransactionSource.planned);

      final updated = plannedRepo.items.single;
      expect(updated.status, PlannedStatus.paid);
      expect(updated.paidAt, now);
    });

    test(
      'advances recurring payment dueDate and keeps status pending',
      () async {
        final p = PlannedPayment(
          id: 'p2',
          title: 'DESCO',
          kind: TransactionKind.expense,
          amountMinor: 215000,
          accountId: 'bkash',
          dueDate: DateTime(2026, 11, 25, 20),
          repeat: RepeatRule.monthly,
        );
        await plannedRepo.upsert(p);

        final result = await useCase(p);
        expect(result, isA<Ok<Transaction>>());

        final updated = plannedRepo.items.single;
        expect(updated.status, PlannedStatus.pending);
        expect(updated.dueDate, DateTime(2026, 12, 25, 20));
        expect(updated.paidAt, now);
      },
    );

    test('skip marks once skipped and advances recurring dueDate', () async {
      final once = PlannedPayment(
        id: 'p1',
        title: 'One-time',
        kind: TransactionKind.expense,
        amountMinor: 50000,
        accountId: 'bkash',
        dueDate: DateTime(2026, 11, 25),
        repeat: RepeatRule.once,
      );
      final monthly = PlannedPayment(
        id: 'p2',
        title: 'Monthly',
        kind: TransactionKind.expense,
        amountMinor: 50000,
        accountId: 'bkash',
        dueDate: DateTime(2026, 11, 25),
        repeat: RepeatRule.monthly,
      );
      await plannedRepo.upsert(once);
      await plannedRepo.upsert(monthly);

      await useCase.skip(once);
      await useCase.skip(monthly);

      final all = {for (final i in plannedRepo.items) i.id: i};
      expect(all['p1']!.status, PlannedStatus.skipped);
      expect(all['p2']!.status, PlannedStatus.pending);
      expect(all['p2']!.dueDate, DateTime(2026, 12, 25));
    });
  });
}
