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
import 'package:pocket_flow/design/widgets/app_card.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/accounts/domain/account_balances.dart';
import 'package:pocket_flow/features/accounts/presentation/account_providers.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Money tab (v2): header with total spendable minus card dues, horizontal
/// scroll strip for mobile wallets and cash, and stacked cards for banks and
/// credit cards.
class MoneyScreen extends ConsumerStatefulWidget {
  const MoneyScreen({super.key});

  @override
  ConsumerState<MoneyScreen> createState() => _MoneyScreenState();
}

class _MoneyScreenState extends ConsumerState<MoneyScreen> {
  String? _frontCardId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final fmt = ref.watch(amountFormatProvider);
    final base = ref.watch(baseCurrencyProvider);
    final balances = ref.watch(balancesProvider);

    return balances.when(
      loading: () => const SizedBox.shrink(),
      error: (e, _) => Text('$e'),
      data: (items) {
        final active = items.where((i) => !i.account.archived).toList();
        final total = spendableTotal(items, base) - creditCardDues(items, base);
        final wallets = active
            .where(
              (i) =>
                  i.account.type == AccountType.wallet ||
                  i.account.type == AccountType.cash,
            )
            .toList();
        final walletTotal = Money.sum(
          wallets
              .where((i) => i.balance.currency == base)
              .map((i) => i.balance),
          base,
        );
        final cards = active
            .where(
              (i) =>
                  i.account.type == AccountType.bank ||
                  i.account.type == AccountType.creditCard,
            )
            .toList();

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
                        l10n.moneyHeading,
                        style: context.type.label.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      AmountText(
                        money: total,
                        format: fmt,
                        style: context.type.amountL.copyWith(
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.moneySubtitle,
                        style: context.type.meta.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Tooltip(
                  message: l10n.addAccount,
                  child: Semantics(
                    button: true,
                    label: l10n.addAccount,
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
                ),
              ],
            ),
            if (active.isEmpty) ...[
              const SizedBox(height: 20),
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
            ],
            if (wallets.isNotEmpty) ...[
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(
                      l10n.mobileWalletsAndCash,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.type.section.copyWith(fontSize: 15),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AmountText(
                    money: walletTotal,
                    format: fmt,
                    style: context.type.label.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 112,
                child: OverflowBox(
                  maxWidth: MediaQuery.sizeOf(context).width,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    itemCount: wallets.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (_, idx) =>
                        _WalletCard(item: wallets[idx], fmt: fmt),
                  ),
                ),
              ),
            ],
            if (cards.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(
                      l10n.banksAndCards,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.type.section.copyWith(fontSize: 15),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.tapACard,
                    style: context.type.label.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _CardStack(
                cards: cards,
                frontId: _frontCardId,
                fmt: fmt,
                onSelectFront: (id) => setState(() => _frontCardId = id),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _WalletCard extends StatelessWidget {
  const _WalletCard({required this.item, required this.fmt});

  final AccountWithBalance item;
  final AmountFormat fmt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isCash = item.account.type == AccountType.cash;
    final style = AppGradients.walletStyle(item.account.name, isCash: isCash);
    final sub = item.balance.isZero
        ? l10n.addBalance
        : (isCash ? l10n.inWallet : l10n.personal);

    return Container(
      width: 170,
      height: 104,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: style.gradient,
        borderRadius: BorderRadius.circular(20),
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
              AppIconView(
                accountAppIcon(item.account),
                size: AppIconSize.tile,
                color: style.on,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  item.account.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.type.section.copyWith(
                    fontSize: 14,
                    color: style.on,
                  ),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AmountText(
                money: item.balance,
                format: fmt,
                style: context.type.amountM.copyWith(
                  fontSize: 20,
                  color: style.on,
                ),
              ),
              Text(
                sub,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.label.copyWith(
                  fontSize: 12,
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

class _CardStack extends StatelessWidget {
  const _CardStack({
    required this.cards,
    required this.frontId,
    required this.fmt,
    required this.onSelectFront,
  });

  final List<AccountWithBalance> cards;
  final String? frontId;
  final AmountFormat fmt;
  final ValueChanged<String> onSelectFront;

  static const double _peek = 68;
  static const double _cardHeight = 196;

  String _maskedNumber(Account a) {
    var hash = 0;
    for (final unit in a.id.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    final last4 = (1000 + (hash % 9000)).toString();
    return '••••  ••••  ••••  $last4';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final b = context.colors.brightness;
    final resolvedFront = cards.any((c) => c.account.id == frontId)
        ? frontId!
        : (cards
                  .where((c) => c.account.type == AccountType.creditCard)
                  .firstOrNull
                  ?.account
                  .id ??
              cards.last.account.id);

    final behind = cards.where((c) => c.account.id != resolvedFront).toList();
    final front = cards.firstWhere((c) => c.account.id == resolvedFront);
    final ordered = [...behind, front];
    final stackHeight = behind.length * _peek + _cardHeight;

    const animDuration = Duration(milliseconds: 450);
    const animCurve = Cubic(0.2, 0.8, 0.2, 1);

    return SizedBox(
      height: stackHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < ordered.length; i++)
            ...() {
              final item = ordered[i];
              final isFront = item.account.id == resolvedFront;
              final isCredit = item.account.type == AccountType.creditCard;
              final origIdx = cards.indexOf(item);
              final style = AppGradients.bankCardStyle(
                item.account.name,
                isCreditCard: isCredit,
                index: origIdx,
              );
              final icon = isCredit
                  ? AppIcon.creditCard
                  : (item.account.name.toLowerCase().contains('payoneer')
                        ? AppIcon.globe
                        : AppIcon.bank);
              final kindLabel = isCredit
                  ? l10n.accountTypeCreditCard
                  : l10n.accountTypeBank;

              return [
                AnimatedPositioned(
                  key: ValueKey(item.account.id),
                  duration: animDuration,
                  curve: animCurve,
                  left: 0,
                  right: 0,
                  top: i * _peek,
                  height: _cardHeight,
                  child: AnimatedScale(
                    scale: isFront ? 1.0 : 0.96,
                    alignment: Alignment.topCenter,
                    duration: animDuration,
                    curve: animCurve,
                    child: Semantics(
                      button: !isFront,
                      label: item.account.name,
                      child: Pressable(
                        radius: 22,
                        effectColor: style.on,
                        onTap: isFront
                            ? null
                            : () => onSelectFront(item.account.id),
                        child: AnimatedContainer(
                          duration: animDuration,
                          curve: animCurve,
                          height: _cardHeight,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            gradient: style.gradient,
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(
                                color: AppGradients.cardShadow(b, front: isFront),
                                blurRadius: isFront ? 30 : 12,
                                offset: Offset(0, isFront ? 14 : -4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  AppIconView(
                                    icon,
                                    size: AppIconSize.control,
                                    color: style.on,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      item.account.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.type.section.copyWith(
                                        fontSize: 15,
                                        color: style.on,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  AmountText(
                                    money: item.balance,
                                    format: fmt,
                                    style: context.type.section.copyWith(
                                      color: style.on,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                kindLabel,
                                style: context.type.label.copyWith(
                                  fontSize: 12,
                                  color: style.on,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                _maskedNumber(item.account),
                                style: context.type.section.copyWith(
                                  fontSize: 18,
                                  letterSpacing: 2,
                                  color: style.on,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    kindLabel,
                                    style: context.type.meta.copyWith(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: style.on,
                                    ),
                                  ),
                                  Text(
                                    item.account.currencyCode,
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
                        ),
                      ),
                    ),
                  ),
                ),
              ];
            }(),
        ],
      ),
    );
  }
}
