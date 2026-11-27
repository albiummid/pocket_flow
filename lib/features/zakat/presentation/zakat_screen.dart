import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/gradients.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/accounts/domain/account_balances.dart';
import 'package:pocket_flow/features/accounts/presentation/account_providers.dart';
import 'package:pocket_flow/features/jewelry/domain/gold_rate.dart';
import 'package:pocket_flow/features/jewelry/domain/jewelry_item.dart';
import 'package:pocket_flow/features/jewelry/presentation/jewelry_providers.dart';
import 'package:pocket_flow/features/loans/presentation/loan_providers.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/zakat/domain/zakat_calculator.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Zakat estimator screen (`/zakat`), using §6 nisab and 2.5% rules.
class ZakatScreen extends ConsumerStatefulWidget {
  const ZakatScreen({super.key});

  @override
  ConsumerState<ZakatScreen> createState() => _ZakatScreenState();
}

class _ZakatScreenState extends ConsumerState<ZakatScreen> {
  ZakatNisabStandard _standard = ZakatNisabStandard.silver;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final fmt = ref.watch(amountFormatProvider);
    final base = ref.watch(baseCurrencyProvider);

    final balances =
        ref.watch(balancesProvider).value ?? const <AccountWithBalance>[];
    final loans = ref.watch(loansSummaryProvider);
    final jewelry = ref.watch(jewelrySummaryProvider);
    final rates = ref.watch(goldRatesProvider).value ?? const <GoldRate>[];

    var goldRateMinor = 1200000;
    var silverRateMinor = 20000;
    for (final r in rates) {
      if (r.currencyCode != base.code) continue;
      if (r.metal == Metal.gold && r.ratePerGramMinor > 0) {
        goldRateMinor = r.ratePerGramMinor;
      } else if (r.metal == Metal.silver && r.ratePerGramMinor > 0) {
        silverRateMinor = r.ratePerGramMinor;
      }
    }

    final cashAndBank =
        spendableTotal(balances, base) + savingsTotal(balances, base);
    final debtsOwed = creditCardDues(balances, base) + loans.borrowedRemaining;

    final summary = computeZakat(
      cashAndBank: cashAndBank,
      goldAndSilver: jewelry.marketValue,
      loansReceivable: loans.lentRemaining,
      debtsOwed: debtsOwed,
      goldRatePerGramMinor: goldRateMinor,
      silverRatePerGramMinor: silverRateMinor,
      standard: _standard,
    );

    final heroStyle = AppGradients.menuTile(MenuTile.zakat);

    return Scaffold(
      backgroundColor: c.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                children: [
                  Semantics(
                    button: true,
                    label: l10n.backAction,
                    excludeSemantics: true,
                    child: Pressable(
                      radius: 12,
                      onTap: () => context.pop(),
                      child: Container(
                        width: kMinTapTarget,
                        height: kMinTapTarget,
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
                      l10n.zakatTitle,
                      style: context.type.title.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: heroStyle.gradient,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                l10n.zakatEstimatedDue,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.type.meta.copyWith(
                                  color: heroStyle.on,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: heroStyle.on.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                summary.isAboveNisab
                                    ? l10n.zakatAboveNisab
                                    : l10n.zakatBelowNisab,
                                style: context.type.tag.copyWith(
                                  color: heroStyle.on,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          fmt.format(summary.zakatDue),
                          style: context.type.amountL.copyWith(
                            color: heroStyle.on,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${l10n.zakatNisabThreshold}: ${fmt.format(summary.nisabThreshold)}',
                          style: context.type.meta.copyWith(
                            color: heroStyle.on,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _NisabTab(
                            label: l10n.zakatSilverNisab,
                            selected: _standard == ZakatNisabStandard.silver,
                            onTap: () => setState(
                              () => _standard = ZakatNisabStandard.silver,
                            ),
                          ),
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: _NisabTab(
                            label: l10n.zakatGoldNisab,
                            selected: _standard == ZakatNisabStandard.gold,
                            onTap: () => setState(
                              () => _standard = ZakatNisabStandard.gold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        _ZakatRow(
                          label: l10n.zakatCashAndBank,
                          value: fmt.format(summary.cashAndBank),
                        ),
                        _ZakatRow(
                          label: l10n.zakatGoldAndSilver,
                          value: fmt.format(summary.goldAndSilver),
                        ),
                        _ZakatRow(
                          label: l10n.zakatLoansReceivable,
                          value: fmt.format(summary.loansReceivable),
                        ),
                        _ZakatRow(
                          label: l10n.zakatLessDebts,
                          value: '-${fmt.format(summary.debtsOwed)}',
                          color: c.expense,
                        ),
                        _ZakatRow(
                          label: l10n.zakatNetWealth,
                          value: fmt.format(summary.netZakatable),
                          bold: true,
                          last: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Semantics(
                    button: true,
                    label: l10n.zakatPayAction,
                    excludeSemantics: true,
                    child: Pressable(
                      radius: 14,
                      effectColor: c.onPrimary,
                      onTap: () => context.push('/add?kind=expense'),
                      child: Container(
                        height: 52,
                        decoration: BoxDecoration(
                          color: c.primary,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          l10n.zakatPayAction,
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
          ],
        ),
      ),
    );
  }
}

class _NisabTab extends StatelessWidget {
  const _NisabTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      radius: 9,
      onTap: onTap,
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? c.paper : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.type.label.copyWith(
            color: selected ? c.text : c.text2,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _ZakatRow extends StatelessWidget {
  const _ZakatRow({
    required this.label,
    required this.value,
    this.color,
    this.bold = false,
    this.last = false,
  });

  final String label;
  final String value;
  final Color? color;
  final bool bold;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: c.line)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: context.type.meta.copyWith(
                color: bold ? c.text : c.text2,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: context.type.section.copyWith(
              fontSize: 14,
              color: color ?? c.text,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
