import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/core/result.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/accounts/domain/create_account.dart';

import '../../support/fakes.dart';

void main() {
  late InMemoryAccountRepository repo;
  late CreateAccount create;
  var seq = 0;

  setUp(() {
    repo = InMemoryAccountRepository();
    seq = 0;
    create = CreateAccount(repository: repo, newId: () => 'acc${++seq}');
  });

  Money tk(int taka) => Money(taka * 100, Currency.bdt);

  test(
    'creates an account with a trimmed name and its opening balance',
    () async {
      final r = await create(
        CreateAccountInput(
          name: '  bKash  ',
          type: AccountType.wallet,
          openingBalance: tk(5000),
        ),
      );
      final a = (r as Ok<Account>).value;
      expect(a.id, 'acc1');
      expect(a.name, 'bKash');
      expect(a.type, AccountType.wallet);
      expect(a.openingMinor, 500000);
      expect(a.currencyCode, 'BDT');
      expect(await repo.byId('acc1'), a);
    },
  );

  test('a credit card stores the amount owed as a negative balance', () async {
    final r = await create(
      CreateAccountInput(
        name: 'City Bank Visa',
        type: AccountType.creditCard,
        openingBalance: tk(8400),
      ),
    );
    expect((r as Ok<Account>).value.openingMinor, -840000);
  });

  test('a blank name is refused and nothing is saved', () async {
    final r = await create(
      CreateAccountInput(
        name: '   ',
        type: AccountType.cash,
        openingBalance: tk(0),
      ),
    );
    expect((r as Err<Account>).failure.code, FailureCode.missingName);
    expect(await repo.byId('acc1'), isNull);
  });

  test('a negative opening balance is refused', () async {
    final r = await create(
      CreateAccountInput(
        name: 'Cash',
        type: AccountType.cash,
        openingBalance: tk(-1),
      ),
    );
    expect((r as Err<Account>).failure.code, FailureCode.invalidAmount);
  });
}
