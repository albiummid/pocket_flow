import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/core/result.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/features/accounts/presentation/account_providers.dart';
import 'package:pocket_flow/features/categories/domain/category.dart';
import 'package:pocket_flow/features/categories/presentation/category_providers.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/transactions/domain/add_transaction.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// A plain form that proves the whole path (screen -> use case -> database).
/// The designed flow (arc menu, keypad sheet, details sheet) replaces it.
class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({
    super.key,
    this.initialKind = TransactionKind.expense,
  });

  final TransactionKind initialKind;

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  late TransactionKind _kind = widget.initialKind;
  final _amount = TextEditingController();
  final _title = TextEditingController();
  String? _accountId;
  String? _toAccountId;
  String? _categoryId;
  FailureCode? _error;

  @override
  void dispose() {
    _amount.dispose();
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final base = ref.read(baseCurrencyProvider);
    final accountId = _accountId;
    Money? amount;
    try {
      amount = Money.parse(
        fromBanglaDigits(_amount.text).replaceAll(',', ''),
        base,
      );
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final bangla = ref.watch(settingsProvider).languageCode == 'bn';
    final accounts = (ref.watch(accountsProvider).value ?? [])
        .where((a) => !a.archived)
        .toList();
    final kind = _kind == TransactionKind.income
        ? CategoryKind.income
        : CategoryKind.expense;
    final categories = (ref.watch(categoriesProvider).value ?? [])
        .where((k) => k.kind == kind)
        .toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: c.paper,
        title: Text(switch (_kind) {
          TransactionKind.expense => l10n.newExpense,
          TransactionKind.income => l10n.newIncome,
          TransactionKind.transfer => l10n.newTransfer,
        }, style: context.type.title),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SegmentedButton<TransactionKind>(
            segments: [
              ButtonSegment(
                value: TransactionKind.expense,
                label: Text(l10n.kindExpense),
              ),
              ButtonSegment(
                value: TransactionKind.income,
                label: Text(l10n.kindIncome),
              ),
              ButtonSegment(
                value: TransactionKind.transfer,
                label: Text(l10n.kindTransfer),
              ),
            ],
            selected: {_kind},
            onSelectionChanged: (s) => setState(() {
              _kind = s.first;
              _categoryId = null;
              _error = null;
            }),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: context.type.amountL,
            decoration: InputDecoration(labelText: l10n.fieldAmount),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _title,
            decoration: InputDecoration(labelText: l10n.fieldTitle),
          ),
          const SizedBox(height: 20),
          Text(l10n.fieldAccount, style: context.type.section),
          const SizedBox(height: 8),
          if (accounts.isEmpty)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => context.push('/accounts/new'),
                child: Text(l10n.noAccountsYet),
              ),
            ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in accounts)
                ChoiceChip(
                  label: Text(a.name),
                  selected: _accountId == a.id,
                  onSelected: (_) => setState(() => _accountId = a.id),
                ),
            ],
          ),
          if (_kind == TransactionKind.transfer) ...[
            const SizedBox(height: 20),
            Text(l10n.fieldToAccount, style: context.type.section),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final a in accounts)
                  ChoiceChip(
                    label: Text(a.name),
                    selected: _toAccountId == a.id,
                    onSelected: (_) => setState(() => _toAccountId = a.id),
                  ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final k in categories)
                  ChoiceChip(
                    label: Text(k.name(bangla: bangla)),
                    selected: _categoryId == k.id,
                    onSelected: (_) => setState(() => _categoryId = k.id),
                  ),
              ],
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(
              _message(l10n, _error!),
              style: context.type.meta.copyWith(color: c.expense),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(onPressed: _save, child: Text(l10n.save)),
        ],
      ),
    );
  }
}
