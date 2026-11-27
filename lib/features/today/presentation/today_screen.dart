import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/gradients.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/features/today/presentation/today_cards.dart';
import 'package:pocket_flow/features/today/presentation/today_header.dart';
import 'package:pocket_flow/features/today/presentation/today_ledger.dart';
import 'package:pocket_flow/features/today/presentation/today_providers.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Today (v2): date pill and menu on top, then the hero card, income and
/// expense cards, expandable upcoming/overdue bars, and the ledger grouped by day.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key, this.onOpenQuickAdd});

  final VoidCallback? onOpenQuickAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final summary = ref.watch(todaySummaryProvider);
    final range = ref.watch(selectedRangeProvider);

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 14),
            child: TodayHeader(),
          ),
          // Cards stay fixed (and scroll only if the screen is very short);
          // the upcoming/overdue bars and ledger below them scroll together.
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.5,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: summary.when(
                data: (s) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HeroCard(summary: s),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: FlowCard(
                            id: 'inc',
                            label: l10n.income,
                            money: s.income,
                            gradient: AppGradients.income(),
                            foreground: AppGradients.onIncome,
                            icon: AppIcon.arrowDown,
                            shadow: AppGradients.incomeShadow,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FlowCard(
                            id: 'exp',
                            label: l10n.expenses,
                            money: s.expenses,
                            gradient: AppGradients.expense(
                              context.colors.brightness,
                            ),
                            foreground: AppGradients.onExpense,
                            icon: AppIcon.arrowUp,
                            shadow: AppGradients.expenseShadow,
                          ),
                        ),
                      ],
                    ),
                    if (!s.isToday) ...[
                      const SizedBox(height: 8),
                      CashflowLine(summary: s),
                    ],
                  ],
                ),
                loading: () => const SizedBox(height: 220),
                error: (e, _) => Text('$e'),
              ),
            ),
          ),
          Expanded(
            child: TodayLedger(range: range, onOpenQuickAdd: onOpenQuickAdd),
          ),
        ],
      ),
    );
  }
}
