import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/notifications/domain/app_notification.dart';
import 'package:pocket_flow/features/notifications/presentation/notification_providers.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final items = ref.watch(notificationsFeedProvider);
    final fmt = ref.watch(amountFormatProvider);
    final locale = Localizations.localeOf(context).toString();

    return Scaffold(
      backgroundColor: c.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 14, 20, 10),
              child: Row(
                children: [
                  Semantics(
                    button: true,
                    label: l10n.backAction,
                    excludeSemantics: true,
                    child: Pressable(
                      circle: true,
                      onTap: () => context.pop(),
                      child: SizedBox(
                        width: kMinTapTarget,
                        height: kMinTapTarget,
                        child: Center(
                          child: AppIconView(
                            AppIcon.back,
                            size: AppIconSize.control,
                            color: c.text,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.s8),
                  Expanded(
                    child: Text(
                      l10n.notificationsLabel,
                      style: context.type.title.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpace.s20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: c.card,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: AppIconView(
                                  AppIcon.bell,
                                  size: AppIconSize.nav,
                                  color: c.text2,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpace.s12),
                            Text(
                              l10n.notificationsEmptyTitle,
                              style: context.type.section,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpace.s4),
                            Text(
                              l10n.notificationsEmptySub,
                              style: context.type.meta,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                      itemCount: items.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpace.s8),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return _NotificationTile(
                          item: item,
                          fmt: fmt,
                          locale: locale,
                          onTap: () {
                            switch (item.kind) {
                              case AppNotificationKind.overdueBill:
                              case AppNotificationKind.dueBill:
                                if (item.payment != null) {
                                  context.push('/due', extra: item.payment);
                                } else {
                                  context.push('/planned');
                                }
                              case AppNotificationKind.budgetWarning:
                              case AppNotificationKind.budgetExceeded:
                                context.push('/budgets');
                              case AppNotificationKind.smsInbox:
                                context.push('/sms-inbox');
                              case AppNotificationKind.backupReminder:
                                context.push('/backup');
                            }
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.item,
    required this.fmt,
    required this.locale,
    required this.onTap,
  });

  final AppNotification item;
  final AmountFormat fmt;
  final String locale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;

    final (icon, accent, title, subtitle) = switch (item.kind) {
      AppNotificationKind.overdueBill => (
        AppIcon.clockHand,
        c.expense,
        item.title,
        '${l10n.notificationsOverdueBill} · ${fmt.format(item.amount!)}',
      ),
      AppNotificationKind.dueBill => (
        AppIcon.plannedCal,
        c.upcoming,
        item.title,
        '${l10n.notificationsDueBill} · ${DateFormat('d MMM', locale).format(item.dueDate!)} · ${fmt.format(item.amount!)}',
      ),
      AppNotificationKind.budgetWarning => (
        AppIcon.budgets,
        c.upcoming,
        item.title,
        '${l10n.notificationsBudgetNear} (${((item.budgetRatio ?? 0) * 100).round()}%)',
      ),
      AppNotificationKind.budgetExceeded => (
        AppIcon.budgets,
        c.expense,
        item.title,
        '${l10n.notificationsBudgetOver} (${((item.budgetRatio ?? 0) * 100).round()}%)',
      ),
      AppNotificationKind.smsInbox => (
        AppIcon.phone,
        c.primaryText,
        l10n.settingsSmsInbox,
        l10n.notificationsPendingSms(item.smsCount ?? 0),
      ),
      AppNotificationKind.backupReminder => (
        AppIcon.backup,
        c.primaryText,
        l10n.notificationsBackupDue,
        l10n.notificationsBackupDueSub,
      ),
    };

    return Pressable(
      radius: AppRadius.card,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: c.line),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: AppIconView(
                  icon,
                  size: AppIconSize.control,
                  color: accent,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.type.section.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.type.meta,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpace.s8),
            AppIconView(AppIcon.chevronRight, size: 16, color: c.text2),
          ],
        ),
      ),
    );
  }
}
