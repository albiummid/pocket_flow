import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/accounts/domain/account_balances.dart';

void main() {
  const bdt = Currency.bdt;

  Account acc(
    String id,
    AccountType type,
    int opening, {
    bool excluded = false,
    bool archived = false,
    String currency = 'BDT',
  }) => Account(
    id: id,
    name: id,
    type: type,
    openingMinor: opening,
    excludeFromTotals: excluded,
    archived: archived,
    currencyCode: currency,
  );

  test('balance is opening plus recorded flow', () {
    final b = withBalances([acc('a', AccountType.bank, 1000)], {'a': -250});
    expect(b.single.balance, const Money(750, bdt));
  });

  test('spendable counts bank, wallet and cash only, and skips excluded, archived and foreign accounts', () {
    final items = withBalances([
      acc('bank', AccountType.bank, 100000),
      acc('wallet', AccountType.wallet, 50000),
      acc('cash', AccountType.cash, 20000),
      acc('card', AccountType.creditCard, -30000),
      acc('dps', AccountType.savings, 900000),
      acc('hidden', AccountType.bank, 70000, excluded: true),
      acc('old', AccountType.bank, 60000, archived: true),
      acc('usd', AccountType.bank, 80000, currency: 'USD'),
    ], const {});
    expect(spendableTotal(items, bdt), const Money(170000, bdt));
  });

  test('card dues are positive, and a card in credit owes nothing', () {
    final items = withBalances([
      acc('c1', AccountType.creditCard, -840000),
      acc('c2', AccountType.creditCard, 5000),
    ], const {});
    expect(creditCardDues(items, bdt), const Money(840000, bdt));
  });

  test('savings total', () {
    final items = withBalances([
      acc('dps', AccountType.savings, 12000000),
    ], const {});
    expect(savingsTotal(items, bdt), const Money(12000000, bdt));
  });
}
