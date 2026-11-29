import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/clock.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/accounts/presentation/account_providers.dart';
import 'package:pocket_flow/features/plan/domain/planned_payment.dart';
import 'package:pocket_flow/features/plan/presentation/due_popup.dart';
import 'package:pocket_flow/features/plan/presentation/plan_providers.dart';
import 'package:pocket_flow/features/plan/presentation/schedule_screen.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Planned payments notebook view (`/planned`) matching `Planned.dc.html`.
class PlannedScreen extends ConsumerWidget {
  const PlannedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final fmt = ref.watch(amountFormatProvider);
    final base = ref.watch(baseCurrencyProvider);
    final now = ref.watch(clockProvider).now();
    final locale = Localizations.localeOf(context).toString();
    final bangla = fmt.bangla;

    final paymentsAsync = ref.watch(plannedPaymentsProvider);
    final accounts = {
      for (final a in ref.watch(accountsProvider).value ?? const <Account>[])
        a.id: a,
    };

    final today = now.startOfDay;
    final endOfMonth = DateTime(now.year, now.month + 1, 0);
    final monthShort = DateFormat.MMM(locale).format(now);

    return Scaffold(
      backgroundColor: c.paper,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Semantics(
                    button: true,
                    label: l10n.backAction,
                    excludeSemantics: true,
                    child: Pressable(
                      radius: 12,
                      onTap: () => context.pop(),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: c.card,
                          borderRadius: BorderRadius.circular(12),
                        ),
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
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.plannedPaymentsTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.type.title.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: paymentsAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Text('$e'),
                  data: (payments) {
                    final overdue = payments
                        .where((p) => p.isOverdue(now))
                        .toList();
                    final comingUp = payments
                        .where(
                          (p) =>
                              p.status == PlannedStatus.pending &&
                              !p.isOverdue(now),
                        )
                        .toList();
                    final done = payments
                        .where((p) => p.status == PlannedStatus.paid)
                        .toList();

                    final overdueTotal = Money(
                      overdue
                          .where(
                            (p) =>
                                p.kind == TransactionKind.expense &&
                                p.currency == base,
                          )
                          .fold<int>(0, (s, p) => s + p.amountMinor),
                      base,
                    );
                    final restOfMonthTotal = Money(
                      comingUp
                          .where(
                            (p) =>
                                p.kind == TransactionKind.expense &&
                                p.currency == base &&
                                !p.dueDate.startOfDay.isAfter(endOfMonth),
                          )
                          .fold<int>(0, (s, p) => s + p.amountMinor),
                      base,
                    );
                    final monthlyTotal = Money(
                      payments
                          .where(
                            (p) =>
                                p.status != PlannedStatus.skipped &&
                                p.repeat == RepeatRule.monthly &&
                                p.kind == TransactionKind.expense &&
                                p.currency == base,
                          )
                          .fold<int>(0, (s, p) => s + p.amountMinor),
                      base,
                    );

                    return ListView(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _SummaryTile(
                                title: l10n.plannedOverdue,
                                amount: fmt.format(overdueTotal),
                                bg: c.expense,
                                fg: c.onExpense,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _SummaryTile(
                                title: l10n.plannedRestOfMonth(monthShort),
                                amount: fmt.format(restOfMonthTotal),
                                bg: c.ink,
                                fg: c.onInk,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _SummaryTile(
                                title: l10n.plannedEveryMonth,
                                amount: fmt.format(monthlyTotal),
                                bg: c.card,
                                fg: c.text,
                                titleColor: c.text2,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (payments.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 32),
                            child: Center(
                              child: Text(
                                l10n.plannedNoPayments,
                                style: context.type.meta,
                              ),
                            ),
                          ),
                        if (overdue.isNotEmpty) ...[
                          _RuledSection(
                            title: l10n.plannedOverdue,
                            titleColor: c.expense,
                            payments: overdue,
                            now: now,
                            today: today,
                            locale: locale,
                            bangla: bangla,
                            fmt: fmt,
                            accounts: accounts,
                            isOverdueSection: true,
                            isDoneSection: false,
                            onPay: (p) => showDuePopup(context, p),
                          ),
                          const SizedBox(height: 14),
                        ],
                        if (comingUp.isNotEmpty) ...[
                          _RuledSection(
                            title: l10n.plannedComingUp,
                            titleColor: c.text,
                            payments: comingUp,
                            now: now,
                            today: today,
                            locale: locale,
                            bangla: bangla,
                            fmt: fmt,
                            accounts: accounts,
                            isOverdueSection: false,
                            isDoneSection: false,
                            onPay: (p) => showDuePopup(context, p),
                          ),
                          const SizedBox(height: 14),
                        ],
                        if (done.isNotEmpty)
                          _RuledSection(
                            title: l10n.plannedDoneThisMonth,
                            titleColor: c.text2,
                            payments: done,
                            now: now,
                            today: today,
                            locale: locale,
                            bangla: bangla,
                            fmt: fmt,
                            accounts: accounts,
                            isOverdueSection: false,
                            isDoneSection: true,
                            onPay: (p) => showDuePopup(context, p),
                          ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Semantics(
                button: true,
                label: l10n.plannedPlanAPayment,
                excludeSemantics: true,
                child: Pressable(
                  radius: 14,
                  effectColor: c.onPrimary,
                  onTap: () => showSchedulePaymentSheet(context),
                  child: Container(
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      l10n.plannedPlanAPayment,
                      style: context.type.section.copyWith(
                        fontSize: 15,
                        color: c.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.title,
    required this.amount,
    required this.bg,
    required this.fg,
    this.titleColor,
  });

  final String title;
  final String amount;
  final Color bg;
  final Color fg;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.type.label.copyWith(
              fontWeight: FontWeight.w700,
              color: titleColor ?? fg.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            amount,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.type.section.copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}

class _RuledSection extends StatelessWidget {
  const _RuledSection({
    required this.title,
    required this.titleColor,
    required this.payments,
    required this.now,
    required this.today,
    required this.locale,
    required this.bangla,
    required this.fmt,
    required this.accounts,
    required this.isOverdueSection,
    required this.isDoneSection,
    required this.onPay,
  });

  final String title;
  final Color titleColor;
  final List<PlannedPayment> payments;
  final DateTime now;
  final DateTime today;
  final String locale;
  final bool bangla;
  final AmountFormat fmt;
  final Map<String, Account> accounts;
  final bool isOverdueSection;
  final bool isDoneSection;
  final ValueChanged<PlannedPayment> onPay;

  String _repeatName(AppLocalizations l10n, RepeatRule r) => switch (r) {
    RepeatRule.once => l10n.repeatOnce,
    RepeatRule.daily => l10n.repeatDaily,
    RepeatRule.weekly => l10n.repeatWeekly,
    RepeatRule.monthly => l10n.repeatMonthly,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final marginColor = c.expense.withValues(alpha: 0.45);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
            title,
            style: context.type.section.copyWith(
              fontSize: 14,
              color: titleColor,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: c.line)),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 48,
                top: 0,
                bottom: 0,
                child: Container(width: 1, color: marginColor),
              ),
              Positioned(
                left: 52,
                top: 0,
                bottom: 0,
                child: Container(width: 1, color: marginColor),
              ),
              Column(
                children: [
                  for (final p in payments)
                    _RuledRow(
                      payment: p,
                      now: now,
                      today: today,
                      locale: locale,
                      bangla: bangla,
                      fmt: fmt,
                      accountName: accounts[p.accountId]?.name,
                      repeatLabel: _repeatName(l10n, p.repeat),
                      isOverdue: isOverdueSection,
                      isDone: isDoneSection,
                      onPay: () => onPay(p),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RuledRow extends StatelessWidget {
  const _RuledRow({
    required this.payment,
    required this.now,
    required this.today,
    required this.locale,
    required this.bangla,
    required this.fmt,
    required this.accountName,
    required this.repeatLabel,
    required this.isOverdue,
    required this.isDone,
    required this.onPay,
  });

  final PlannedPayment payment;
  final DateTime now;
  final DateTime today;
  final String locale;
  final bool bangla;
  final AmountFormat fmt;
  final String? accountName;
  final String repeatLabel;
  final bool isOverdue;
  final bool isDone;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final dueDay = payment.dueDate.startOfDay;
    final isToday = dueDay == today;
    final dayText = bangla ? toBanglaDigits('${dueDay.day}') : '${dueDay.day}';
    final subDate = isToday
        ? l10n.plannedTodayShort
        : (dueDay.month == today.month && !isOverdue && !isDone
              ? DateFormat.E(locale).format(dueDay).toUpperCase()
              : DateFormat.MMM(locale).format(dueDay).toUpperCase());

    final dateColor = isOverdue ? c.expense : (isDone ? c.text2 : c.text);

    final String meta;
    if (isDone) {
      meta = accountName != null
          ? l10n.plannedPaidFrom(accountName!)
          : l10n.plannedPaidLabel;
    } else if (isOverdue) {
      final daysLate = today.difference(dueDay).inDays;
      final lateStr = bangla
          ? toBanglaDigits(l10n.plannedDaysLate(daysLate))
          : l10n.plannedDaysLate(daysLate);
      meta = '$repeatLabel, $lateStr';
    } else if (payment.autoRecord) {
      meta = '$repeatLabel, ${l10n.plannedRecordsItself}';
    } else if (isToday) {
      final timeStr = DateFormat('h:mm a', locale).format(payment.dueDate);
      final dispTime = bangla ? toBanglaDigits(timeStr) : timeStr;
      meta = '$repeatLabel, $dispTime, ${l10n.plannedAsksToConfirm}';
    } else if (accountName != null) {
      meta = '$repeatLabel, $accountName';
    } else {
      meta = repeatLabel;
    }

    final amountStr = payment.kind == TransactionKind.income
        ? '+${fmt.format(payment.amount)}'
        : fmt.format(payment.amount);

    final payBg = isOverdue ? c.expense : (isToday ? c.primary : c.card);
    final payFg = isOverdue ? c.onExpense : (isToday ? c.onPrimary : c.text);

    return Container(
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Pressable(
              radius: 10,
              onTap: isDone ? null : onPay,
              child: Row(
                children: [
                  SizedBox(
                    width: 48,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          dayText,
                          style: context.type.section.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: dateColor,
                            height: 1.1,
                          ),
                        ),
                        Text(
                          subDate,
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          style: context.type.label.copyWith(
                            fontWeight: FontWeight.w700,
                            color: dateColor,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Opacity(
                      opacity: isDone ? 0.6 : 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            payment.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.type.section.copyWith(fontSize: 14),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            meta,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.type.label.copyWith(
                              fontWeight: FontWeight.w600,
                              color: c.text2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Opacity(
                    opacity: isDone ? 0.6 : 1,
                    child: Text(
                      amountStr,
                      style: context.type.section.copyWith(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (!isDone && !payment.autoRecord) ...[
            const SizedBox(width: 8),
            Semantics(
              button: true,
              label: '${l10n.payAction} ${payment.title}',
              excludeSemantics: true,
              child: Pressable(
                radius: 10,
                effectColor: payFg,
                onTap: onPay,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: kMinTapTarget),
                  child: Center(
                    child: Container(
                      height: 34,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: payBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        l10n.payAction,
                        style: context.type.label.copyWith(
                          fontWeight: FontWeight.w700,
                          color: payFg,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
          if (isDone) ...[
            const SizedBox(width: 8),
            Transform.rotate(
              angle: -0.14,
              child: Container(
                height: 24,
                padding: const EdgeInsets.symmetric(horizontal: 7),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border.all(color: c.incomeText, width: 2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  l10n.plannedPaidStamp,
                  style: context.type.label.copyWith(
                    fontWeight: FontWeight.w700,
                    color: c.incomeText,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
