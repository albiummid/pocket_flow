import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/amount_text.dart';
import 'package:pocket_flow/design/widgets/app_card.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/accounts/domain/account_balances.dart';
import 'package:pocket_flow/features/accounts/presentation/account_providers.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Money tab: bank-related things only.
///
/// Layout rule (decided): box or card depends on the account type and how
/// many accounts of that type exist, never on the type's name.
///  * spendable types (bank, wallet, cash) are boxes: a type with several
///    accounts gets one wide box, a type with one account a small box;
///  * everything else (credit card, savings, gold) is a stacked card.
class MoneyScreen extends ConsumerWidget {
  const MoneyScreen({super.key});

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
          final total =
              spendableTotal(items, base) - creditCardDues(items, base);
          final spendable = items
              .where((i) => i.account.type.isSpendable && !i.account.archived)
              .toList();
          final others = items
              .where((i) => !i.account.type.isSpendable && !i.account.archived)
              .toList();
          final byType = <AccountType, List<AccountWithBalance>>{};
          for (final i in spendable) {
            byType.putIfAbsent(i.account.type, () => []).add(i);
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.moneyHeading, style: context.type.label),
                        AmountText(
                          money: total,
                          format: fmt,
                          style: context.type.amountL,
                        ),
                        Text(l10n.moneySubtitle, style: context.type.meta),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.addAccount,
                    onPressed: () => context.push('/accounts/new'),
                    icon: const Icon(Icons.add_rounded),
                    iconSize: AppIconSize.nav,
                    constraints: const BoxConstraints.tightFor(
                      width: kMinTapTarget,
                      height: kMinTapTarget,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (items.isEmpty)
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.noAccountsYet, style: context.type.body),
                      const SizedBox(height: AppSpace.s12),
                      FilledButton(
                        onPressed: () => context.push('/accounts/new'),
                        child: Text(l10n.addAccount),
                      ),
                    ],
                  ),
                ),
              LayoutBuilder(
                builder: (context, box) {
                  final half = (box.maxWidth - 10) / 2;
                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final group in byType.values)
                        SizedBox(
                          width: group.length > 1 ? box.maxWidth : half,
                          child: AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (final i in group)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                    ),
                                    child: _Row(item: i, fmt: fmt),
                                  ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 10),
              for (final i in others)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    child: _Row(item: i, fmt: fmt),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.item, required this.fmt});

  final AccountWithBalance item;
  final AmountFormat fmt;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.account.name,
          style: context.type.meta,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        AmountText(
          money: item.balance,
          format: fmt,
          style: context.type.section,
          color: item.balance.isNegative ? context.colors.expense : null,
        ),
      ],
    );
  }
}
