import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/category_palette.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/app_sheet.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/design/widgets/tinted_tile.dart';
import 'package:pocket_flow/features/categories/domain/category.dart';
import 'package:pocket_flow/features/categories/presentation/category_providers.dart';
import 'package:pocket_flow/features/plan/domain/budget.dart';
import 'package:pocket_flow/features/plan/presentation/plan_providers.dart';
import 'package:pocket_flow/features/settings/domain/app_settings.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/features/transactions/presentation/transaction_providers.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Category management screen (`/categories`), matching `Categories.dc.html`.
class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  CategoryKind _selectedKind = CategoryKind.expense;

  Future<void> _showNewCategoryDialog() async {
    final created = await showAppDialog<Category>(
      context: context,
      builder: (ctx) => _NewCategoryDialog(
        initialKind: _selectedKind,
        id: ref.read(newIdProvider)(),
      ),
    );

    if (created != null) {
      await ref.read(categoryRepositoryProvider).upsert(created);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final fmt = ref.watch(amountFormatProvider);
    final bangla = fmt.bangla;
    final iconStyle = ref.watch(
      currentSettingsProvider.select((s) => s.iconStyle),
    );
    final base = ref.watch(baseCurrencyProvider);
    final now = ref.watch(clockProvider).now();
    final locale = Localizations.localeOf(context).toString();

    final allCats = ref.watch(categoriesProvider).value ?? const <Category>[];
    final expenseCats = allCats
        .where((k) => k.kind == CategoryKind.expense)
        .toList();
    final incomeCats = allCats
        .where((k) => k.kind == CategoryKind.income)
        .toList();
    final shown = _selectedKind == CategoryKind.expense
        ? expenseCats
        : incomeCats;

    final monthStart = DateTime(now.year, now.month);
    final monthEnd = DateTime(now.year, now.month + 1);
    final txs =
        ref
            .watch(
              rangeLedgerProvider((
                start: monthStart,
                end: monthEnd,
                limit: null,
              )),
            )
            .value ??
        const <Transaction>[];
    final budgets = ref.watch(budgetsProvider).value ?? const <Budget>[];

    final spentByCat = <String, int>{};
    for (final tx in txs) {
      if (tx.categoryId == null || tx.currencyCode != base.code) continue;
      if ((_selectedKind == CategoryKind.expense &&
              tx.kind == TransactionKind.expense) ||
          (_selectedKind == CategoryKind.income &&
              tx.kind == TransactionKind.income)) {
        spentByCat[tx.categoryId!] =
            (spentByCat[tx.categoryId!] ?? 0) + tx.amountMinor;
      }
    }
    final budgetByCat = {for (final b in budgets) b.categoryId: b.limitMinor};
    final monthLabel = DateFormat.MMMM(locale).format(now);

    return Scaffold(
      backgroundColor: c.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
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
                          l10n.categoriesTitle,
                          style: context.type.title.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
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
                          child: _KindTab(
                            label: l10n.categoriesExpenseTab(
                              expenseCats.length,
                            ),
                            selected: _selectedKind == CategoryKind.expense,
                            onTap: () => setState(
                              () => _selectedKind = CategoryKind.expense,
                            ),
                          ),
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: _KindTab(
                            label: l10n.categoriesIncomeTab(incomeCats.length),
                            selected: _selectedKind == CategoryKind.income,
                            onTap: () => setState(
                              () => _selectedKind = CategoryKind.income,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          monthLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.type.label.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          l10n.categoriesSpentBudget,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.type.label.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                children: [
                  Container(
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: c.line)),
                    ),
                    child: Column(
                      children: [
                        for (final cat in shown)
                          _CategoryRow(
                            category: cat,
                            bangla: bangla,
                            iconStyle: iconStyle,
                            spentMinor: spentByCat[cat.id] ?? 0,
                            limitMinor: budgetByCat[cat.id] ?? 0,
                            base: base,
                            fmt: fmt,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Semantics(
                    button: true,
                    label: l10n.categoriesNewButton,
                    excludeSemantics: true,
                    child: Pressable(
                      radius: 14,
                      onTap: _showNewCategoryDialog,
                      child: Container(
                        height: 52,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: c.primary, width: 1.5),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          l10n.categoriesNewButton,
                          style: context.type.section.copyWith(
                            fontSize: 15,
                            color: c.primaryText,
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

class _KindTab extends StatelessWidget {
  const _KindTab({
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
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Pressable(
        radius: 9,
        onTap: onTap,
        child: Container(
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? c.paper : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.type.meta.copyWith(
              color: selected ? c.text : c.text2,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.bangla,
    required this.iconStyle,
    required this.spentMinor,
    required this.limitMinor,
    required this.base,
    required this.fmt,
  });

  final Category category;
  final bool bangla;
  final CategoryIconStyle iconStyle;
  final int spentMinor;
  final int limitMinor;
  final Currency base;
  final AmountFormat fmt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final tone = categoryTone(category.colorKey);
    final hasLimit = limitMinor > 0;
    final ratio = hasLimit ? (spentMinor / limitMinor).clamp(0.0, 1.0) : 0.0;
    final over = hasLimit && spentMinor > limitMinor;
    final barColor = over ? c.expense : (ratio > 0.85 ? c.upcoming : tone.tone);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.line)),
      ),
      child: Row(
        children: [
          TintedTile(
            icon: categoryAppIcon(category.iconKey).data,
            tone: tone.tone,
            onTone: tone.onTone,
            fg: tone.fg(c.brightness),
            style: iconStyle == CategoryIconStyle.classic
                ? IconStyle.classic
                : IconStyle.simple,
            size: 40,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name(bangla: bangla),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.type.section.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 5),
                Container(
                  height: 5,
                  decoration: BoxDecoration(
                    color: c.card,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: ratio,
                    child: Container(
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                fmt.format(Money(spentMinor, base)),
                style: context.type.section.copyWith(
                  fontSize: 14,
                  color: over ? c.expense : c.text,
                ),
              ),
              Text(
                hasLimit
                    ? l10n.budgetOfShort(fmt.format(Money(limitMinor, base)))
                    : l10n.categoriesNoBudget,
                style: context.type.label,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NewCategoryDialog extends StatefulWidget {
  const _NewCategoryDialog({required this.initialKind, required this.id});

  final CategoryKind initialKind;
  final String id;

  @override
  State<_NewCategoryDialog> createState() => _NewCategoryDialogState();
}

class _NewCategoryDialogState extends State<_NewCategoryDialog> {
  final _nameEnCtrl = TextEditingController();
  final _nameBnCtrl = TextEditingController();
  late CategoryKind _kind = widget.initialKind;
  String _colorKey = 'mint';
  String _iconKey = 'tag';
  String? _error;

  @override
  void dispose() {
    _nameEnCtrl.dispose();
    _nameBnCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.categoriesNewTitle, style: context.type.title),
            const SizedBox(height: 12),
            TextField(
              controller: _nameEnCtrl,
              autofocus: true,
              decoration: InputDecoration(labelText: l10n.categoriesNameEn),
              onChanged: (_) => setState(() => _error = null),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _nameBnCtrl,
              decoration: InputDecoration(labelText: l10n.categoriesNameBn),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: Text(l10n.kindExpense),
                  selected: _kind == CategoryKind.expense,
                  onSelected: (_) =>
                      setState(() => _kind = CategoryKind.expense),
                ),
                ChoiceChip(
                  label: Text(l10n.kindIncome),
                  selected: _kind == CategoryKind.income,
                  onSelected: (_) =>
                      setState(() => _kind = CategoryKind.income),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final ck in [
                  'mint',
                  'indigo',
                  'amber',
                  'coral',
                  'pink',
                  'violet',
                  'blue',
                  'green',
                ])
                  GestureDetector(
                    onTap: () => setState(() => _colorKey = ck),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: categoryTone(ck).tone,
                        shape: BoxShape.circle,
                        border: _colorKey == ck
                            ? Border.all(color: context.colors.text, width: 2.5)
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final ik in [
                  'cart',
                  'restaurant',
                  'bus',
                  'bolt',
                  'home',
                  'bag',
                  'heart',
                  'school',
                  'gift',
                  'wallet',
                ])
                  ChoiceChip(
                    label: AppIconView(
                      categoryAppIcon(ik),
                      size: 16,
                      color: context.colors.text,
                    ),
                    selected: _iconKey == ik,
                    onSelected: (_) => setState(() => _iconKey = ik),
                  ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: context.type.meta.copyWith(
                  color: context.colors.expense,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.cancelAction),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () {
                    final en = _nameEnCtrl.text.trim();
                    if (en.isEmpty) {
                      setState(() => _error = l10n.categoriesErrorName);
                      return;
                    }
                    final bn = _nameBnCtrl.text.trim();
                    Navigator.of(context).pop(
                      Category(
                        id: widget.id,
                        nameEn: en,
                        nameBn: bn.isEmpty ? en : bn,
                        kind: _kind,
                        iconKey: _iconKey,
                        colorKey: _colorKey,
                      ),
                    );
                  },
                  child: Text(l10n.save),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
