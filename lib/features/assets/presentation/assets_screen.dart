import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/amount_text.dart';
import 'package:pocket_flow/design/widgets/app_card.dart';
import 'package:pocket_flow/features/accounts/domain/account_balances.dart';
import 'package:pocket_flow/features/accounts/presentation/account_providers.dart';
import 'package:pocket_flow/features/assets/domain/net_worth.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Assets tab: net worth and what it is made of.
/// Gold and loans are zero until those features land.
class AssetsScreen extends ConsumerWidget {
  const AssetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final fmt = ref.watch(amountFormatProvider);
    final base = ref.watch(baseCurrencyProvider);
    final balances = ref.watch(balancesProvider);

    return SafeArea(
      bottom: false,
      child: balances.when(
        loading: () => const SizedBox.shrink(),
        error: (e, _) => Text('$e'),
        data: (items) {
          final savings = savingsTotal(items, base);
          final worth = computeNetWorth(
            spendable: spendableTotal(items, base),
            cardDues: creditCardDues(items, base),
            savings: savings,
            goldValue: Money.zero(base), // TODO(jewelry)
            loansLent: Money.zero(base), // TODO(loans)
            loansBorrowed: Money.zero(base), // TODO(loans)
          );
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
            children: [
              Text(l10n.tabAssets, style: context.type.label),
              AmountText(
                money: worth.total,
                format: fmt,
                style: context.type.amountL,
              ),
              const SizedBox(height: 6),
              Text(l10n.assetsPlaceholder, style: context.type.meta),
              const SizedBox(height: 20),
              AppCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(l10n.tabMoney, style: context.type.body),
                    ),
                    AmountText(
                      money: worth.money,
                      format: fmt,
                      style: context.type.section,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              AppCard(
                child: Row(
                  children: [
                    const Expanded(child: Text('DPS')),
                    AmountText(
                      money: savings,
                      format: fmt,
                      style: context.type.section,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
