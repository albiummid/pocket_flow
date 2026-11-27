import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/speed_entry/domain/quick_add_parser.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

void main() {
  const parser = QuickAddParser(currency: Currency.bdt);
  const accounts = [
    AccountAlias(accountId: 'acc_bkash', names: ['bkash']),
    AccountAlias(accountId: 'acc_dbbl', names: ['dutch bangla', 'dbbl']),
  ];

  test('"bazar 1240 bkash" gives title, amount and account', () {
    final r = parser.parse('bazar 1240 bkash', accounts: accounts);
    expect(r.title, 'bazar');
    expect(r.amount, const Money(124000, Currency.bdt));
    expect(r.accountId, 'acc_bkash');
    expect(r.kind, TransactionKind.expense);
  });

  test('a leading plus makes income, and multi-word account names match', () {
    final r = parser.parse('+salary 50000 dutch bangla', accounts: accounts);
    expect(r.kind, TransactionKind.income);
    expect(r.title, 'salary');
    expect(r.amount, const Money(5000000, Currency.bdt));
    expect(r.accountId, 'acc_dbbl');
  });

  test('the last number is the amount, so "2kg" stays in the title', () {
    final r = parser.parse('rice 2kg 240');
    expect(r.title, 'rice 2kg');
    expect(r.amount, const Money(24000, Currency.bdt));
  });

  test('k suffix, commas and decimals', () {
    expect(parser.parse('fuel 1.2k').amount, const Money(120000, Currency.bdt));
    expect(
      parser.parse('lunch 1,240').amount,
      const Money(124000, Currency.bdt),
    );
    expect(parser.parse('tea 12.5').amount, const Money(1250, Currency.bdt));
  });

  test('Bangla digits are understood', () {
    final r = parser.parse('১২৪০ চা');
    expect(r.amount, const Money(124000, Currency.bdt));
    expect(r.title, 'চা');
  });

  test('no number means no amount, and the words become the title', () {
    final r = parser.parse('just a note');
    expect(r.amount, isNull);
    expect(r.title, 'just a note');
  });

  test('an unknown account word stays in the title', () {
    final r = parser.parse('bazar 100 rocket', accounts: accounts);
    expect(r.accountId, isNull);
    expect(r.title, 'bazar rocket');
  });

  test('empty input is safe', () {
    final r = parser.parse('   ');
    expect(r.amount, isNull);
    expect(r.title, isEmpty);
  });

  test('a number too large to be an amount is not an amount', () {
    final r = parser.parse('rice ${'9' * 25}');
    expect(r.amount, isNull);
    expect(r.title, contains('rice'));
  });

  test('1.2k means 1,200', () {
    expect(parser.parse('gift 1.2k').amount, const Money(120000, Currency.bdt));
  });

  test('income keywords such as salary infer income kind', () {
    final r = parser.parse('salary 85000 dbbl', accounts: accounts);
    expect(r.kind, TransactionKind.income);
    expect(r.amount, const Money(8500000, Currency.bdt));
    expect(r.accountId, 'acc_dbbl');
  });
}
