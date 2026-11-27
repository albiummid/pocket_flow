import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/design/category_palette.dart';
import 'package:pocket_flow/design/gradients.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/amount_text.dart';
import 'package:pocket_flow/design/widgets/tinted_tile.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/accounts/presentation/account_providers.dart';
import 'package:pocket_flow/features/categories/domain/category.dart';
import 'package:pocket_flow/features/categories/presentation/category_providers.dart';
import 'package:pocket_flow/features/settings/domain/app_settings.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/today/domain/today_summary.dart';
import 'package:pocket_flow/features/today/presentation/today_providers.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/features/transactions/presentation/transaction_providers.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final fmt = ref.watch(amountFormatProvider);
    final summary = ref.watch(todaySummaryProvider);
    final day = ref.watch(selectedDayProvider);
    final locale = Localizations.localeOf(context).toString();

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          Row(
            children: [
              Expanded(child: Text(l10n.tabToday, style: context.type.title)),
              Text(
                DateFormat.MMMEd(locale).format(day),
                style: context.type.meta,
              ),
            ],
          ),
          const SizedBox(height: 14),
          summary.when(
            data: (s) => Column(
              children: [
                _HeroCard(summary: s, fmt: fmt),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _FlowCard(
                        label: l10n.income,
                        money: s.income,
                        fmt: fmt,
                        gradient: AppGradients.income(),
                        foreground: AppGradients.onIncome,
                        icon: Icons.south_west_rounded,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _FlowCard(
                        label: l10n.expenses,
                        money: s.expenses,
                        fmt: fmt,
                        gradient: AppGradients.expense(),
                        foreground: AppGradients.onExpense,
                        icon: Icons.north_east_rounded,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            loading: () => const SizedBox(height: 220),
            error: (e, _) => Text('$e', style: context.type.meta),
          ),
          const SizedBox(height: 22),
          Text(l10n.ledger, style: context.type.section),
          const SizedBox(height: 4),
          _Ledger(day: day),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.summary, required this.fmt});

  final TodaySummary summary;
  final AmountFormat fmt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.type;
    final label = t.label.copyWith(
      color: AppGradients.onHero,
      fontWeight: FontWeight.w700,
    );
    final stat = t.meta.copyWith(color: AppGradients.onHero);
    return Container(
      padding: const EdgeInsets.all(AppSpace.s16),
      decoration: BoxDecoration(
        gradient: AppGradients.hero(context.colors.brightness),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  l10n.safeToSpendToday,
                  style: label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.ofBudget(fmt.format(summary.safe.dailyBudget)),
                style: label,
                maxLines: 1,
              ),
            ],
          ),
          const SizedBox(height: 10),
          AmountText(
            money: summary.safe.remaining,
            format: fmt,
            style: t.amountL.copyWith(fontSize: 40),
            color: AppGradients.onHero,
          ),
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
          const SizedBox(height: 12),
          Row(
            children: [
              _Stat(l10n.balance, summary.balance, fmt, stat),
              _Stat(l10n.reserved, summary.reserved, fmt, stat),
              _Stat(l10n.free, summary.free, fmt, stat),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.money, this.fmt, this.style);

  final String label;
  final Money money;
  final AmountFormat fmt;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: style),
          AmountText(
            money: money,
            format: fmt,
            style: context.type.section.copyWith(fontSize: 14),
            color: AppGradients.onHero,
          ),
        ],
      ),
    );
  }
}

class _FlowCard extends StatelessWidget {
  const _FlowCard({
    required this.label,
    required this.money,
    required this.fmt,
    required this.gradient,
    required this.foreground,
    required this.icon,
  });

  final String label;
  final Money money;
  final AmountFormat fmt;
  final Gradient gradient;
  final Color foreground;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    return Container(
      height: 96,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: foreground),
              const SizedBox(width: 8),
              Text(
                label,
                style: t.section.copyWith(fontSize: 14, color: foreground),
              ),
            ],
          ),
          AmountText(
            money: money,
            format: fmt,
            style: t.amountM,
            color: foreground,
          ),
        ],
      ),
    );
  }
}

class _Ledger extends ConsumerWidget {
  const _Ledger({required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final fmt = ref.watch(amountFormatProvider);
    final settings = ref.watch(settingsProvider);
    final bangla = settings.languageCode == 'bn';
    final rows = ref.watch(ledgerProvider(day));
    final accounts = {
      for (final a in ref.watch(accountsProvider).value ?? const <Account>[])
        a.id: a.name,
    };
    final cats = {
      for (final k in ref.watch(categoriesProvider).value ?? const <Category>[])
        k.id: k,
    };

    return rows.when(
      loading: () => const SizedBox(height: 80),
      error: (e, _) => Text('$e', style: context.type.meta),
      data: (txs) {
        if (txs.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(l10n.noTransactions, style: context.type.meta),
          );
        }
        return Column(
          children: [
            for (final tx in txs)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: c.line)),
                ),
                child: Row(
                  children: [
                    _tile(context, tx, cats[tx.categoryId], settings.iconStyle),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tx.title.isEmpty
                                ? (cats[tx.categoryId]?.name(bangla: bangla) ??
                                      '')
                                : tx.title,
                            style: context.type.body,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            tx.kind == TransactionKind.transfer
                                ? '${accounts[tx.accountId] ?? ''} → ${accounts[tx.toAccountId] ?? ''}'
                                : '${accounts[tx.accountId] ?? ''}'
                                      '${cats[tx.categoryId] == null ? '' : ' · ${cats[tx.categoryId]!.name(bangla: bangla)}'}',
                            style: context.type.tag,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    AmountText(
                      money: tx.kind == TransactionKind.expense
                          ? -tx.amount
                          : tx.amount,
                      format: fmt,
                      style: context.type.section,
                      color: tx.kind == TransactionKind.income
                          ? c.incomeText
                          : null,
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _tile(
    BuildContext context,
    Transaction tx,
    Category? cat,
    CategoryIconStyle style,
  ) {
    final tone = categoryTone(cat?.colorKey ?? 'indigo');
    return TintedTile(
      icon: tx.kind == TransactionKind.transfer
          ? Icons.swap_horiz_rounded
          : categoryIcon(cat?.iconKey ?? ''),
      tone: tone.tone,
      onTone: tone.onTone,
      fg: tone.fg(context.colors.brightness),
      style: style == CategoryIconStyle.classic
          ? IconStyle.classic
          : IconStyle.simple,
    );
  }
}
