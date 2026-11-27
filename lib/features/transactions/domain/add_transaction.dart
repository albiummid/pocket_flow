import 'package:pocket_flow/core/clock.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/core/result.dart';
import 'package:pocket_flow/features/accounts/domain/account_repository.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/features/transactions/domain/transaction_repository.dart';

final class AddTransactionInput {
  const AddTransactionInput({
    required this.kind,
    required this.amount,
    required this.accountId,
    this.toAccountId,
    this.categoryId,
    this.title = '',
    this.note = '',
    this.occurredAt,
    this.source = TransactionSource.manual,
  });

  final TransactionKind kind;
  final Money amount;
  final String accountId;
  final String? toAccountId;
  final String? categoryId;
  final String title;
  final String note;
  final DateTime? occurredAt;
  final TransactionSource source;
}

/// Validates and records one transaction.
final class AddTransaction {
  AddTransaction({
    required this._repository,
    required this._clock,
    required this._newId,
    this._accounts,
  });

  final TransactionRepository _repository;
  final Clock _clock;
  final String Function() _newId;

  /// When given, the amount's currency must match the account(s) it touches.
  /// (Cross-currency transfers need an explicit rate and are not supported.)
  final AccountRepository? _accounts;

  Future<Result<Transaction>> call(AddTransactionInput input) async {
    if (!input.amount.isPositive) {
      return const Err(Failure(FailureCode.invalidAmount));
    }
    final isTransfer = input.kind == TransactionKind.transfer;
    if (isTransfer) {
      final to = input.toAccountId;
      if (to == null || to.isEmpty) {
        return const Err(Failure(FailureCode.missingDestination));
      }
      if (to == input.accountId) {
        return const Err(Failure(FailureCode.sameAccountTransfer));
      }
    }

    final accounts = _accounts;
    if (accounts != null) {
      final ids = [input.accountId, if (isTransfer) input.toAccountId!];
      for (final id in ids) {
        final account = await accounts.byId(id);
        if (account != null &&
            account.currencyCode != input.amount.currency.code) {
          return const Err(Failure(FailureCode.currencyMismatch));
        }
      }
    }

    final now = _clock.now();
    final tx = Transaction(
      id: _newId(),
      kind: input.kind,
      amountMinor: input.amount.minor,
      currencyCode: input.amount.currency.code,
      accountId: input.accountId,
      toAccountId: isTransfer ? input.toAccountId : null,
      categoryId: isTransfer ? null : input.categoryId,
      title: input.title.trim(),
      note: input.note.trim(),
      occurredAt: input.occurredAt ?? now,
      createdAt: now,
      source: input.source,
    );
    await _repository.add(tx);
    return Ok(tx);
  }
}
