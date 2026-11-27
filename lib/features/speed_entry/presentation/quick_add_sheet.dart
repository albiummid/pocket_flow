import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/result.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/category_palette.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/app_sheet.dart';
import 'package:pocket_flow/design/widgets/category_grid_sheet.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/accounts/presentation/account_providers.dart';
import 'package:pocket_flow/features/categories/domain/category.dart';
import 'package:pocket_flow/features/categories/presentation/category_providers.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/speed_entry/domain/quick_add_parser.dart';
import 'package:pocket_flow/features/transactions/domain/add_transaction.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Opens the quick-add modal sheet (`QuickAdd.dc.html`) over the current screen.
Future<void> showQuickAddSheet(BuildContext context) {
  return showAppSheet<void>(
    context: context,
    builder: (_) => const QuickAddSheet(),
  );
}

class QuickAddSheet extends ConsumerStatefulWidget {
  const QuickAddSheet({super.key});

  @override
  ConsumerState<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends ConsumerState<QuickAddSheet> {
  final _controller = TextEditingController();
  TransactionKind? _kindOverride;
  String? _accountIdOverride;
  String? _categoryIdOverride;
  bool _saving = false;
  bool _showError = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<AccountAlias> _buildAliases(List<Account> accounts) {
    return [
      for (final a in accounts)
        AccountAlias(
          accountId: a.id,
          names: [
            a.name.toLowerCase(),
            if (a.name.toLowerCase().contains('dutch')) ...[
              'dbbl',
              'dutch bangla',
            ],
            if (a.name.toLowerCase().contains('bkash')) 'বিকাশ',
            if (a.name.toLowerCase().contains('nagad')) 'নগদ',
            if (a.name.toLowerCase().contains('cash')) 'নগদ টাকা',
          ],
        ),
    ];
  }

  String? _guessCategoryId(
    String title,
    TransactionKind kind,
    List<Category> categories,
  ) {
    final lower = title.toLowerCase();
    String? candidate;
    if (kind == TransactionKind.income) {
      if (lower.contains('salary') || lower.contains('বেতন')) {
        candidate = 'cat_salary';
      }
    } else {
      if (lower.contains('bazar') ||
          lower.contains('grocer') ||
          lower.contains('বাজার') ||
          lower.contains('rice') ||
          lower.contains('চাল')) {
        candidate = 'cat_groceries';
      } else if (lower.contains('tea') ||
          lower.contains('চা') ||
          lower.contains('lunch') ||
          lower.contains('coffee') ||
          lower.contains('dinner')) {
        candidate = 'cat_eating_out';
      } else if (lower.contains('desco') ||
          lower.contains('bill') ||
          lower.contains('gas') ||
          lower.contains('internet')) {
        candidate = 'cat_bills';
      } else if (lower.contains('bus') ||
          lower.contains('uber') ||
          lower.contains('cng') ||
          lower.contains('rickshaw')) {
        candidate = 'cat_transport';
      } else if (lower.contains('rent') || lower.contains('ভাড়া')) {
        candidate = 'cat_rent';
      }
    }
    if (candidate == null) return null;
    final expectedKind = kind == TransactionKind.income
        ? CategoryKind.income
        : CategoryKind.expense;
    for (final c in categories) {
      if (c.id == candidate && c.kind == expectedKind) {
        return c.id;
      }
    }
    return null;
  }

  Future<void> _pickCategory(
    TransactionKind kind,
    List<Category> categories,
    String? currentId,
    bool bangla,
  ) async {
    final catKind = kind == TransactionKind.income
        ? CategoryKind.income
        : CategoryKind.expense;
    final matching = categories.where((c) => c.kind == catKind).toList();
    if (matching.isEmpty) return;
    final picked = await showCategoryGridSheet(
      context,
      title: AppLocalizations.of(context).chooseCategory,
      items: [
        for (final k in matching)
          CategoryGridItem(
            id: k.id,
            label: k.name(bangla: bangla),
            icon: categoryAppIcon(k.iconKey),
            fill: categoryTone(k.colorKey).tone,
            onFill: categoryTone(k.colorKey).onTone,
          ),
      ],
      selectedId: currentId,
    );
    if (picked != null && mounted) {
      setState(() => _categoryIdOverride = picked);
    }
  }

  Future<void> _pickAccount(List<Account> accounts, String? currentId) async {
    if (accounts.isEmpty) return;
    final chosen = await showAppSheet<String>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppLocalizations.of(ctx).payFrom,
              style: ctx.type.title.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            for (final a in accounts)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Pressable(
                  radius: 14,
                  onTap: () => Navigator.of(ctx).pop(a.id),
                  child: Container(
                    height: 52,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: a.id == currentId
                          ? ctx.colors.accentSoft
                          : ctx.colors.card,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        AppIconView(
                          accountAppIcon(a),
                          size: AppIconSize.control,
                          color: ctx.colors.text,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            a.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ctx.type.section.copyWith(fontSize: 15),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    if (chosen != null && mounted) {
      setState(() => _accountIdOverride = chosen);
    }
  }

  Future<void> _save(
    QuickAddResult parsed,
    TransactionKind effectiveKind,
    Account? effectiveAccount,
    String? effectiveCategoryId,
  ) async {
    if (_saving) return;
    final amount = parsed.amount;
    if (amount == null || !amount.isPositive || effectiveAccount == null) {
      setState(() => _showError = true);
      return;
    }

    setState(() {
      _saving = true;
      _showError = false;
    });

    final result = await ref.read(addTransactionProvider)(
      AddTransactionInput(
        kind: effectiveKind,
        amount: amount,
        accountId: effectiveAccount.id,
        categoryId: effectiveCategoryId,
        title: parsed.title,
        source: TransactionSource.quickAdd,
      ),
    );

    if (!mounted) return;
    setState(() => _saving = false);

    if (result is Ok) {
      Navigator.of(context).pop();
    } else {
      setState(() => _showError = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final base = ref.watch(baseCurrencyProvider);
    final fmt = ref.watch(amountFormatProvider);
    final bangla = fmt.bangla;
    final now = ref.watch(clockProvider).now();
    final locale = Localizations.localeOf(context).toString();

    final accounts = (ref.watch(accountsProvider).value ?? const <Account>[])
        .where((a) => !a.archived && a.type.isSpendable)
        .toList();
    final categories =
        ref.watch(categoriesProvider).value ?? const <Category>[];

    final parsed = QuickAddParser(currency: base)
        .parse(_controller.text, accounts: _buildAliases(accounts));

    final effectiveKind = _kindOverride ?? parsed.kind;
    final targetAccountId = _accountIdOverride ?? parsed.accountId;
    Account? effectiveAccount;
    for (final a in accounts) {
      if (a.id == targetAccountId) {
        effectiveAccount = a;
        break;
      }
    }
    effectiveAccount ??= accounts.isNotEmpty ? accounts.first : null;

    final targetCategoryId =
        _categoryIdOverride ??
        _guessCategoryId(parsed.title, effectiveKind, categories);
    Category? effectiveCategory;
    for (final k in categories) {
      if (k.id == targetCategoryId) {
        effectiveCategory = k;
        break;
      }
    }

    final timeStr = DateFormat('h:mm a', locale).format(now);
    final whenLabel =
        '${l10n.quickAddNow}, ${bangla ? toBanglaDigits(timeStr) : timeStr}';

    final isIncome = effectiveKind == TransactionKind.income;
    final kindBg = isIncome ? c.income : c.expense;
    final kindFg = isIncome ? c.onIncome : c.onExpense;
    final kindLabel = isIncome ? l10n.kindIncome : l10n.kindExpense;
    final amountText = parsed.amount != null ? fmt.format(parsed.amount!) : '—';

    final catTone = effectiveCategory != null
        ? categoryTone(effectiveCategory.colorKey)
        : null;
    final forLabel = effectiveCategory != null
        ? effectiveCategory.name(bangla: bangla)
        : (parsed.title.isNotEmpty ? parsed.title : l10n.noCategory);

    final examples = <(String, String)>[
      ('salary 85000 dbbl', l10n.kindIncome),
      ('bazar 1240 bkash', l10n.kindExpense),
      ('চা ২০', l10n.quickAddBanglaWorks),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Semantics(
        label: l10n.quickAddLabel,
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 54,
              padding: const EdgeInsets.only(left: 14, right: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.primary, width: 2),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      autofocus: true,
                      textInputAction: TextInputAction.done,
                      style: context.type.section.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: l10n.quickAddHint,
                        hintStyle: context.type.section.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.w500,
                          color: c.text2.withValues(alpha: 0.6),
                        ),
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: (_) => setState(() => _showError = false),
                      onSubmitted: (_) => _save(
                        parsed,
                        effectiveKind,
                        effectiveAccount,
                        effectiveCategory?.id,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Semantics(
                    button: true,
                    label: l10n.save,
                    excludeSemantics: true,
                    child: Pressable(
                      radius: 10,
                      effectColor: c.onPrimary,
                      onTap: _saving
                          ? null
                          : () => _save(
                              parsed,
                              effectiveKind,
                              effectiveAccount,
                              effectiveCategory?.id,
                            ),
                      child: SizedBox(
                        width: kMinTapTarget,
                        height: kMinTapTarget,
                        child: Center(
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: c.primary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: AppIconView(
                                AppIcon.check,
                                size: 18,
                                color: c.onPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_showError) ...[
              const SizedBox(height: 8),
              Text(
                l10n.errorInvalidAmount,
                style: context.type.meta.copyWith(color: c.expense),
              ),
            ],
            const SizedBox(height: 14),
            Text(
              l10n.quickAddWillSaveAs,
              style: context.type.meta.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _ParsedChip(
                  keyLabel: kindLabel,
                  valueLabel: amountText,
                  bg: kindBg,
                  fg: kindFg,
                  onTap: () => setState(() {
                    _kindOverride = isIncome
                        ? TransactionKind.expense
                        : TransactionKind.income;
                    _categoryIdOverride = null;
                  }),
                ),
                _ParsedChip(
                  keyLabel: l10n.quickAddFor,
                  valueLabel: forLabel,
                  bg: catTone?.tone ?? c.card,
                  fg: catTone?.onTone ?? c.text,
                  onTap: () => _pickCategory(
                    effectiveKind,
                    categories,
                    effectiveCategory?.id,
                    bangla,
                  ),
                ),
                _ParsedChip(
                  keyLabel: l10n.quickAddFrom,
                  valueLabel: effectiveAccount?.name ?? '—',
                  bg: c.card,
                  fg: c.text,
                  onTap: () => _pickAccount(accounts, effectiveAccount?.id),
                ),
                _ParsedChip(
                  keyLabel: l10n.quickAddWhen,
                  valueLabel: whenLabel,
                  bg: c.card,
                  fg: c.text,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l10n.quickAddTapHint,
              style: context.type.label.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: c.line)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.quickAddExamplesHeader,
                    style: context.type.meta.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  for (final (text, hint) in examples)
                    Semantics(
                      button: true,
                      label: '$text, $hint',
                      excludeSemantics: true,
                      child: Pressable(
                        radius: 8,
                        onTap: () => setState(() {
                          _controller.text = text;
                          _controller.selection = TextSelection.collapsed(
                            offset: text.length,
                          );
                          _kindOverride = null;
                          _accountIdOverride = null;
                          _categoryIdOverride = null;
                          _showError = false;
                        }),
                        child: Container(
                          constraints: const BoxConstraints(
                            minHeight: kMinTapTarget,
                          ),
                          decoration: BoxDecoration(
                            border: Border(bottom: BorderSide(color: c.line)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  text,
                                  style: context.type.section.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                hint,
                                style: context.type.label.copyWith(
                                  color: c.primaryText,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Semantics(
                  button: true,
                  label: l10n.quickAddOpenFullEntry,
                  excludeSemantics: true,
                  child: Pressable(
                    radius: 10,
                    onTap: () {
                      final router = GoRouter.of(context);
                      Navigator.of(context).pop();
                      router.push('/add?kind=${effectiveKind.name}');
                    },
                    child: Container(
                      constraints: const BoxConstraints(
                        minHeight: kMinTapTarget,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: c.card,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppIconView(
                            AppIcon.calculator,
                            size: AppIconSize.tile,
                            color: c.text,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              l10n.quickAddOpenFullEntry,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.type.meta.copyWith(
                                color: c.text,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Semantics(
                  button: true,
                  label: l10n.notepadTitle,
                  excludeSemantics: true,
                  child: Pressable(
                    radius: 10,
                    onTap: () {
                      final router = GoRouter.of(context);
                      Navigator.of(context).pop();
                      router.push('/notepad');
                    },
                    child: Container(
                      constraints: const BoxConstraints(
                        minHeight: kMinTapTarget,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: c.accentSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppIconView(
                            AppIcon.receipt,
                            size: AppIconSize.tile,
                            color: c.accentText,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              l10n.notepadTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.type.meta.copyWith(
                                color: c.accentText,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ParsedChip extends StatelessWidget {
  const _ParsedChip({
    required this.keyLabel,
    required this.valueLabel,
    required this.bg,
    required this.fg,
    this.onTap,
  });

  final String keyLabel;
  final String valueLabel;
  final Color bg;
  final Color fg;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: '$keyLabel $valueLabel',
      excludeSemantics: true,
      child: Pressable(
        radius: 10,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: kMinTapTarget),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                keyLabel,
                style: context.type.label.copyWith(
                  color: fg.withValues(alpha: 0.8),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  valueLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.type.section.copyWith(
                    fontSize: 14,
                    color: fg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
