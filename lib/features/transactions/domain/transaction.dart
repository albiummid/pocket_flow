import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pocket_flow/core/money.dart';

part 'transaction.freezed.dart';

enum TransactionKind { expense, income, transfer }

enum TransactionSource {
  manual,
  quickAdd,
  notepad,
  buyingList,
  sms,
  planned,
  import,
}

@freezed
abstract class Transaction with _$Transaction {
  const factory Transaction({
    required String id,
    required TransactionKind kind,
    required int amountMinor,
    required String currencyCode,
    required String accountId,
    required DateTime occurredAt,
    required DateTime createdAt,

    /// Destination account; only for transfers.
    String? toAccountId,
    String? categoryId,
    @Default('') String title,
    @Default('') String note,
    @Default(TransactionSource.manual) TransactionSource source,
    String? importBatchId,
    String? recurringId,
  }) = _Transaction;

  const Transaction._();

  Currency get currency => Currency.byCode(currencyCode);

  Money get amount => Money(amountMinor, currency);
}
