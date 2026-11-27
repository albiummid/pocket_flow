import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/gradients.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/today/domain/today_summary.dart';
import 'package:pocket_flow/features/today/presentation/hideable_amount.dart';
import 'package:pocket_flow/features/today/presentation/today_providers.dart';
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
      strokeWidth: 1.9,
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
    final stat = t.meta.copyWith(color: AppGradients.onHero);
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
                  _BudgetOf(summary: summary, style: label),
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
                    style: t.amountL.copyWith(fontSize: 40),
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
            const SizedBox(height: 12),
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
                AppIconView(
                  icon,
                  size: AppIconSize.tile,
                  color: foreground,
                  strokeWidth: 2.2,
                ),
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
