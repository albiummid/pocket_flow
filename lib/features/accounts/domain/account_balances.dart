import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';

final class AccountWithBalance {
  const AccountWithBalance(this.account, this.balance);

  final Account account;
  final Money balance;
}

/// Balance = opening balance + net flow of recorded transactions.
/// [netFlowMinor] maps account id to that sum (income and incoming transfers
/// minus expenses and outgoing transfers).
List<AccountWithBalance> withBalances(
  List<Account> accounts,
  Map<String, int> netFlowMinor,
) {
  return [
    for (final a in accounts)
      AccountWithBalance(
        a,
        Money(a.openingMinor + (netFlowMinor[a.id] ?? 0), a.currency),
      ),
  ];
}

/// Sum of bank, wallet and cash balances in [base]. Accounts in other
/// currencies are skipped until exchange rates are wired in.
Money spendableTotal(Iterable<AccountWithBalance> items, Currency base) {
  return Money.sum(
    items
        .where(
          (i) =>
              i.account.type.isSpendable &&
              i.account.countsInTotals &&
              i.account.currency == base,
        )
        .map((i) => i.balance),
    base,
  );
}

/// What is owed on credit cards, as a positive amount.
Money creditCardDues(Iterable<AccountWithBalance> items, Currency base) {
  final owed = items
      .where(
        (i) =>
            i.account.type == AccountType.creditCard &&
            i.account.countsInTotals &&
            i.account.currency == base &&
            i.balance.isNegative,
      )
      .map((i) => -i.balance);
  return Money.sum(owed, base);
}

Money savingsTotal(Iterable<AccountWithBalance> items, Currency base) {
  return Money.sum(
    items
        .where(
          (i) =>
              i.account.type == AccountType.savings &&
              i.account.countsInTotals &&
              i.account.currency == base,
        )
        .map((i) => i.balance),
    base,
  );
}
