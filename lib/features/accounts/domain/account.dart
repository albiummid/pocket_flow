import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pocket_flow/core/money.dart';

part 'account.freezed.dart';

enum AccountType {
  bank,
  wallet,
  cash,
  creditCard,
  savings,
  gold;

  /// Bank, wallet and cash are money you can spend today.
  bool get isSpendable => this == bank || this == wallet || this == cash;
}

@freezed
abstract class Account with _$Account {
  const factory Account({
    required String id,
    required String name,
    required AccountType type,
    @Default('BDT') String currencyCode,

    /// Balance before any recorded transaction, in minor units.
    @Default(0) int openingMinor,
    @Default('household') String ownerId,
    @Default(false) bool excludeFromTotals,
    @Default(false) bool archived,
    String? colorKey,
  }) = _Account;

  const Account._();

  Currency get currency => Currency.byCode(currencyCode);

  /// Counts toward "spendable" and net-worth totals.
  bool get countsInTotals => !archived && !excludeFromTotals;
}
