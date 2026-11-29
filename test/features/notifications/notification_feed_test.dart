import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/categories/domain/category.dart';
import 'package:pocket_flow/features/notifications/domain/app_notification.dart';
import 'package:pocket_flow/features/plan/domain/budget.dart';
import 'package:pocket_flow/features/plan/domain/planned_payment.dart';
import 'package:pocket_flow/features/settings/domain/app_settings.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

void main() {
  group('buildNotificationsFeed', () {
    final now = DateTime(2026, 11, 25, 19, 30);

    test('includes overdue, due-today, and remindOffset-matched payments', () {
      final overdue = PlannedPayment(
        id: 'p1',
        title: 'Mobile recharge',
        kind: TransactionKind.expense,
        amountMinor: 50000,
        accountId: 'bkash',
        dueDate: DateTime(2026, 11, 20, 9),
      );
      final oneHourReminder = PlannedPayment(
        id: 'p2',
        title: 'DESCO bill',
        kind: TransactionKind.expense,
        amountMinor: 200000,
        accountId: 'bkash',
        dueDate: DateTime(2026, 11, 25, 20, 0),
        remindOffsets: const [2],
      );
      final oneDayReminder = PlannedPayment(
        id: 'p3',
        title: 'Internet',
        kind: TransactionKind.expense,
        amountMinor: 100000,
        accountId: 'bkash',
        dueDate: DateTime(2026, 11, 26, 10, 0),
        remindOffsets: const [1],
      );
      final tooEarly = PlannedPayment(
        id: 'p4',
        title: 'Rent',
        kind: TransactionKind.expense,
        amountMinor: 1500000,
        accountId: 'dbbl',
        dueDate: DateTime(2026, 11, 30, 10, 0),
        remindOffsets: const [1],
      );
      final alreadyPaid = PlannedPayment(
        id: 'p5',
        title: 'Gas',
        kind: TransactionKind.expense,
        amountMinor: 108000,
        accountId: 'bkash',
        dueDate: DateTime(2026, 11, 24, 10),
        status: PlannedStatus.paid,
      );

      final items = buildNotificationsFeed(
        now: now,
        payments: [
          overdue,
          oneHourReminder,
          oneDayReminder,
          tooEarly,
          alreadyPaid,
        ],
        budgetProgress: null,
        categoriesById: const {},
        pendingSmsCount: 0,
        settings: AppSettings(autoBackup: false),
      );

      expect(items.map((e) => e.id), ['bill_p1', 'bill_p2', 'bill_p3']);
      expect(items.first.kind, AppNotificationKind.overdueBill);
    });

    test('includes near-limit and over-budget categories', () {
      const catGroceries = Category(
        id: 'cat_groceries',
        nameEn: 'Groceries',
        nameBn: 'বাজার',
        kind: CategoryKind.expense,
        iconKey: 'cart',
        colorKey: 'mint',
      );
      final summary = BudgetProgressSummary(
        totalLimit: Money(200000, Currency.bdt),
        totalSpent: Money(190000, Currency.bdt),
        onTrackCount: 1,
        overCount: 1,
        items: const [
          BudgetProgressItem(
            budget: Budget(
              id: 'b1',
              categoryId: 'cat_groceries',
              limitMinor: 100000,
            ),
            spentMinor: 85000,
            limitMinor: 100000,
            remainingMinor: 15000,
            ratio: 0.85,
            isOver: false,
          ),
          BudgetProgressItem(
            budget: Budget(
              id: 'b2',
              categoryId: 'cat_bills',
              limitMinor: 100000,
            ),
            spentMinor: 105000,
            limitMinor: 100000,
            remainingMinor: -5000,
            ratio: 1.0,
            isOver: true,
          ),
        ],
      );

      final items = buildNotificationsFeed(
        now: now,
        payments: const [],
        budgetProgress: summary,
        categoriesById: const {'cat_groceries': catGroceries},
        pendingSmsCount: 0,
        settings: const AppSettings(autoBackup: false),
      );

      expect(items.length, 2);
      expect(items[0].kind, AppNotificationKind.budgetWarning);
      expect(items[1].kind, AppNotificationKind.budgetExceeded);
    });

    test('includes pending SMS inbox count and overdue backup reminder', () {
      final items = buildNotificationsFeed(
        now: now,
        payments: const [],
        budgetProgress: null,
        categoriesById: const {},
        pendingSmsCount: 2,
        settings: AppSettings(
          autoBackup: true,
          backupFrequency: BackupFrequency.daily,
          lastBackupAt: now.subtract(const Duration(days: 2)),
        ),
      );

      expect(items.map((e) => e.kind), [
        AppNotificationKind.smsInbox,
        AppNotificationKind.backupReminder,
      ]);
    });

    test('suppresses backup reminder when backed up recently or disabled', () {
      final recent = buildNotificationsFeed(
        now: now,
        payments: const [],
        budgetProgress: null,
        categoriesById: const {},
        pendingSmsCount: 0,
        settings: AppSettings(
          autoBackup: true,
          backupFrequency: BackupFrequency.weekly,
          lastBackupAt: now.subtract(const Duration(days: 3)),
        ),
      );
      expect(recent, isEmpty);
    });
  });
}
