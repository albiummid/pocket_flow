import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/categories/domain/category.dart';
import 'package:pocket_flow/features/plan/domain/budget.dart';
import 'package:pocket_flow/features/plan/domain/planned_payment.dart';
import 'package:pocket_flow/features/settings/domain/app_settings.dart';

enum AppNotificationKind {
  overdueBill,
  dueBill,
  budgetWarning,
  budgetExceeded,
  smsInbox,
  backupReminder,
}

final class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    this.amount,
    this.dueDate,
    this.payment,
    this.budgetRatio,
    this.smsCount,
  });

  final String id;
  final AppNotificationKind kind;
  final String title;
  final Money? amount;
  final DateTime? dueDate;
  final PlannedPayment? payment;
  final double? budgetRatio;
  final int? smsCount;
}

/// Aggregates actionable in-app notifications from planned payments (honoring
/// persisted [PlannedPayment.remindOffsets]), budget progress, pending SMS
/// inbox items, and backup age.
List<AppNotification> buildNotificationsFeed({
  required DateTime now,
  required List<PlannedPayment> payments,
  required BudgetProgressSummary? budgetProgress,
  required Map<String, Category> categoriesById,
  required int pendingSmsCount,
  required AppSettings settings,
  bool bangla = false,
}) {
  final out = <AppNotification>[];
  final today = DateTime(now.year, now.month, now.day);

  for (final p in payments) {
    if (p.status != PlannedStatus.pending) continue;
    if (p.isOverdue(now)) {
      out.add(
        AppNotification(
          id: 'bill_${p.id}',
          kind: AppNotificationKind.overdueBill,
          title: p.title,
          amount: p.amount,
          dueDate: p.dueDate,
          payment: p,
        ),
      );
      continue;
    }

    final dueDay = DateTime(p.dueDate.year, p.dueDate.month, p.dueDate.day);
    final diff = p.dueDate.difference(now);
    final matchAtDue =
        p.remindOffsets.contains(0) &&
        (dueDay == today || !p.dueDate.isAfter(now));
    final matchOneDay =
        p.remindOffsets.contains(1) &&
        !diff.isNegative &&
        diff <= const Duration(days: 1);
    final matchOneHour =
        p.remindOffsets.contains(2) &&
        !diff.isNegative &&
        diff <= const Duration(hours: 1);

    if (matchAtDue || matchOneDay || matchOneHour) {
      out.add(
        AppNotification(
          id: 'bill_${p.id}',
          kind: AppNotificationKind.dueBill,
          title: p.title,
          amount: p.amount,
          dueDate: p.dueDate,
          payment: p,
        ),
      );
    }
  }

  if (budgetProgress != null) {
    for (final item in budgetProgress.items) {
      if (item.limitMinor <= 0) continue;
      final pct = item.spentMinor / item.limitMinor;
      if (pct < 0.8) continue;
      final cat = categoriesById[item.budget.categoryId];
      final title = cat?.name(bangla: bangla) ?? item.budget.categoryId;
      out.add(
        AppNotification(
          id: 'budget_${item.budget.id}',
          kind: item.isOver
              ? AppNotificationKind.budgetExceeded
              : AppNotificationKind.budgetWarning,
          title: title,
          amount: item.spent,
          budgetRatio: pct,
        ),
      );
    }
  }

  if (pendingSmsCount > 0) {
    out.add(
      AppNotification(
        id: 'sms_inbox',
        kind: AppNotificationKind.smsInbox,
        title: 'SMS',
        smsCount: pendingSmsCount,
      ),
    );
  }

  if (settings.autoBackup) {
    final maxAge = settings.backupFrequency == BackupFrequency.daily
        ? const Duration(days: 1)
        : const Duration(days: 7);
    final last = settings.lastBackupAt;
    if (last == null || now.difference(last) >= maxAge) {
      out.add(
        const AppNotification(
          id: 'backup_reminder',
          kind: AppNotificationKind.backupReminder,
          title: 'Backup',
        ),
      );
    }
  }

  return out;
}
