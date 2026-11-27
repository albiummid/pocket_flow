import 'package:pocket_flow/core/clock.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/core/result.dart';
import 'package:pocket_flow/features/plan/domain/plan_repository.dart';
import 'package:pocket_flow/features/plan/domain/planned_payment.dart';
import 'package:pocket_flow/features/transactions/domain/add_transaction.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

/// Records a planned payment as a transaction and advances or settles it.
final class PayPlannedPayment {
  PayPlannedPayment({
    required this._repository,
    required this._addTransaction,
    required this._clock,
  });

  final PlannedPaymentRepository _repository;
  final AddTransaction _addTransaction;
  final Clock _clock;

  Future<Result<Transaction>> call(
    PlannedPayment payment, {
    String? accountId,
    int? amountMinor,
  }) async {
    final effectiveAccountId = accountId ?? payment.accountId;
    final effectiveAmountMinor = amountMinor ?? payment.amountMinor;
    final result = await _addTransaction(
      AddTransactionInput(
        kind: payment.kind,
        amount: Money(effectiveAmountMinor, payment.currency),
        accountId: effectiveAccountId,
        categoryId: payment.categoryId,
        title: payment.title,
        source: TransactionSource.planned,
      ),
    );
    if (result is Err<Transaction>) return result;

    final now = _clock.now();
    if (payment.repeat == RepeatRule.once) {
      await _repository.upsert(
        payment.copyWith(status: PlannedStatus.paid, paidAt: now),
      );
    } else {
      await _repository.upsert(
        payment.copyWith(
          dueDate: nextDueDate(payment.dueDate, payment.repeat),
          status: PlannedStatus.pending,
          paidAt: now,
        ),
      );
    }
    return result;
  }

  /// Skips the current occurrence: marks one-off payments as skipped and
  /// advances recurring payments to their next due date.
  Future<void> skip(PlannedPayment payment) {
    if (payment.repeat == RepeatRule.once) {
      return _repository.upsert(
        payment.copyWith(status: PlannedStatus.skipped),
      );
    }
    return _repository.upsert(
      payment.copyWith(
        dueDate: nextDueDate(payment.dueDate, payment.repeat),
        status: PlannedStatus.pending,
      ),
    );
  }

  /// Postpones a pending payment to [newDueDate].
  Future<void> snooze(PlannedPayment payment, DateTime newDueDate) {
    return _repository.upsert(
      payment.copyWith(dueDate: newDueDate, status: PlannedStatus.pending),
    );
  }
}
