import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/data/database/app_database.dart';
import 'package:pocket_flow/features/accounts/data/drift_account_repository.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';

void main() {
  late AppDatabase db;
  late DriftAccountRepository accounts;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    accounts = DriftAccountRepository(db);
  });

  tearDown(() => db.close());

  test('watchById emits null, then each change to the one account', () async {
    final stream = accounts.watchById('a1');
    final first = stream.first;
    expect(await first, isNull);

    const bkash = Account(id: 'a1', name: 'bKash', type: AccountType.wallet);
    final created = stream.firstWhere((a) => a?.name == 'bKash');
    await accounts.upsert(bkash);
    expect(await created, bkash);

    final archived = stream.firstWhere((a) => a?.archived == true);
    await accounts.setArchived('a1', archived: true);
    expect((await archived)!.archived, isTrue);
  });

  test('watchById ignores other accounts', () async {
    await accounts.upsert(
      const Account(id: 'other', name: 'Cash', type: AccountType.cash),
    );
    expect(await accounts.watchById('a1').first, isNull);
  });
}
