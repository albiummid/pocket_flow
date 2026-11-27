import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/gradients.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/app_sheet.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/accounts/domain/account_balances.dart';
import 'package:pocket_flow/features/accounts/presentation/account_providers.dart';
import 'package:pocket_flow/features/plan/domain/plan_item.dart';
import 'package:pocket_flow/features/plan/presentation/plan_providers.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/today/domain/today_summary.dart';
import 'package:pocket_flow/features/today/presentation/hideable_amount.dart';
import 'package:pocket_flow/features/today/presentation/today_providers.dart';
import 'package:pocket_flow/features/transactions/domain/add_transaction.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Wraps a card so that, while amounts are hidden, tapping it reveals (or
/// hides again) just that card. With amounts shown the tap does nothing yet;
/// it will open Insights.
class RevealTap extends ConsumerWidget {
  const RevealTap({
    super.key,
    required this.id,
    required this.radius,
    required this.child,
  });

  final String id;
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hide = ref.watch(settingsProvider.select((s) => s.hideAmounts));
    final l10n = AppLocalizations.of(context);
    final visible = ref.watch(amountVisibleProvider(id));
    return Semantics(
      button: hide,
      container: true,
      hint: hide
          ? (visible ? l10n.amountsShownHint : l10n.amountsHiddenHint)
          : null,
      child: Pressable(
        radius: radius,
        effectColor: AppGradients.onHero,
        onTap: hide
            ? () => ref.read(revealedCardsProvider.notifier).toggle(id)
            : null,
        haptic: hide,
        child: child,
      ),
    );
  }
}

/// The eye shown on a card while amounts are hidden.
class CardEye extends ConsumerWidget {
  const CardEye({super.key, required this.id, required this.color, this.size});

  final String id;
  final Color color;
  final double? size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hide = ref.watch(settingsProvider.select((s) => s.hideAmounts));
    if (!hide) return const SizedBox.shrink();
    final visible = ref.watch(amountVisibleProvider(id));
    return AppIconView(
      visible ? AppIcon.eye : AppIcon.eyeOff,
      size: size ?? 22,
      color: color,
    );
  }
}

/// Safe to spend (today) or total balance (any other range), with the
/// progress bar and Balance / Reserved / Free.
class HeroCard extends ConsumerWidget {
  const HeroCard({super.key, required this.summary});

  final TodaySummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final t = context.type;
    final label = t.label.copyWith(
      color: AppGradients.onHero,
      fontWeight: FontWeight.w700,
      fontSize: 13,
    );
    final stat = t.meta.copyWith(
      color: AppGradients.onHero,
      fontSize: 12,
      fontWeight: FontWeight.w600,
    );
    final stats = <(String, Money)>[
      if (summary.isToday) (l10n.balance, summary.balance),
      (l10n.reserved, summary.reserved),
      (l10n.free, summary.free),
    ];
    final title = summary.isToday ? l10n.safeToSpendToday : l10n.totalBalance;
    final main = summary.isToday ? summary.safe.remaining : summary.balance;
    return RevealTap(
      id: 'bal',
      radius: 22,
      child: Container(
        padding: const EdgeInsets.all(AppSpace.s16),
        decoration: BoxDecoration(
          gradient: AppGradients.hero(context.colors.brightness),
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              color: AppGradients.heroShadow,
              blurRadius: 24,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (summary.isToday) ...[
                  const SizedBox(width: 8),
                  _BudgetOf(
                    summary: summary,
                    style: label.copyWith(fontSize: 12),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: HideableAmount(
                    id: 'bal',
                    money: main,
                    style: t.amountL.copyWith(
                      fontSize: 40,
                      letterSpacing: -1,
                      height: 1.0,
                    ),
                    color: AppGradients.onHero,
                  ),
                ),
                const CardEye(id: 'bal', color: AppGradients.onHero),
              ],
            ),
            if (summary.isToday) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: Stack(
                  children: [
                    Container(height: 6, color: AppGradients.heroTrack),
                    FractionallySizedBox(
                      widthFactor: summary.safe.progress,
                      child: Container(height: 6, color: AppGradients.heroFill),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                for (final (name, money) in stats)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: stat),
                        HideableAmount(
                          id: 'bal',
                          money: money,
                          style: t.section.copyWith(fontSize: 14),
                          color: AppGradients.onHero,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BudgetOf extends ConsumerWidget {
  const _BudgetOf({required this.summary, required this.style});

  final TodaySummary summary;
  final TextStyle style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final fmt = ref.watch(amountFormatProvider);
    final visible = ref.watch(amountVisibleProvider('bal'));
    return Text(
      l10n.ofBudget(
        visible
            ? fmt.format(summary.safe.dailyBudget)
            : maskedAmount(summary.safe.dailyBudget.currency),
      ),
      style: style,
      maxLines: 1,
    );
  }
}

/// Income or expenses for the range, as a tappable gradient card.
class FlowCard extends StatelessWidget {
  const FlowCard({
    super.key,
    required this.id,
    required this.label,
    required this.money,
    required this.gradient,
    required this.foreground,
    required this.icon,
    required this.shadow,
  });

  final String id;
  final String label;
  final Money money;
  final Gradient gradient;
  final Color foreground;
  final AppIcon icon;
  final Color shadow;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    return RevealTap(
      id: id,
      radius: 22,
      child: Container(
        height: 96,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: shadow,
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                AppIconView(icon, size: AppIconSize.tile, color: foreground),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.section.copyWith(fontSize: 14, color: foreground),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: HideableAmount(
                    id: id,
                    money: money,
                    style: t.amountM,
                    color: foreground,
                  ),
                ),
                CardEye(id: id, color: foreground, size: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// `Cashflow +৳ 12,000` under the two cards when a range is selected. Shown
/// only when both income and expenses are visible, since it gives both away.
class CashflowLine extends ConsumerWidget {
  const CashflowLine({super.key, required this.summary});

  final TodaySummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final fmt = ref.watch(amountFormatProvider);
    final visible =
        ref.watch(amountVisibleProvider('inc')) &&
        ref.watch(amountVisibleProvider('exp'));
    final flow = summary.cashflow;
    final text = visible
        ? '${flow.isNegative ? '−' : '+'}${fmt.format(flow.abs())}'
        : maskedAmount(flow.currency);
    return Text(
      l10n.cashflow(text),
      style: context.type.section.copyWith(
        fontSize: 15,
        color: flow.isNegative ? c.expense : c.incomeText,
      ),
    );
  }
}

/// Amber "Upcoming" and red "Overdue" expandable bars from Today.dc.html.
class UpcomingOverdueBars extends ConsumerStatefulWidget {
  const UpcomingOverdueBars({super.key});

  @override
  ConsumerState<UpcomingOverdueBars> createState() =>
      _UpcomingOverdueBarsState();
}

class _UpcomingOverdueBarsState extends ConsumerState<UpcomingOverdueBars> {
  bool _upcomingOpen = false;
  bool _overdueOpen = false;

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(planItemsProvider);
    final upcoming = items
        .where((i) => !i.done && !i.overdue && i.tagKind == PlanTagKind.bill)
        .toList();
    final overdue = items.where((i) => !i.done && i.overdue).toList();
    if (upcoming.isEmpty && overdue.isEmpty) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final base = ref.watch(baseCurrencyProvider);
    final fmt = ref.watch(amountFormatProvider);

    String fmtAmt(String id, int minor) {
      final visible = ref.watch(amountVisibleProvider(id));
      final money = Money(minor, base);
      return visible ? fmt.format(money) : maskedAmount(base);
    }

    final upTotal = upcoming.fold<int>(0, (s, i) => s + i.amountMinor);
    final odTotal = overdue.fold<int>(0, (s, i) => s + i.amountMinor);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: [
          if (upcoming.isNotEmpty)
            _DueBar(
              id: 'up',
              title: l10n.upcomingCount(upcoming.length),
              subtitle: l10n.inExpenses(fmtAmt('up', upTotal)),
              gradient: AppGradients.upcomingBar,
              foreground: AppGradients.onUpcomingBar,
              icon: AppIcon.clock,
              expanded: _upcomingOpen,
              rows: upcoming,
              onToggleExpand: () =>
                  setState(() => _upcomingOpen = !_upcomingOpen),
              onPay: (item) => _openPayPopup(context, item),
            ),
          if (upcoming.isNotEmpty && overdue.isNotEmpty)
            const SizedBox(height: AppSpace.s8),
          if (overdue.isNotEmpty)
            _DueBar(
              id: 'od',
              title: l10n.overdueCount(overdue.length),
              subtitle: '${overdue.first.title}, ${fmtAmt('od', odTotal)}',
              gradient: AppGradients.overdueBar,
              foreground: AppGradients.onOverdueBar,
              icon: AppIcon.alertCircle,
              expanded: _overdueOpen,
              rows: overdue,
              onToggleExpand: () =>
                  setState(() => _overdueOpen = !_overdueOpen),
              onPay: (item) => _openPayPopup(context, item),
            ),
        ],
      ),
    );
  }

  Future<void> _openPayPopup(BuildContext context, PlanItem item) async {
    await showAppDialog<void>(
      context: context,
      builder: (_) => _DueDialog(item: item),
    );
  }
}

class _DueBar extends ConsumerWidget {
  const _DueBar({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.foreground,
    required this.icon,
    required this.expanded,
    required this.rows,
    required this.onToggleExpand,
    required this.onPay,
  });

  final String id;
  final String title;
  final String subtitle;
  final Gradient gradient;
  final Color foreground;
  final AppIcon icon;
  final bool expanded;
  final List<PlanItem> rows;
  final VoidCallback onToggleExpand;
  final ValueChanged<PlanItem> onPay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final hide = ref.watch(settingsProvider.select((s) => s.hideAmounts));
    final visible = ref.watch(amountVisibleProvider(id));
    final base = ref.watch(baseCurrencyProvider);
    final fmt = ref.watch(amountFormatProvider);

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          children: [
            SizedBox(
              height: 60,
              child: Row(
                children: [
                  Expanded(
                    child: Pressable(
                      radius: 22,
                      effectColor: foreground,
                      onTap: hide
                          ? () => ref
                                .read(revealedCardsProvider.notifier)
                                .toggle(id)
                          : onToggleExpand,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: 16,
                          end: 6,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: const BoxDecoration(
                                color: AppGradients.barIconTrack,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: AppIconView(
                                  icon,
                                  size: AppIconSize.tile,
                                  color: foreground,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpace.s12),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.type.section.copyWith(
                                      fontSize: 15,
                                      color: foreground,
                                    ),
                                  ),
                                  Text(
                                    subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.type.label.copyWith(
                                      fontSize: 12,
                                      color: foreground,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (hide)
                              CardEye(id: id, color: foreground, size: 18),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    expanded: expanded,
                    label: '${expanded ? 'Hide' : 'Show'} $title',
                    excludeSemantics: true,
                    child: Pressable(
                      circle: true,
                      effectColor: foreground,
                      onTap: onToggleExpand,
                      child: SizedBox(
                        width: 44,
                        height: 44,
                        child: Center(
                          child: AppIconView(
                            expanded
                                ? AppIcon.chevronUp
                                : AppIcon.chevronDown,
                            size: AppIconSize.control,
                            color: foreground,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
              ),
            ),
            if (expanded)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Column(
                  children: [
                    for (final row in rows)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: const BoxDecoration(
                          border: Border(
                            top: BorderSide(color: AppGradients.barDivider),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    row.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.type.section.copyWith(
                                      fontSize: 14,
                                      color: foreground,
                                    ),
                                  ),
                                  Text(
                                    row.upcomingWhen ?? row.metaText,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.type.label.copyWith(
                                      fontSize: 12,
                                      color: foreground,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              visible
                                  ? fmt.format(Money(row.amountMinor, base))
                                  : maskedAmount(base),
                              style: context.type.section.copyWith(
                                fontSize: 14,
                                color: foreground,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Pressable(
                              radius: 18,
                              effectColor: AppGradients.barPayFg,
                              onTap: () => onPay(row),
                              child: Container(
                                height: 36,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: AppGradients.barPayBg,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Text(
                                  l10n.payAction,
                                  style: context.type.label.copyWith(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppGradients.barPayFg,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DueDialog extends ConsumerWidget {
  const _DueDialog({required this.item});

  final PlanItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final base = ref.watch(baseCurrencyProvider);
    final fmt = ref.watch(amountFormatProvider);
    final accounts = (ref.watch(balancesProvider).value ?? const <AccountWithBalance>[])
        .where((b) => b.account.type.isSpendable && !b.account.archived)
        .toList();
    final payWith = accounts.isNotEmpty ? accounts.first : null;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: c.expense,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: AppIconView(
                    AppIcon.bell,
                    size: 22,
                    color: c.onExpense,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.upcomingWhen ?? l10n.dueNowLabel,
                      style: context.type.label.copyWith(
                        color: c.expense,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      item.title,
                      style: context.type.section.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              border: Border.symmetric(
                horizontal: BorderSide(color: c.line),
              ),
            ),
            child: Center(
              child: Text(
                fmt.format(Money(item.amountMinor, base)),
                style: context.type.amountL.copyWith(fontSize: 32),
              ),
            ),
          ),
          if (payWith != null) ...[
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.payFrom,
                  style: context.type.label.copyWith(fontWeight: FontWeight.w700),
                ),
                Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c.paper,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${payWith.account.name}, ${fmt.format(payWith.balance)}',
                    style: context.type.label.copyWith(
                      color: c.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Pressable(
            radius: 14,
            onTap: () async {
              ref.read(planItemsProvider.notifier).markPaid(item.id);
              if (payWith != null) {
                await ref.read(addTransactionProvider)(
                  AddTransactionInput(
                    kind: TransactionKind.expense,
                    amount: Money(item.amountMinor, base),
                    accountId: payWith.account.id,
                    title: item.title,
                  ),
                );
              }
              if (context.mounted) Navigator.of(context).pop();
            },
            child: Container(
              height: 54,
              decoration: BoxDecoration(
                color: c.primary,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppIconView(
                    AppIcon.check,
                    size: AppIconSize.control,
                    color: c.onPrimary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.paidRecordIt,
                    style: context.type.section.copyWith(color: c.onPrimary),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              l10n.skipThisMonth,
              style: context.type.label.copyWith(color: c.text2),
            ),
          ),
        ],
      ),
    );
  }
}
