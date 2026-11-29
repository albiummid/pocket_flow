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
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/accounts/presentation/account_providers.dart';
import 'package:pocket_flow/features/categories/domain/category.dart';
import 'package:pocket_flow/features/categories/presentation/category_providers.dart';
import 'package:pocket_flow/features/settings/domain/app_settings.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/today/domain/date_range.dart';
import 'package:pocket_flow/features/today/presentation/hideable_amount.dart';
import 'package:pocket_flow/features/today/presentation/today_cards.dart';
import 'package:pocket_flow/features/today/presentation/today_providers.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/features/transactions/presentation/transaction_providers.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Transactions in the selected range, grouped by day (newest first), each as
/// a card with category and account chips, the title and the amount.
class TodayLedger extends ConsumerWidget {
  const TodayLedger({super.key, required this.range, this.onOpenQuickAdd});

  final DateRange range;
  final VoidCallback? onOpenQuickAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final limit = ref.watch(ledgerLimitProvider);
    final rows = ref.watch(
      rangeLedgerProvider((start: range.start, end: range.end, limit: limit)),
    );
    final accounts = {
      for (final a in ref.watch(accountsProvider).value ?? const <Account>[])
        a.id: a,
    };
    final cats = {
      for (final k in ref.watch(categoriesProvider).value ?? const <Category>[])
        k.id: k,
    };
    final now = ref.watch(clockProvider).now();

    // The ledger scrolls on its own; the header and cards above stay put.
    const padding = EdgeInsets.fromLTRB(20, 4, 20, 120);
    return rows.when(
      loading: () => const SizedBox.shrink(),
      error: (e, _) => ListView(padding: padding, children: [Text('$e')]),
      data: (txs) {
        if (txs.isEmpty) {
          return ListView(
            padding: padding,
            children: [
              if (onOpenQuickAdd != null)
                _QuickAddTriggerBar(onTap: onOpenQuickAdd!),
              const UpcomingOverdueBars(),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text(l10n.noTransactions, style: context.type.meta),
                ),
              ),
            ],
          );
        }
        final byDay = <DateTime, List<Transaction>>{};
        for (final tx in txs) {
          byDay.putIfAbsent(tx.occurredAt.startOfDay, () => []).add(tx);
        }
        final days = byDay.keys.toList()..sort((a, b) => b.compareTo(a));
        // A full page may cut the oldest day short, so that day's total would
        // be wrong and is left out until every row is loaded.
        final hasMore = txs.length == limit;
        return ListView(
          padding: padding,
          children: [
            if (onOpenQuickAdd != null)
              _QuickAddTriggerBar(onTap: onOpenQuickAdd!),
            const UpcomingOverdueBars(),
            for (final day in days)
              _DayGroup(
                day: day,
                now: now,
                txs: (byDay[day]!
                  ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt))),
                accounts: accounts,
                cats: cats,
                partial: hasMore && day == days.last,
              ),
            if (hasMore)
              _ShowMoreButton(
                onTap: () => ref.read(ledgerLimitProvider.notifier).showMore(),
              ),
          ],
        );
      },
    );
  }
}

class _DayGroup extends ConsumerWidget {
  const _DayGroup({
    required this.day,
    required this.now,
    required this.txs,
    required this.accounts,
    required this.cats,
    this.partial = false,
  });

  final DateTime day;
  final DateTime now;
  final List<Transaction> txs;
  final Map<String, Account> accounts;
  final Map<String, Category> cats;

  /// True when the page may not hold every row of this day.
  final bool partial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).toString();
    final fmt = ref.watch(amountFormatProvider);
    final base = ref.watch(baseCurrencyProvider);
    final ledgerLines = ref.watch(
      currentSettingsProvider.select((s) => s.ledgerLines),
    );
    final bangla = fmt.bangla;
    String digits(String s) => bangla ? toBanglaDigits(s) : s;

    final today = now.startOfDay;
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    final sub = day == today
        ? l10n.rangeToday
        : day == yesterday
        ? l10n.rangeYesterday
        : DateFormat.EEEE(locale).format(day);

    // The day total gives every row away, so it appears only when all of them
    // are visible.
    final allVisible = txs.every(
      (t) => ref.watch(amountVisibleProvider('l${t.id}')),
    );
    var net = Money.zero(base);
    for (final t in txs) {
      if (t.currency != base) continue;
      net = switch (t.kind) {
        TransactionKind.income => net + t.amount,
        TransactionKind.expense => net - t.amount,
        TransactionKind.transfer => net,
      };
    }
    final total = allVisible && !partial
        ? '${net.isNegative ? 'âˆ’' : '+'}${fmt.format(net.abs())}'
        : maskedAmount(base);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        digits(DateFormat('d MMMM', locale).format(day)),
                        style: context.type.section.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(sub, style: context.type.meta),
                    ],
                  ),
                ),
                Text(
                  total,
                  style: context.type.section.copyWith(
                    fontSize: 14,
                    color: c.text2,
                  ),
                ),
              ],
            ),
          ),
          for (final tx in txs) ...[
            DecoratedBox(
              decoration: ledgerLines
                  ? BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: c.line.withValues(alpha: 0.7),
                        ),
                      ),
                    )
                  : const BoxDecoration(),
              child: Padding(
                padding: EdgeInsets.only(bottom: ledgerLines ? 8 : 0),
                child: _TxCard(tx: tx, accounts: accounts, cats: cats),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _TxCard extends ConsumerWidget {
  const _TxCard({required this.tx, required this.accounts, required this.cats});

  final Transaction tx;
  final Map<String, Account> accounts;
  final Map<String, Category> cats;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final settings = ref.watch(currentSettingsProvider);
    final bangla = settings.languageCode == 'bn';
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final id = 'l${tx.id}';
    final cat = cats[tx.categoryId];
    final account = accounts[tx.accountId];
    final isIncome = tx.kind == TransactionKind.income;
    final isTransfer = tx.kind == TransactionKind.transfer;
    final time = DateFormat('h:mm a', locale).format(tx.occurredAt);

    final title = tx.title.isNotEmpty
        ? tx.title
        : (cat?.name(bangla: bangla) ?? '');

    final dotBg = isTransfer ? c.transfer : (isIncome ? c.income : c.ink);
    final dotFg = isTransfer ? c.onTransfer : (isIncome ? c.onIncome : c.onInk);
    final dotIcon = isTransfer
        ? AppIcon.swap
        : (isIncome ? AppIcon.arrowDown : AppIcon.arrowUp);

    final hide = ref.watch(
      currentSettingsProvider.select((s) => s.hideAmounts),
    );
    final visible = ref.watch(amountVisibleProvider(id));

    return Semantics(
      button: true,
      child: Pressable(
        radius: 18,
        onTap: () {
          if (hide && !visible) {
            ref.read(revealedCardsProvider.notifier).toggle(id);
          } else {
            context.push('/transactions/${tx.id}', extra: tx);
          }
        },
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: _CategoryChip(
                      cat: cat,
                      isTransfer: isTransfer,
                      transferLabel: l10n.kindTransfer,
                      bangla: bangla,
                      style: settings.iconStyle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  if (account != null)
                    Flexible(
                      child: _AccountPill(
                        account: account,
                        to: isTransfer ? accounts[tx.toAccountId] : null,
                      ),
                    ),
                  const Spacer(),
                  Text(
                    bangla ? toBanglaDigits(time) : time,
                    style: context.type.label.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              if (title.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.type.section,
                ),
              ],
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
                  Flexible(
                    child: HideableAmount(
                      id: id,
                      money: tx.amount,
                      prefix: isIncome ? '+' : '',
                      style: context.type.amountM.copyWith(fontSize: 18),
                      color: isIncome ? c.incomeText : null,
                    ),
                  ),
                  const Spacer(),
                  if (hide)
                    Pressable(
                      circle: true,
                      onTap: () =>
                          ref.read(revealedCardsProvider.notifier).toggle(id),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: CardEye(id: id, color: c.text2, size: 20),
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

/// Loads the next page of the Today ledger.
class _ShowMoreButton extends StatelessWidget {
  const _ShowMoreButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Pressable(
        radius: 14,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: kMinTapTarget),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.line),
          ),
          child: Text(
            l10n.showMore,
            style: context.type.meta.copyWith(
              fontWeight: FontWeight.w600,
              color: c.primaryText,
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickAddTriggerBar extends StatelessWidget {
  const _QuickAddTriggerBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        label: l10n.quickAddTrigger,
        excludeSemantics: true,
        child: Pressable(
          radius: 14,
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: kMinTapTarget),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.line),
            ),
            child: Row(
              children: [
                AppIconView(
                  AppIcon.edit,
                  size: AppIconSize.tile,
                  color: c.primaryText,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.quickAddTrigger,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.type.meta.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tapping a ledger card reveals just that card while amounts are hidden.
class RevealTapRow extends ConsumerWidget {
  const RevealTapRow({super.key, required this.id, required this.child});

  final String id;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      RevealTap(id: id, radius: 18, child: child);
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.cat,
    required this.isTransfer,
    required this.transferLabel,
    required this.bangla,
    required this.style,
  });

  final Category? cat;
  final bool isTransfer;
  final String transferLabel;
  final bool bangla;
  final CategoryIconStyle style;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tone = categoryTone(cat?.colorKey ?? 'indigo');
    final bg = isTransfer ? c.well : tone.tone;
    final fg = isTransfer ? c.text : tone.onTone;
    final icon = isTransfer
        ? AppIcon.swap
        : categoryAppIcon(cat?.iconKey ?? '');
    final name = isTransfer ? transferLabel : (cat?.name(bangla: bangla) ?? '');
    return Container(
      height: 30,
      padding: const EdgeInsetsDirectional.only(start: 8, end: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIconView(icon, size: 16, color: fg),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.type.label.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountPill extends StatelessWidget {
  const _AccountPill({required this.account, this.to});

  final Account account;
  final Account? to;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      height: 30,
      padding: const EdgeInsetsDirectional.only(start: 8, end: 12),
      decoration: BoxDecoration(
        color: c.paper,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIconView(accountAppIcon(account), size: 16, color: c.text),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              to == null ? account.name : '${account.name} â†’ ${to!.name}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.type.label.copyWith(
                color: c.text,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
