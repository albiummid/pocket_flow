import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/clock.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/gradients.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/plan/domain/planned_payment.dart';
import 'package:pocket_flow/features/plan/presentation/plan_providers.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/today/domain/today_summary.dart';
import 'package:pocket_flow/features/today/presentation/hideable_amount.dart';
import 'package:pocket_flow/features/today/presentation/today_providers.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Wraps a card so that, while amounts are hidden, tapping it reveals (or
/// hides again) just that card. With amounts shown, an optional [onOpen]
/// callback runs (e.g. opening Insights from the hero card).
class RevealTap extends ConsumerWidget {
  const RevealTap({
    super.key,
    required this.id,
    required this.radius,
    required this.child,
    this.onOpen,
  });

  final String id;
  final double radius;
  final Widget child;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hide = ref.watch(
      currentSettingsProvider.select((s) => s.hideAmounts),
    );
    final l10n = AppLocalizations.of(context);
    final visible = ref.watch(amountVisibleProvider(id));
    return Semantics(
      button: hide || onOpen != null,
      container: true,
      hint: hide
          ? (visible ? l10n.amountsShownHint : l10n.amountsHiddenHint)
          : null,
      child: Pressable(
        radius: radius,
        effectColor: AppGradients.onHero,
        onTap: hide
            ? () => ref.read(revealedCardsProvider.notifier).toggle(id)
            : onOpen,
        haptic: hide || onOpen != null,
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
    final hide = ref.watch(
      currentSettingsProvider.select((s) => s.hideAmounts),
    );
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
      onOpen: () => context.push('/insights'),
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

/// `Cashflow +à§³ 12,000` under the two cards when a range is selected. Shown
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
        ? '${flow.isNegative ? 'âˆ’' : '+'}${fmt.format(flow.abs())}'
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
    final payments =
        ref.watch(plannedPaymentsProvider).value ?? const <PlannedPayment>[];
    final now = ref.watch(clockProvider).now();
    final today = now.startOfDay;
    final overdue = payments
        .where((p) => p.kind == TransactionKind.expense && p.isOverdue(now))
        .toList();
    final upcoming = payments.where((p) {
      if (p.kind != TransactionKind.expense ||
          p.status != PlannedStatus.pending ||
          p.isOverdue(now)) {
        return false;
      }
      final daysAhead = DateTime.utc(
        p.dueDate.year,
        p.dueDate.month,
        p.dueDate.day,
      ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
      return daysAhead >= 0 && daysAhead <= 5;
    }).toList();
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
              now: now,
              onToggleExpand: () =>
                  setState(() => _upcomingOpen = !_upcomingOpen),
              onPay: (item) => context.push('/due', extra: item),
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
              now: now,
              onToggleExpand: () =>
                  setState(() => _overdueOpen = !_overdueOpen),
              onPay: (item) => context.push('/due', extra: item),
            ),
        ],
      ),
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
    required this.now,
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
  final List<PlannedPayment> rows;
  final DateTime now;
  final VoidCallback onToggleExpand;
  final ValueChanged<PlannedPayment> onPay;

  String _whenLabel(
    BuildContext context,
    AppLocalizations l10n,
    PlannedPayment row,
    AmountFormat fmt,
  ) {
    final locale = Localizations.localeOf(context).toString();
    final today = now.startOfDay;
    final dueDay = row.dueDate.startOfDay;
    final String raw;
    if (row.isOverdue(now)) {
      final days = today.difference(dueDay).inDays;
      raw =
          '${DateFormat('d MMM', locale).format(dueDay)}, ${l10n.plannedDaysLate(days)}';
    } else if (dueDay == today) {
      raw = l10n.todayAt(DateFormat('h:mm a', locale).format(row.dueDate));
    } else if (row.autoRecord) {
      raw =
          '${DateFormat('E d MMM', locale).format(dueDay)}, ${l10n.plannedRecordsItself}';
    } else {
      raw = DateFormat('E d MMM', locale).format(dueDay);
    }
    return fmt.bangla ? toBanglaDigits(raw) : raw;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final hide = ref.watch(
      currentSettingsProvider.select((s) => s.hideAmounts),
    );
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
                            expanded ? AppIcon.chevronUp : AppIcon.chevronDown,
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
                                    _whenLabel(context, l10n, row, fmt),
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
                                  ? fmt.format(row.amount)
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
