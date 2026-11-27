import 'package:pocket_flow/core/money.dart';

final class NetWorth {
  const NetWorth({required this.money, required this.total});

  /// Spendable money minus credit-card dues (the Money tab total).
  final Money money;

  /// Everything you own minus everything you owe.
  final Money total;
}

/// money    = spendable - cardDues
/// netWorth = money + savings + goldValue + loansLent - loansBorrowed
NetWorth computeNetWorth({
  required Money spendable,
  required Money cardDues,
  required Money savings,
  required Money goldValue,
  required Money loansLent,
  required Money loansBorrowed,
}) {
  final money = spendable - cardDues;
  final total = money + savings + goldValue + loansLent - loansBorrowed;
  return NetWorth(money: money, total: total);
}
