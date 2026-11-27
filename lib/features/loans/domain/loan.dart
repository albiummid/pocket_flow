import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pocket_flow/core/money.dart';

part 'loan.freezed.dart';

enum LoanDirection { lent, borrowed }

@freezed
abstract class Loan with _$Loan {
  const factory Loan({
    required String id,
    required String personName,
    required LoanDirection direction,
    required int principalMinor,
    @Default(0) int paidMinor,
    @Default('BDT') String currencyCode,
    DateTime? dueDate,
    @Default('') String note,
    required DateTime createdAt,
  }) = _Loan;

  const Loan._();

  Currency get currency => Currency.byCode(currencyCode);

  int get remainingMinor =>
      (principalMinor - paidMinor).clamp(0, principalMinor);

  bool get isSettled => remainingMinor == 0;

  Money get principal => Money(principalMinor, currency);

  Money get paid => Money(paidMinor, currency);

  Money get remaining => Money(remainingMinor, currency);
}
