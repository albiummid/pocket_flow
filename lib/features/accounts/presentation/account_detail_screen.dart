import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/clock.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/category_palette.dart';
import 'package:pocket_flow/design/gradients.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/amount_text.dart';
import 'package:pocket_flow/design/widgets/app_sheet.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/accounts/domain/account_balances.dart';
import 'package:pocket_flow/features/accounts/presentation/account_providers.dart';
import 'package:pocket_flow/features/categories/domain/category.dart';
import 'package:pocket_flow/features/categories/presentation/category_providers.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/features/transactions/presentation/transaction_providers.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Account detail view (`/accounts/:id`) matching `AccountDetail.dc.html`.
class AccountDetailScreen extends ConsumerWidget {
  const AccountDetailScreen({super.key, required this.accountId});

  final String accountId;

  String _typeLabel(AppLocalizations l10n, AccountType type) => switch (type) {
    AccountType.bank => l10n.accountTypeBank,
    AccountType.wallet => l10n.accountTypeWallet,
    AccountType.cash => l10n.accountTypeCash,
    AccountType.creditCard => l10n.accountTypeCreditCard,
    AccountType.savings => l10n.accountTypeSavings,
    AccountType.gold => l10n.accountTypeGold,
  };

  MenuTileStyle _heroStyle(Account a) {
    if (a.type == AccountType.wallet || a.type == AccountType.cash) {
      return AppGradients.walletStyle(
        a.name,
        isCash: a.type == AccountType.cash,
      );
    }
    return AppGradients.bankCardStyle(
      a.name,
      isCreditCard: a.type == AccountType.creditCard,
    );
  }

  Future<void> _showCorrectBalanceDialog(
    BuildContext context,
    WidgetRef ref,
    AccountWithBalance item,
  ) async {
    final account = item.account;
    final initialMinor = item.balance.minor;
    final sign = initialMinor < 0 ? '-' : '';
    final abs = initialMinor.abs();
    final whole = abs ~/ account.currency.factor;
    final frac = abs % account.currency.factor;
    final initialText = frac == 0
        ? '$sign$whole'
        : '$sign$whole.${frac.toString().padLeft(account.currency.minorDigits, '0')}';

    final updatedMinor = await showAppDialog<int>(
      context: context,
      builder: (_) => _CorrectBalanceDialog(
        currency: account.currency,
        initialText: initialText,
      ),
    );
    if (updatedMinor == null) return;
    final currentFlowMinor = item.balance.minor - account.openingMinor;
    final nextOpeningMinor = updatedMinor - currentFlowMinor;
    await ref
        .read(accountRepositoryProvider)
        .upsert(account.copyWith(openingMinor: nextOpeningMinor));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final fmt = ref.watch(amountFormatProvider);
    final now = ref.watch(clockProvider).now();
    final locale = Localizations.localeOf(context).toString();

    final balances = ref.watch(balancesProvider);
    final txsAsync = ref.watch(accountTransactionsProvider(accountId));
    final accountsMap = {
      for (final a in ref.watch(accountsProvider).value ?? const <Account>[])
        a.id: a,
    };
    final catsMap = {
      for (final k in ref.watch(categoriesProvider).value ?? const <Category>[])
        k.id: k,
    };

    return Scaffold(
      backgroundColor: c.paper,
      body: SafeArea(
        child: balances.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (items) {
            final item = items
                .where((i) => i.account.id == accountId)
                .firstOrNull;
            if (item == null) {
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: _TopSquareButton(
                        icon: AppIcon.back,
                        label: l10n.backAction,
                        onTap: () => context.pop(),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        l10n.accountNotFound,
                        style: context.type.meta,
                      ),
                    ),
                  ),
                ],
              );
            }

            final account = item.account;
            final style = _heroStyle(account);
            final txs = txsAsync.value ?? const <Transaction>[];

            var monthIncomeMinor = 0;
            var monthSpentMinor = 0;
            for (final tx in txs) {
              if (tx.occurredAt.year != now.year ||
                  tx.occurredAt.month != now.month) {
                continue;
              }
              switch (tx.kind) {
                case TransactionKind.income:
                  if (tx.accountId == account.id) {
                    monthIncomeMinor += tx.amountMinor;
                  }
                case TransactionKind.expense:
                  if (tx.accountId == account.id) {
                    monthSpentMinor += tx.amountMinor;
                  }
                case TransactionKind.transfer:
                  if (tx.toAccountId == account.id) {
                    monthIncomeMinor += tx.amountMinor;
                  } else if (tx.accountId == account.id) {
                    monthSpentMinor += tx.amountMinor;
                  }
              }
            }
            final monthIncome = Money(monthIncomeMinor, account.currency);
            final monthSpent = Money(monthSpentMinor, account.currency);
            final monthName = DateFormat.MMMM(locale).format(now);

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              children: [
                Row(
                  children: [
                    _TopSquareButton(
                      icon: AppIcon.back,
                      label: l10n.backAction,
                      onTap: () => context.pop(),
                    ),
                    const Spacer(),
                    Semantics(
                      button: true,
                      label: l10n.correctBalance,
                      excludeSemantics: true,
                      child: Pressable(
                        radius: 12,
                        onTap: () =>
                            _showCorrectBalanceDialog(context, ref, item),
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: c.card,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            l10n.correctBalance,
                            style: context.type.section.copyWith(fontSize: 13),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpace.s8),
                    _TopSquareButton(
                      icon: account.archived
                          ? AppIcon.unarchive
                          : AppIcon.archive,
                      label: account.archived
                          ? l10n.unarchiveAccount
                          : l10n.archiveAccount,
                      onTap: () => ref
                          .read(accountRepositoryProvider)
                          .setArchived(account.id, archived: !account.archived),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                          decoration: BoxDecoration(gradient: style.gradient),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  AppIconView(
                                    accountAppIcon(account),
                                    size: 22,
                                    color: style.on,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      account.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.type.section.copyWith(
                                        color: style.on,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    height: 24,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: style.on.withValues(alpha: 0.18),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      account.archived
                                          ? l10n.archivedBadge
                                          : _typeLabel(l10n, account.type),
                                      style: context.type.label.copyWith(
                                        color: style.on,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              AmountText(
                                money: item.balance,
                                format: fmt,
                                style: context.type.amountL.copyWith(
                                  letterSpacing: -1,
                                  color: style.on,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  children: [
                                    Text(
                                      l10n.incomeThisMonth,
                                      style: context.type.label.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    AmountText(
                                      money: monthIncome,
                                      format: fmt,
                                      style: context.type.section.copyWith(
                                        color: c.incomeText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(width: 1, height: 36, color: c.line),
                              Expanded(
                                child: Column(
                                  children: [
                                    Text(
                                      l10n.spentThisMonth,
                                      style: context.type.label.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    AmountText(
                                      money: monthSpent,
                                      format: fmt,
                                      style: context.type.section,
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
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionButton(
                        label: l10n.kindExpense,
                        background: c.ink,
                        foreground: c.onInk,
                        onTap: () => context.push(
                          '/add?kind=expense&accountId=${account.id}',
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpace.s8),
                    Expanded(
                      child: _QuickActionButton(
                        label: l10n.kindIncome,
                        background: c.mint,
                        foreground: c.onMint,
                        onTap: () => context.push(
                          '/add?kind=income&accountId=${account.id}',
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpace.s8),
                    Expanded(
                      child: _QuickActionButton(
                        label: l10n.kindTransfer,
                        background: c.card,
                        foreground: c.text,
                        onTap: () => context.push(
                          '/add?kind=transfer&accountId=${account.id}',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.transactionsHeading,
                      style: context.type.section.copyWith(fontSize: 15),
                    ),
                    Text(
                      monthName,
                      style: context.type.label.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (txs.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        l10n.noTransactions,
                        style: context.type.meta,
                      ),
                    ),
                  )
                else
                  for (final tx in txs) ...[
                    _AccountTxCard(
                      tx: tx,
                      accountId: account.id,
                      accounts: accountsMap,
                      cats: catsMap,
                      now: now,
                    ),
                    const SizedBox(height: 10),
                  ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TopSquareButton extends StatelessWidget {
  const _TopSquareButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final AppIcon icon;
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
        radius: 12,
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: AppIconView(icon, size: AppIconSize.control, color: c.text),
          ),
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Pressable(
        radius: 12,
        effectColor: foreground,
        onTap: onTap,
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.type.section.copyWith(
              fontSize: 13,
              color: foreground,
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountTxCard extends ConsumerWidget {
  const _AccountTxCard({
    required this.tx,
    required this.accountId,
    required this.accounts,
    required this.cats,
    required this.now,
  });

  final Transaction tx;
  final String accountId;
  final Map<String, Account> accounts;
  final Map<String, Category> cats;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final fmt = ref.watch(amountFormatProvider);
    final bangla = fmt.bangla;
    final locale = Localizations.localeOf(context).toString();
    final cat = cats[tx.categoryId];

    final isTransfer = tx.kind == TransactionKind.transfer;
    final isIncoming =
        tx.kind == TransactionKind.income ||
        (isTransfer && tx.toAccountId == accountId);

    final chipTone = isTransfer
        ? null
        : categoryTone(cat?.colorKey ?? 'indigo');
    final chipBg = isTransfer ? c.soft : chipTone!.tone;
    final chipFg = isTransfer ? c.transfer : chipTone!.onTone;
    final chipIcon = isTransfer
        ? AppIcon.swap
        : categoryAppIcon(cat?.iconKey ?? '');
    final chipLabel = isTransfer
        ? (isIncoming ? l10n.transferIn : l10n.transferOut)
        : (cat?.name(bangla: bangla) ?? l10n.noCategory);

    String title;
    if (tx.title.isNotEmpty) {
      title = tx.title;
    } else if (isTransfer) {
      final otherId = isIncoming ? tx.accountId : tx.toAccountId;
      final otherName = accounts[otherId]?.name ?? l10n.kindTransfer;
      title = isIncoming
          ? l10n.fromAccountTitle(otherName)
          : l10n.toAccountTitle(otherName);
    } else {
      title = cat?.name(bangla: bangla) ?? l10n.noCategory;
    }

    final sameDay = tx.occurredAt.startOfDay == now.startOfDay;
    final whenRaw = sameDay
        ? l10n.todayAt(DateFormat('h:mm a', locale).format(tx.occurredAt))
        : DateFormat('EEE, d MMM', locale).format(tx.occurredAt);
    final when = bangla ? toBanglaDigits(whenRaw) : whenRaw;

    final dotBg = isIncoming ? c.mint : c.ink;
    final dotFg = isIncoming ? c.onMint : c.onInk;
    final dotIcon = isIncoming ? AppIcon.arrowDown : AppIcon.arrowUp;

    return Semantics(
      button: true,
      child: Pressable(
        radius: 16,
        onTap: () => context.push('/transactions/${tx.id}', extra: tx),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Container(
                      height: 30,
                      padding: const EdgeInsetsDirectional.only(
                        start: 8,
                        end: 12,
                      ),
                      decoration: BoxDecoration(
                        color: chipBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppIconView(chipIcon, size: 16, color: chipFg),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              chipLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.type.label.copyWith(
                                color: chipFg,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    when,
                    style: context.type.label.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.type.section,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: dotBg,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: AppIconView(dotIcon, size: 13, color: dotFg),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${isIncoming ? '+' : ''}${fmt.format(tx.amount)}',
                    style: context.type.amountM.copyWith(
                      fontSize: 18,
                      color: isIncoming ? c.mintText : c.text,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CorrectBalanceDialog extends StatefulWidget {
  const _CorrectBalanceDialog({
    required this.currency,
    required this.initialText,
  });

  final Currency currency;
  final String initialText;

  @override
  State<_CorrectBalanceDialog> createState() => _CorrectBalanceDialogState();
}

class _CorrectBalanceDialogState extends State<_CorrectBalanceDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialText,
  );
  bool _showError = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.correctBalance,
            style: context.type.title.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpace.s12),
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            style: context.type.amountM,
            decoration: InputDecoration(
              labelText: l10n.newBalanceLabel,
              prefixText: '${widget.currency.symbol} ',
            ),
          ),
          if (_showError) ...[
            const SizedBox(height: AppSpace.s8),
            Text(
              l10n.errorInvalidAmount,
              style: context.type.meta.copyWith(color: c.expense),
            ),
          ],
          const SizedBox(height: AppSpace.s20),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.cancelAction),
              ),
              const SizedBox(width: AppSpace.s8),
              FilledButton(
                onPressed: () {
                  final raw = fromBanglaDigits(_controller.text)
                      .replaceAll(',', '')
                      .trim();
                  Money? parsed;
                  try {
                    parsed = raw.isEmpty
                        ? null
                        : Money.parse(raw, widget.currency);
                  } on FormatException {
                    parsed = null;
                  }
                  if (parsed == null) {
                    setState(() => _showError = true);
                    return;
                  }
                  Navigator.of(context).pop(parsed.minor);
                },
                child: Text(l10n.save),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
