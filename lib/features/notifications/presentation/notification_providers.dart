import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/features/categories/domain/category.dart';
import 'package:pocket_flow/features/categories/presentation/category_providers.dart';
import 'package:pocket_flow/features/notifications/domain/app_notification.dart';
import 'package:pocket_flow/features/plan/domain/planned_payment.dart';
import 'package:pocket_flow/features/plan/presentation/plan_providers.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/sms_inbox/presentation/sms_providers.dart';

final notificationsFeedProvider = Provider.autoDispose<List<AppNotification>>((
  ref,
) {
  final now = ref.watch(clockProvider).now();
  final settings = ref.watch(currentSettingsProvider);
  final payments =
      ref.watch(plannedPaymentsProvider).value ?? const <PlannedPayment>[];
  final budgetProgress = ref.watch(budgetProgressProvider).value;
  final categories = {
    for (final c in ref.watch(categoriesProvider).value ?? const <Category>[])
      c.id: c,
  };
  final smsItems = ref.watch(smsInboxProvider);

  return buildNotificationsFeed(
    now: now,
    payments: payments,
    budgetProgress: budgetProgress,
    categoriesById: categories,
    pendingSmsCount: smsItems.length,
    settings: settings,
    bangla: settings.languageCode == 'bn',
  );
});
