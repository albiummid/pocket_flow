import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/gradients.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/amount_text.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/accounts/domain/account_balances.dart';
import 'package:pocket_flow/features/accounts/presentation/account_providers.dart';
import 'package:pocket_flow/features/assets/domain/net_worth.dart';
import 'package:pocket_flow/features/jewelry/presentation/jewelry_providers.dart';
import 'package:pocket_flow/features/loans/presentation/loan_providers.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Assets tab (v2): net worth hero, Money shortcut card, Wealth horizontal
/// carousel, and Savings & loans list.
class AssetsScreen extends ConsumerWidget {
  const AssetsScreen({super.key, this.onOpenMoney});

  final VoidCallback? onOpenMoney;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final fmt = ref.watch(amountFormatProvider);
    final base = ref.watch(baseCurrencyProvider);
    final balances = ref.watch(balancesProvider);
    final loans = ref.watch(loansSummaryProvider);
    final jewelry = ref.watch(jewelrySummaryProvider);

    return balances.when(
      loading: () => const SizedBox.shrink(),
      error: (e, _) => Text('$e'),
      data: (items) {
        final savings = savingsTotal(items, base);
        final savingsAccounts = items
            .where(
              (i) =>
                  !i.account.archived && i.account.type == AccountType.savings,
            )
            .toList();
        final worth = computeNetWorth(
          spendable: spendableTotal(items, base),
          cardDues: creditCardDues(items, base),
          savings: savings,
          goldValue: jewelry.marketValue,
          loansLent: loans.lentRemaining,
          loansBorrowed: loans.borrowedRemaining,
        );
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.netWorth,
                        style: context.type.label.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      AmountText(
                        money: worth.total,
                        format: fmt,
                        style: context.type.amountL.copyWith(
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.netWorthSubtitle,
                        style: context.type.meta.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Semantics(
                  button: true,
                  label: l10n.addAsset,
                  excludeSemantics: true,
                  child: Pressable(
                    radius: 16,
                    onTap: () => context.push('/accounts/new'),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: c.card,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: AppIconView(
                          AppIcon.plus,
                          size: AppIconSize.control,
                          color: c.text,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Pressable(
              radius: 18,
              onTap: onOpenMoney ?? () => context.go('/money'),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: c.card,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: AppGradients.moneyLinkTile.gradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: AppIconView(
                          AppIcon.bank,
                          size: AppIconSize.control,
                          color: AppGradients.moneyLinkTile.on,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.tabMoney, style: context.type.section),
                          const SizedBox(height: 2),
                          Text(
                            l10n.moneyLinkSubtitle,
                            style: context.type.meta,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    AmountText(
                      money: worth.money,
                      format: fmt,
                      style: context.type.section,
                    ),
                    const SizedBox(width: 8),
                    AppIconView(AppIcon.chevronRight, size: 16, color: c.text2),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(
                    l10n.wealth,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.type.section.copyWith(fontSize: 15),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.goldRateLabel,
                  style: context.type.label.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 140,
              child: OverflowBox(
                maxWidth: MediaQuery.sizeOf(context).width,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  children: [
                    Pressable(
                      radius: 22,
                      onTap: () => context.push('/jewelry'),
                      child: _WealthCard(
                        title: l10n.goldLabel,
                        count: l10n.itemCountLabel(jewelry.goldCount),
                        qty: jewelry.goldWeightMg > 0
                            ? jewelry.goldWeight.toVori().format(
                                bangla: fmt.bangla,
                              )
                            : '0 ${l10n.jewelryUnitGram}',
                        value: l10n.worthLabel(fmt.format(jewelry.goldValue)),
                        icon: AppIcon.gem,
                        style: AppGradients.goldCard,
                      ),
                    ),
                    const SizedBox(width: 12),
                    _WealthCard(
                      title: l10n.diamondLabel,
                      count: l10n.itemCountLabel(0),
                      qty: '0 carat',
                      value: l10n.worthLabel(fmt.format(Money.zero(base))),
                      icon: AppIcon.gem,
                      style: AppGradients.diamondCard,
                    ),
                    const SizedBox(width: 12),
                    _WealthCard(
                      title: l10n.bronzeLabel,
                      count: l10n.itemCountLabel(0),
                      qty: '0 g',
                      value: l10n.worthLabel(fmt.format(Money.zero(base))),
                      icon: AppIcon.medal,
                      style: AppGradients.bronzeCard,
                    ),
                    const SizedBox(width: 12),
                    _AddWealthButton(
                      label: l10n.addType,
                      onTap: () => context.push('/jewelry'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.savingsAndLoans,
              style: context.type.section.copyWith(fontSize: 15),
            ),
            const SizedBox(height: 4),
            if (savingsAccounts.isEmpty)
              _AssetRow(
                title: l10n.dpsSavingsLabel,
                subtitle: l10n.accountTypeSavings,
                amount: savings,
                fmt: fmt,
                style: AppGradients.dpsTile,
                icon: AppIcon.budgets,
              )
            else
              for (final s in savingsAccounts)
                _AssetRow(
                  title: s.account.name,
                  subtitle: l10n.accountTypeSavings,
                  amount: s.balance,
                  fmt: fmt,
                  style: AppGradients.dpsTile,
                  icon: AppIcon.budgets,
                ),
            _AssetRow(
              title: l10n.loansLabel,
              subtitle: loans.lentCount == 0 && loans.borrowedCount == 0
                  ? l10n.loansSubtitleEmpty
                  : l10n.loansSubtitleSummary(
                      loans.lentCount,
                      loans.borrowedCount,
                    ),
              amount: loans.net,
              fmt: fmt,
              style: AppGradients.loansTile,
              icon: AppIcon.family,
              onTap: () => context.push('/loans'),
            ),
          ],
        );
      },
    );
  }
}

class _WealthCard extends StatelessWidget {
  const _WealthCard({
    required this.title,
    required this.count,
    required this.qty,
    required this.value,
    required this.icon,
    required this.style,
  });

  final String title;
  final String count;
  final String qty;
  final String value;
  final AppIcon icon;
  final MenuTileStyle style;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 232,
      height: 132,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: style.gradient,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppGradients.cardShadow(context.colors.brightness),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              AppIconView(icon, size: AppIconSize.control, color: style.on),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.type.section.copyWith(
                    fontSize: 15,
                    color: style.on,
                  ),
                ),
              ),
              Text(
                count,
                style: context.type.label.copyWith(
                  fontSize: 12,
                  color: style.on,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                qty,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.amountM.copyWith(color: style.on),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.meta.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: style.on,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddWealthButton extends StatelessWidget {
  const _AddWealthButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Pressable(
        radius: 22,
        onTap: onTap,
        child: Container(
          width: 120,
          height: 132,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: c.edge, width: 1.5),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppIconView(AppIcon.plus, size: 22, color: c.text2),
              const SizedBox(height: 8),
              Text(
                label,
                style: context.type.section.copyWith(
                  fontSize: 13,
                  color: c.text2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AssetRow extends StatelessWidget {
  const _AssetRow({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.fmt,
    required this.style,
    required this.icon,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final Money amount;
  final AmountFormat fmt;
  final MenuTileStyle style;
  final AppIcon icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final row = Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.line)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: style.gradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: AppIconView(
                icon,
                size: AppIconSize.control,
                color: style.on,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.type.section),
                const SizedBox(height: 2),
                Text(subtitle, style: context.type.meta),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AmountText(money: amount, format: fmt, style: context.type.section),
        ],
      ),
    );
    if (onTap == null) return row;
    return Semantics(
      button: true,
      label: title,
      excludeSemantics: true,
      child: Pressable(radius: 12, onTap: onTap, child: row),
    );
  }
}
