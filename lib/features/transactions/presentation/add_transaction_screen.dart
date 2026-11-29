import 'dart:async';
import 'dart:ui' show ImageFilter;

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
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/accounts/presentation/account_providers.dart';
import 'package:pocket_flow/features/categories/domain/category.dart';
import 'package:pocket_flow/features/categories/presentation/category_providers.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/transactions/domain/add_transaction.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/features/transactions/presentation/entry_sheet.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// The add flow: the keypad sheet first, then the details screen (v2 "Entry"
/// and "Transaction details" artboards). Closing the keypad before any amount
/// is entered leaves the flow; tapping the amount on the details screen
/// returns to the keypad.
class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({
    super.key,
    this.initialKind = TransactionKind.expense,
    this.initialAccountId,
  });

  final TransactionKind initialKind;
  final String? initialAccountId;

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  late TransactionKind _kind = widget.initialKind;
  final _title = TextEditingController();
  final _note = TextEditingController();
  String? _amountPlain;
  late String? _accountId = widget.initialAccountId;
  String? _toAccountId;
  String? _categoryId;
  DateTime? _occurredAt;
  FailureCode? _error;
  final _backdrop = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _openEntry());
  }

  @override
  void dispose() {
    _backdrop.dispose();
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _openEntry() async {
    final result = await showEntrySheet(
      context,
      kind: _kind,
      initialAmount: _amountPlain ?? '',
      accountId: _accountId,
      progress: _backdrop,
    );
    if (!mounted) return;
    if (result == null) {
      if (_amountPlain == null) {
        // Let the sheet finish sliding out (the blur fades with it) so
        // leaving feels like a plain sheet dismissal, then drop this page.
        await _waitForBackdropToClear();
        if (mounted) context.pop();
      }
      return;
    }
    setState(() {
      if (result.kind != _kind) _categoryId = null;
      _kind = result.kind;
      _amountPlain = result.amountPlain;
      _accountId = result.accountId;
      _error = null;
    });
  }

  Future<void> _waitForBackdropToClear() {
    if (_backdrop.value <= 0.01) return Future.value();
    final done = Completer<void>();
    void check() {
      if (_backdrop.value <= 0.01 && !done.isCompleted) done.complete();
    }

    _backdrop.addListener(check);
    return done.future
        .timeout(const Duration(milliseconds: 500), onTimeout: () {})
        .whenComplete(() => _backdrop.removeListener(check));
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
    final current = _occurredAt ?? now;
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (time == null || !mounted) return;
    setState(
      () => _occurredAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
    );
  }

  Future<void> _save() async {
    final base = ref.read(baseCurrencyProvider);
    final accountId = _accountId;
    Money? amount;
    try {
      final plain = _amountPlain;
      amount = plain == null ? null : Money.parse(plain, base);
    } on FormatException {
      amount = null;
    }
    if (amount == null || accountId == null) {
      setState(() => _error = FailureCode.invalidAmount);
      return;
    }
    final result = await ref.read(addTransactionProvider)(
      AddTransactionInput(
        kind: _kind,
        amount: amount,
        accountId: accountId,
        toAccountId: _toAccountId,
        categoryId: _categoryId,
        title: _title.text,
        note: _note.text,
        occurredAt: _occurredAt,
      ),
    );
    if (!mounted) return;
    switch (result) {
      case Ok():
        context.pop();
      case Err(:final failure):
        setState(() => _error = failure.code);
    }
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

  Future<void> _pickKind() async {
    final l10n = AppLocalizations.of(context);
    final options = [
      (TransactionKind.expense, l10n.kindExpense, context.colors.expense),
      (TransactionKind.income, l10n.kindIncome, context.colors.income),
      (TransactionKind.transfer, l10n.kindTransfer, context.colors.transfer),
    ];
    final picked = await showAppSheet<TransactionKind>(
      context: context,
      builder: (ctx) => IvySheetBody(
        title: l10n.addAction,
        closeLabel: l10n.closeAction,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (k, label, dot) in options)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.s8),
                child: Pressable(
                  radius: AppRadius.card,
                  onTap: () => Navigator.of(ctx).pop(k),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: _kind == k
                          ? ctx.colors.accentSoft
                          : ctx.colors.card,
                      borderRadius: BorderRadius.circular(AppRadius.card),
                      border: Border.all(
                        color: _kind == k
                            ? ctx.colors.primary
                            : ctx.colors.line,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: dot,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            label,
                            style: ctx.type.section.copyWith(fontSize: 15),
                          ),
                        ),
                        if (_kind == k)
                          AppIconView(
                            AppIcon.check,
                            size: AppIconSize.control,
                            color: ctx.colors.primaryText,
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
    if (picked != null && picked != _kind && mounted) {
      setState(() {
        _kind = picked;
        _categoryId = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Until the keypad returns an amount the route stays see-through, so the
    // screen underneath shows behind the sheet like the artboard.
    if (_amountPlain == null) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: ValueListenableBuilder<double>(
          valueListenable: _backdrop,
          builder: (_, t, _) => t <= 0
              ? const SizedBox.expand()
              : BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 4 * t, sigmaY: 4 * t),
                  child: const SizedBox.expand(),
                ),
        ),
      );
    }
    final l10n = AppLocalizations.of(context);
    final fmt = ref.watch(amountFormatProvider);
    final base = ref.watch(baseCurrencyProvider);
    final bangla = fmt.bangla;
    final accounts = (ref.watch(accountsProvider).value ?? [])
        .where((a) => !a.archived)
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

    final amount = Money.parse(_amountPlain!, base);
    final amountLabel = AmountFormat(
      style: fmt.style,
      minor: MinorDisplay.always,
      bangla: fmt.bangla,
      symbol: false,
    ).format(amount);
    final dot = amountLabel.lastIndexOf(bangla ? '.' : '.');
    final whole = dot < 0 ? amountLabel : amountLabel.substring(0, dot);
    final frac = dot < 0 ? '' : amountLabel.substring(dot);

    final when = _occurredAt ?? ref.watch(clockProvider).now();
    final time = DateFormat('h:mm a').format(when);
    final sameDay =
        when.startOfDay == ref.watch(clockProvider).now().startOfDay;
    final dateText = sameDay
        ? l10n.todayAt(time)
        : l10n.dayAt(DateFormat('d MMM').format(when), time);

    final addLabel = switch (_kind) {
      TransactionKind.expense => l10n.addExpenseAction,
      TransactionKind.income => l10n.addIncomeAction,
      TransactionKind.transfer => l10n.addTransferAction,
    };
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
                      _CircleButton(
                        icon: AppIcon.close,
                        label: l10n.closeAction,
                        onTap: () => context.pop(),
                      ),
                      Semantics(
                        button: true,
                        label: kindLabel,
                        excludeSemantics: true,
                        child: Pressable(
                          radius: 22,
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
                  if (accounts.isEmpty)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton(
                        onPressed: () => showAddAccountSheet(context),
                        child: Text(l10n.noAccountsYet),
                      ),
                    ),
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
                      onTap: _openEntry,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Text(
                                base.symbol,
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _CircleButton(
                    icon: AppIcon.chevronDown,
                    label: l10n.detailsBackToAmount,
                    onTap: _openEntry,
                  ),
                  Semantics(
                    button: true,
                    label: addLabel,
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
                              addLabel,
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

class _CircleButton extends StatelessWidget {
  const _CircleButton({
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
        circle: true,
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(color: c.card, shape: BoxShape.circle),
          child: Center(
            child: AppIconView(icon, size: AppIconSize.control, color: c.text),
          ),
        ),
      ),
    );
  }
}
