import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/clock.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/core/result.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/category_palette.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/account_chip.dart';
import 'package:pocket_flow/design/widgets/app_sheet.dart';
import 'package:pocket_flow/design/widgets/category_grid_sheet.dart';
import 'package:pocket_flow/design/widgets/circle_icon_button.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/accounts/presentation/account_providers.dart';
import 'package:pocket_flow/features/categories/domain/category.dart';
import 'package:pocket_flow/features/categories/presentation/category_providers.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/features/transactions/presentation/entry_sheet.dart';
import 'package:pocket_flow/features/transactions/presentation/transaction_providers.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Edit and delete screen for an existing [Transaction] (`/transactions/:id`).
class TransactionDetailScreen extends ConsumerStatefulWidget {
  const TransactionDetailScreen({
    super.key,
    required this.transactionId,
    this.initialTransaction,
  });

  final String transactionId;
  final Transaction? initialTransaction;

  @override
  ConsumerState<TransactionDetailScreen> createState() =>
      _TransactionDetailScreenState();
}

class _TransactionDetailScreenState
    extends ConsumerState<TransactionDetailScreen> {
  final _title = TextEditingController();
  final _note = TextEditingController();
  Transaction? _tx;
  bool _hydrated = false;
  late TransactionKind _kind;
  late String _amountPlain;
  late String _currencyCode;
  String? _accountId;
  String? _toAccountId;
  String? _categoryId;
  late DateTime _occurredAt;
  FailureCode? _error;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialTransaction;
    if (initial != null) {
      _hydrate(initial);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  void _hydrate(Transaction tx) {
    _tx = tx;
    _hydrated = true;
    _kind = tx.kind;
    _currencyCode = tx.currencyCode;
    _amountPlain = _plainAmount(tx.amount);
    _accountId = tx.accountId;
    _toAccountId = tx.toAccountId;
    _categoryId = tx.categoryId;
    _occurredAt = tx.occurredAt;
    _title.text = tx.title;
    _note.text = tx.note;
  }

  String _plainAmount(Money m) {
    final abs = m.minor.abs();
    final whole = abs ~/ m.currency.factor;
    final frac = abs % m.currency.factor;
    if (frac == 0) return '$whole';
    final trimmed = frac
        .toString()
        .padLeft(m.currency.minorDigits, '0')
        .replaceFirst(RegExp(r'0+$'), '');
    return '$whole.$trimmed';
  }

  Future<void> _editAmount() async {
    final result = await showEntrySheet(
      context,
      kind: _kind,
      initialAmount: _amountPlain,
      accountId: _accountId,
    );
    if (result == null || !mounted) return;
    setState(() {
      if (result.kind != _kind) _categoryId = null;
      _kind = result.kind;
      _amountPlain = result.amountPlain;
      _accountId = result.accountId ?? _accountId;
      _error = null;
    });
  }

  Future<void> _pickKind() async {
    final l10n = AppLocalizations.of(context);
    final picked = await showAppSheet<TransactionKind>(
      context: context,
      builder: (ctx) {
        final c = ctx.colors;
        final items = [
          (TransactionKind.expense, l10n.kindExpense, c.expense, c.onExpense),
          (TransactionKind.income, l10n.kindIncome, c.income, c.onIncome),
          (
            TransactionKind.transfer,
            l10n.kindTransfer,
            c.transfer,
            c.onTransfer,
          ),
        ];
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (kind, label, bg, fg) in items) ...[
                Pressable(
                  radius: 16,
                  onTap: () => Navigator.of(ctx).pop(kind),
                  child: Container(
                    height: 52,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: kind == _kind ? bg : c.card,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            label,
                            style: ctx.type.section.copyWith(
                              color: kind == _kind ? fg : c.text,
                            ),
                          ),
                        ),
                        if (kind == _kind)
                          AppIconView(
                            AppIcon.check,
                            size: AppIconSize.control,
                            color: fg,
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.s8),
              ],
            ],
          ),
        );
      },
    );
    if (picked == null || !mounted || picked == _kind) return;
    setState(() {
      _kind = picked;
      _categoryId = null;
      _error = null;
    });
  }

  Future<void> _pickCategory(bool bangla) async {
    final kind = _kind == TransactionKind.income
        ? CategoryKind.income
        : CategoryKind.expense;
    final categories = (ref.read(categoriesProvider).value ?? [])
        .where((k) => k.kind == kind)
        .toList();
    final id = await showCategoryGridSheet(
      context,
      title: AppLocalizations.of(context).chooseCategory,
      items: [
        for (final k in categories)
          CategoryGridItem(
            id: k.id,
            label: k.name(bangla: bangla),
            icon: categoryAppIcon(k.iconKey),
            fill: categoryTone(k.colorKey).tone,
            onFill: categoryTone(k.colorKey).onTone,
          ),
      ],
      selectedId: _categoryId,
    );
    if (id != null && mounted) setState(() => _categoryId = id);
  }

  Future<void> _pickDate() async {
    final now = ref.read(clockProvider).now();
    final date = await showDatePicker(
      context: context,
      initialDate: _occurredAt,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_occurredAt),
    );
    if (time == null || !mounted) return;
    setState(() {
      _occurredAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _save() async {
    final tx = _tx;
    if (tx == null) return;
    final accounts = ref.read(accountsProvider).value ?? const <Account>[];
    final accountMap = {for (final a in accounts) a.id: a};
    final accountId = _accountId;
    final selectedAccount = accountId == null ? null : accountMap[accountId];
    final currency =
        selectedAccount?.currency ?? Currency.byCode(_currencyCode);

    Money? parsed;
    try {
      parsed = Money.parse(_amountPlain, currency);
    } on FormatException {
      parsed = null;
    }
    if (parsed == null || !parsed.isPositive || accountId == null) {
      setState(() => _error = FailureCode.invalidAmount);
      return;
    }
    final isTransfer = _kind == TransactionKind.transfer;
    if (isTransfer) {
      final to = _toAccountId;
      if (to == null || to.isEmpty) {
        setState(() => _error = FailureCode.missingDestination);
        return;
      }
      if (to == accountId) {
        setState(() => _error = FailureCode.sameAccountTransfer);
        return;
      }
      final toAccount = accountMap[to];
      if (toAccount != null && toAccount.currencyCode != currency.code) {
        setState(() => _error = FailureCode.currencyMismatch);
        return;
      }
    }

    final updated = tx.copyWith(
      kind: _kind,
      amountMinor: parsed.minor,
      currencyCode: currency.code,
      accountId: accountId,
      toAccountId: isTransfer ? _toAccountId : null,
      categoryId: isTransfer ? null : _categoryId,
      title: _title.text.trim(),
      note: _note.text.trim(),
      occurredAt: _occurredAt,
    );
    await ref.read(transactionRepositoryProvider).update(updated);
    if (mounted) context.pop();
  }

  Future<void> _confirmDelete() async {
    final tx = _tx;
    if (tx == null) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppDialog<bool>(
      context: context,
      builder: (ctx) {
        final c = ctx.colors;
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.confirmDeleteTitle,
                style: ctx.type.title.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpace.s8),
              Text(l10n.confirmDeleteBody, style: ctx.type.meta),
              const SizedBox(height: AppSpace.s20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(false),
                    child: Text(l10n.cancelAction),
                  ),
                  const SizedBox(width: AppSpace.s8),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: c.expense,
                      foregroundColor: c.onExpense,
                    ),
                    onPressed: () => Navigator.of(ctx).pop(true),
                    child: Text(l10n.deleteAction),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
    if (confirmed != true || !mounted) return;
    await ref.read(transactionRepositoryProvider).delete(tx.id);
    if (mounted) context.pop();
  }

  String _message(AppLocalizations l10n, FailureCode code) => switch (code) {
    FailureCode.invalidAmount => l10n.errorInvalidAmount,
    FailureCode.sameAccountTransfer => l10n.errorSameAccount,
    FailureCode.missingDestination => l10n.errorMissingDestination,
    FailureCode.currencyMismatch => l10n.errorCurrencyMismatch,
    FailureCode.missingName => l10n.errorMissingName,
  };

  Color _kindFill(AppColors c) => switch (_kind) {
    TransactionKind.expense => c.expense,
    TransactionKind.income => c.income,
    TransactionKind.transfer => c.transfer,
  };

  Color _kindOn(AppColors c) => switch (_kind) {
    TransactionKind.expense => c.onExpense,
    TransactionKind.income => c.onIncome,
    TransactionKind.transfer => c.onTransfer,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);

    if (!_hydrated) {
      final loaded = ref.watch(transactionByIdProvider(widget.transactionId));
      return loaded.when(
        loading: () => Scaffold(
          backgroundColor: c.paper,
          body: const Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => Scaffold(
          backgroundColor: c.paper,
          body: Center(child: Text('$e')),
        ),
        data: (tx) {
          if (tx == null) {
            return Scaffold(
              backgroundColor: c.paper,
              body: SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: CircleIconButton(
                          icon: AppIcon.back,
                          label: l10n.backAction,
                          onTap: () => context.pop(),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          l10n.transactionNotFound,
                          style: context.type.meta,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          _hydrate(tx);
          return _buildForm(context);
        },
      );
    }

    return _buildForm(context);
  }

  Widget _buildForm(BuildContext context) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final fmt = ref.watch(amountFormatProvider);
    final bangla = fmt.bangla;
    final accounts = (ref.watch(accountsProvider).value ?? [])
        .where((a) => !a.archived || a.id == _accountId || a.id == _toAccountId)
        .toList();
    final isTransfer = _kind == TransactionKind.transfer;
    final catKind = _kind == TransactionKind.income
        ? CategoryKind.income
        : CategoryKind.expense;
    final categories = (ref.watch(categoriesProvider).value ?? []).where(
      (k) => k.kind == catKind,
    );
    Category? category;
    for (final k in categories) {
      if (k.id == _categoryId) category = k;
    }
    final tone = category == null ? null : categoryTone(category.colorKey);

    final selectedAccount = accounts
        .where((a) => a.id == _accountId)
        .firstOrNull;
    final currency =
        selectedAccount?.currency ?? Currency.byCode(_currencyCode);
    final amount = Money.parse(_amountPlain, currency);
    final amountLabel = AmountFormat(
      style: fmt.style,
      minor: MinorDisplay.always,
      bangla: fmt.bangla,
      symbol: false,
    ).format(amount);
    final dot = amountLabel.lastIndexOf('.');
    final whole = dot < 0 ? amountLabel : amountLabel.substring(0, dot);
    final frac = dot < 0 ? '' : amountLabel.substring(dot);

    final now = ref.watch(clockProvider).now();
    final locale = Localizations.localeOf(context).toString();
    final time = DateFormat('h:mm a', locale).format(_occurredAt);
    final sameDay = _occurredAt.startOfDay == now.startOfDay;
    final dateText = sameDay
        ? l10n.todayAt(time)
        : l10n.dayAt(DateFormat('d MMM', locale).format(_occurredAt), time);

    final kindLabel = switch (_kind) {
      TransactionKind.expense => l10n.kindExpense,
      TransactionKind.income => l10n.kindIncome,
      TransactionKind.transfer => l10n.kindTransfer,
    };

    return Scaffold(
      backgroundColor: c.paper,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CircleIconButton(
                        icon: AppIcon.back,
                        label: l10n.closeAction,
                        onTap: () => context.pop(),
                      ),
                      Semantics(
                        button: true,
                        label: kindLabel,
                        excludeSemantics: true,
                        child: Pressable(
                          radius: 22,
                          effectColor: _kindOn(c),
                          onTap: _pickKind,
                          child: Container(
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: _kindFill(c),
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  kindLabel,
                                  style: context.type.section.copyWith(
                                    fontSize: 14,
                                    color: _kindOn(c),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                AppIconView(
                                  AppIcon.chevronDown,
                                  size: 16,
                                  color: _kindOn(c),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      CircleIconButton(
                        icon: AppIcon.trash,
                        label: l10n.deleteAction,
                        onTap: _confirmDelete,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(l10n.fieldTitle, style: context.type.label),
                  TextField(
                    controller: _title,
                    style: context.type.title.copyWith(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 4),
                    ),
                  ),
                  if (!isTransfer) ...[
                    const SizedBox(height: 14),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Semantics(
                        button: true,
                        label: l10n.detailsCategory(
                          category?.name(bangla: bangla) ?? l10n.noCategory,
                        ),
                        excludeSemantics: true,
                        child: Pressable(
                          radius: 24,
                          onTap: () => _pickCategory(bangla),
                          child: Container(
                            height: 48,
                            padding: const EdgeInsetsDirectional.only(
                              start: 12,
                              end: 14,
                            ),
                            decoration: BoxDecoration(
                              color: tone?.tone ?? c.card,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AppIconView(
                                  category == null
                                      ? AppIcon.grid
                                      : categoryAppIcon(category.iconKey),
                                  size: AppIconSize.control,
                                  color: tone?.onTone ?? c.text,
                                ),
                                const SizedBox(width: AppSpace.s8),
                                Text(
                                  category?.name(bangla: bangla) ??
                                      l10n.noCategory,
                                  style: context.type.section.copyWith(
                                    color: tone?.onTone ?? c.text,
                                  ),
                                ),
                                const SizedBox(width: AppSpace.s8),
                                AppIconView(
                                  AppIcon.chevronRight,
                                  size: AppIconSize.tile,
                                  color: tone?.onTone ?? c.text,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            AppIconView(
                              AppIcon.menu,
                              size: AppIconSize.tile,
                              color: c.text,
                            ),
                            const SizedBox(width: AppSpace.s8),
                            Text(
                              l10n.detailsDescription,
                              style: context.type.section.copyWith(
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpace.s8),
                        TextField(
                          controller: _note,
                          minLines: 2,
                          maxLines: 4,
                          style: context.type.meta.copyWith(fontSize: 14),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Semantics(
                      button: true,
                      label: dateText,
                      excludeSemantics: true,
                      child: Pressable(
                        radius: 22,
                        onTap: _pickDate,
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: c.card,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AppIconView(
                                AppIcon.calendar,
                                size: 16,
                                color: c.text,
                              ),
                              const SizedBox(width: AppSpace.s8),
                              Text(
                                bangla ? toBanglaDigits(dateText) : dateText,
                                style: context.type.section.copyWith(
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    l10n.fieldAccount,
                    style: context.type.section.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: AppSpace.s8,
                    runSpacing: AppSpace.s8,
                    children: [
                      for (final a in accounts)
                        AccountChip(
                          label: a.name,
                          icon: accountAppIcon(a),
                          selected: _accountId == a.id,
                          onTap: () => setState(() => _accountId = a.id),
                        ),
                    ],
                  ),
                  if (isTransfer) ...[
                    const SizedBox(height: 18),
                    Text(
                      l10n.fieldToAccount,
                      style: context.type.section.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: AppSpace.s8,
                      runSpacing: AppSpace.s8,
                      children: [
                        for (final a in accounts)
                          AccountChip(
                            label: a.name,
                            icon: accountAppIcon(a),
                            selected: _toAccountId == a.id,
                            onTap: () => setState(() => _toAccountId = a.id),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  Semantics(
                    button: true,
                    label: l10n.detailsAmountTap(
                      AmountFormat(
                        style: fmt.style,
                        minor: MinorDisplay.always,
                        bangla: fmt.bangla,
                      ).format(amount),
                    ),
                    excludeSemantics: true,
                    child: Pressable(
                      radius: 16,
                      onTap: _editAmount,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Text(
                                currency.symbol,
                                style: context.type.section.copyWith(
                                  fontSize: 24,
                                  color: c.text2,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              whole,
                              style: context.type.amountL.copyWith(
                                fontSize: 48,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                frac,
                                style: context.type.section.copyWith(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        _message(l10n, _error!),
                        textAlign: TextAlign.center,
                        style: context.type.meta.copyWith(color: c.expense),
                      ),
                    ),
                ],
              ),
            ),
            Container(
              height: 88,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: c.paper,
                border: Border(top: BorderSide(color: c.line)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Semantics(
                    button: true,
                    label: l10n.save,
                    excludeSemantics: true,
                    child: Pressable(
                      radius: 26,
                      onTap: _save,
                      child: Container(
                        height: 52,
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        decoration: BoxDecoration(
                          color: c.primary,
                          borderRadius: BorderRadius.circular(26),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppIconView(
                              AppIcon.check,
                              size: AppIconSize.control,
                              color: c.onPrimary,
                            ),
                            const SizedBox(width: AppSpace.s8),
                            Text(
                              l10n.save,
                              style: context.type.section.copyWith(
                                color: c.onPrimary,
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
          ],
        ),
      ),
    );
  }
}
