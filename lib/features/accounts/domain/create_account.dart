import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/core/result.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/accounts/domain/account_repository.dart';

final class CreateAccountInput {
  const CreateAccountInput({
    required this.name,
    required this.type,
    required this.openingBalance,
  });

  final String name;
  final AccountType type;

  /// What the person typed, never negative. For a credit card this is the
  /// amount currently OWED; it is stored as a negative balance.
  final Money openingBalance;
}

/// Validates and creates one account.
final class CreateAccount {
  CreateAccount({required this._repository, required this._newId});

  final AccountRepository _repository;
  final String Function() _newId;

  Future<Result<Account>> call(CreateAccountInput input) async {
    final name = input.name.trim();
    if (name.isEmpty) return const Err(Failure(FailureCode.missingName));
    if (input.openingBalance.isNegative) {
      return const Err(Failure(FailureCode.invalidAmount));
    }
    final opening = input.type == AccountType.creditCard
        ? -input.openingBalance.minor
        : input.openingBalance.minor;
    final account = Account(
      id: _newId(),
      name: name,
      type: input.type,
      currencyCode: input.openingBalance.currency.code,
      openingMinor: opening,
    );
    await _repository.upsert(account);
    return Ok(account);
  }
}
