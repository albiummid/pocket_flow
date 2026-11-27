import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/app.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/clock.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/categories/domain/category.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

import '../support/fakes.dart';

void main() {
  final now = DateTime(2026, 11, 25, 20);
  late InMemoryTransactionRepository txRepo;

  Widget app({Brightness? forceBrightness}) {
    txRepo = InMemoryTransactionRepository([
      Transaction(
        id: 't1',
        kind: TransactionKind.expense,
        amountMinor: 124000,
        currencyCode: 'BDT',
        accountId: 'bkash',
        categoryId: 'cat_groceries',
        title: 'Weekly bazar',
        occurredAt: DateTime(2026, 11, 25, 19, 40),
        createdAt: DateTime(2026, 11, 25, 19, 40),
      ),
    ]);
    return ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(FixedClock(now)),
        accountRepositoryProvider.overrideWithValue(
          InMemoryAccountRepository(const [
            Account(
              id: 'bkash',
              name: 'bKash',
              type: AccountType.wallet,
              openingMinor: 4359000,
            ),
            Account(
              id: 'dbbl',
              name: 'Dutch-Bangla',
              type: AccountType.bank,
              openingMinor: 10000000,
            ),
            Account(
              id: 'cash',
              name: 'Cash',
              type: AccountType.cash,
              openingMinor: 1800000,
            ),
            Account(
              id: 'visa',
              name: 'City Visa',
              type: AccountType.creditCard,
              openingMinor: -840000,
            ),
          ]),
        ),
        categoryRepositoryProvider.overrideWithValue(
          InMemoryCategoryRepository(const [
            Category(
              id: 'cat_groceries',
              nameEn: 'Groceries',
              nameBn: 'বাজার',
              kind: CategoryKind.expense,
              iconKey: 'cart',
              colorKey: 'mint',
            ),
          ]),
        ),
        transactionRepositoryProvider.overrideWithValue(txRepo),
      ],
      child: const PocketFlowApp(),
    );
  }

  Future<void> phone(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('Today shows the hero card, the two flow cards and the ledger', (
    tester,
  ) async {
    await phone(tester);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    expect(find.text('Safe to spend today'), findsOneWidget);
    expect(find.text('Income'), findsOneWidget);
    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('Weekly bazar'), findsOneWidget);
    // Balance: 43,590 + 1,00,000 + 18,000 - 1,240 spent today = 1,60,350.
    // Nothing is reserved yet, so Balance and Free show the same figure.
    expect(find.text('৳ 1,60,350'), findsNWidgets(2));
    // Start of day: 1,60,350 + 1,240 spent today = 1,61,590. Six days to the
    // 1st: 1,61,590 / 6 = 26,931.66 a day, less 1,240 spent = 25,691.66 left.
    expect(find.text('of ৳ 26,931.66'), findsOneWidget);
    expect(find.text('৳ 25,691.66'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the four tabs switch screens', (tester) async {
    await phone(tester);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Money'));
    await tester.pumpAndSettle();
    expect(
      find.text('Wallets, cash and banks, minus card dues'),
      findsOneWidget,
    );
    // Spendable 1,60,350 minus the 8,400 card due.
    expect(find.text('৳ 1,51,950'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Assets'));
    await tester.pumpAndSettle();
    expect(
      find.text('Net worth, gold, savings and loans will live here.'),
      findsOneWidget,
    );

    await tester.tap(find.bySemanticsLabel('Plan'));
    await tester.pumpAndSettle();
    expect(
      find.text('Planned payments, bills and goals will live here.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'add flow: screen to use case to repository, then back to Today',
    (tester) async {
      await phone(tester);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Add'));
      await tester.pumpAndSettle();
      expect(find.text('New expense'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, '250');
      await tester.enterText(find.byType(TextField).last, 'Tea and snacks');
      await tester.tap(find.widgetWithText(ChoiceChip, 'Cash'));
      await tester.pump();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Groceries'));
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(txRepo.items.length, 2);
      final added = txRepo.items.last;
      expect(added.amountMinor, 25000);
      expect(added.accountId, 'cash');
      expect(added.title, 'Tea and snacks');
      expect(added.categoryId, 'cat_groceries');
      expect(find.text('Safe to spend today'), findsOneWidget); // back on Today
      expect(find.text('Tea and snacks'), findsOneWidget);
    },
  );

  testWidgets('bad input shows the localized error and writes nothing', (
    tester,
  ) async {
    await phone(tester);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Add'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('Enter an amount greater than zero.'), findsOneWidget);
    expect(txRepo.items.length, 1);
  });

  testWidgets('Money tab: the + opens Add account and saving shows it', (
    tester,
  ) async {
    await phone(tester);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Money'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add account'));
    await tester.pumpAndSettle();
    expect(find.text('Account name'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Rocket');
    await tester.tap(find.widgetWithText(ChoiceChip, 'Mobile wallet'));
    await tester.pump();
    await tester.enterText(find.byType(TextField).last, '1,000');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    // Back on Money; spendable grows by 1,000: 1,51,950 + 1,000.
    expect(find.text('Rocket'), findsOneWidget);
    expect(find.text('৳ 1,52,950'), findsOneWidget);
  });

  testWidgets('Add account refuses a blank name', (tester) async {
    await phone(tester);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Money'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add account'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a name for the account.'), findsOneWidget);
  });
}
