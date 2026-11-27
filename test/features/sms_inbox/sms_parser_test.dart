import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/sms_inbox/domain/sms_parser.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

void main() {
  const parser = SmsParser();

  test(
    'parses bKash payment SMS with merchant, amount, TrxID, and balance',
    () {
      final res = parser.parse(
        sender: 'bKash',
        body: 'You have paid Tk 1,240.00 to Shwapno, 01700000000. Fee Tk 0.00. Balance Tk 18,350.00. TrxID BKA9X23M at 25/11/2026 19:38',
      );
      expect(res, isNotNull);
      expect(res!.kind, TransactionKind.expense);
      expect(res.amount, const Money(124000, Currency.bdt));
      expect(res.counterparty, 'Shwapno');
      expect(res.accountHint, 'bkash');
      expect(res.suggestedCategoryId, 'cat_groceries');
      expect(res.trxId, 'BKA9X23M');
      expect(res.balanceAfter, const Money(1835000, Currency.bdt));
    },
  );

  test('parses Nagad received money as income', () {
    final res = parser.parse(
      sender: 'Nagad',
      body: 'You have received Tk 5,000.00 from Karim. Balance Tk 11,000.00. TrxID NGD12345',
    );
    expect(res, isNotNull);
    expect(res!.kind, TransactionKind.income);
    expect(res.amount, const Money(500000, Currency.bdt));
    expect(res.counterparty, 'Karim');
    expect(res.accountHint, 'nagad');
  });

  test('parses DBBL bank debit SMS', () {
    final res = parser.parse(
      sender: 'DBBL',
      body: 'Your A/C **1234 debited by BDT 2,150.00 at DESCO. Bal BDT 90,000.00.',
    );
    expect(res, isNotNull);
    expect(res!.kind, TransactionKind.expense);
    expect(res.amount, const Money(215000, Currency.bdt));
    expect(res.counterparty, 'DESCO');
    expect(res.accountHint, 'dbbl');
    expect(res.suggestedCategoryId, 'cat_bills');
  });

  test('returns null for non-financial SMS', () {
    expect(parser.parse(sender: 'Info', body: 'Your OTP is 492011'), isNull);
  });
}
