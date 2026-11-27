import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/core/result.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/accounts/domain/create_account.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

extension AccountTypeLabel on AccountType {
  String label(AppLocalizations l10n) => switch (this) {
    AccountType.bank => l10n.accountTypeBank,
    AccountType.wallet => l10n.accountTypeWallet,
    AccountType.cash => l10n.accountTypeCash,
    AccountType.creditCard => l10n.accountTypeCreditCard,
    AccountType.savings => l10n.accountTypeSavings,
    AccountType.gold => l10n.accountTypeGold,
  };
}

/// Creates an account: name, type and opening balance. This is the first
/// thing a new install needs, since nothing can be recorded without one.
class AddAccountScreen extends ConsumerStatefulWidget {
  const AddAccountScreen({super.key});

  @override
  ConsumerState<AddAccountScreen> createState() => _AddAccountScreenState();
}

class _AddAccountScreenState extends ConsumerState<AddAccountScreen> {
  final _name = TextEditingController();
  final _opening = TextEditingController();
  AccountType _type = AccountType.bank;
  FailureCode? _error;

  @override
  void dispose() {
    _name.dispose();
    _opening.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final base = ref.read(baseCurrencyProvider);
    final text = fromBanglaDigits(_opening.text).replaceAll(',', '').trim();
    Money? opening;
    try {
      opening = text.isEmpty ? Money.zero(base) : Money.parse(text, base);
    } on FormatException {
      opening = null;
    }
    if (opening == null) {
      setState(() => _error = FailureCode.invalidAmount);
      return;
    }
    final result = await ref.read(createAccountProvider)(
      CreateAccountInput(
        name: _name.text,
        type: _type,
        openingBalance: opening,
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
    FailureCode.missingName => l10n.errorMissingName,
    _ => l10n.errorInvalidAmount,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final owed = _type == AccountType.creditCard;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: c.paper,
        title: Text(l10n.addAccount, style: context.type.title),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpace.s20),
        children: [
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l10n.fieldAccountName),
          ),
          const SizedBox(height: AppSpace.s20),
          Text(l10n.fieldAccountType, style: context.type.section),
          const SizedBox(height: AppSpace.s8),
          Wrap(
            spacing: AppSpace.s8,
            runSpacing: AppSpace.s8,
            children: [
              for (final t in AccountType.values)
                ChoiceChip(
                  label: Text(t.label(l10n)),
                  selected: _type == t,
                  onSelected: (_) => setState(() => _type = t),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.s20),
          TextField(
            controller: _opening,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: context.type.amountL,
            decoration: InputDecoration(
              labelText: owed ? l10n.fieldAmountOwed : l10n.fieldOpeningBalance,
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpace.s16),
            Text(
              _message(l10n, _error!),
              style: context.type.meta.copyWith(color: c.expense),
            ),
          ],
          const SizedBox(height: AppSpace.s20),
          FilledButton(onPressed: _save, child: Text(l10n.save)),
        ],
      ),
    );
  }
}
