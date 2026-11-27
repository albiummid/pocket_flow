import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/app.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/clock.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/categories/domain/category.dart';
import 'package:pocket_flow/features/settings/domain/app_settings.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

import '../support/fakes.dart';

void main() {
  final now = DateTime(2026, 11, 25, 20);
  late InMemoryTransactionRepository txRepo;
  late InMemorySettingsStore settingsStore;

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
    settingsStore = InMemorySettingsStore();
    return ProviderScope(
      overrides: [
        settingsStoreProvider.overrideWithValue(settingsStore),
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

  testWidgets('the keypad sheet opens over the screen you came from', (
    tester,
  ) async {
    await phone(tester);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Add'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Expense'));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Enter'), findsOneWidget); // sheet is open
    expect(find.text('Safe to spend today'), findsOneWidget); // Today behind
    // One blur: the dimmed screen behind the sheet (the nav is solid in
    // Material style).
    expect(find.byType(BackdropFilter), findsOneWidget);
  });

  testWidgets('closing the keypad returns to the tab you started from', (
    tester,
  ) async {
    await phone(tester);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Money'));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Add'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Expense'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();

    expect(
      find.text('Wallets, cash and banks, minus card dues'),
      findsOneWidget,
    );
    expect(find.text('Safe to spend today'), findsNothing);
    expect(find.bySemanticsLabel('Enter'), findsNothing);
  });

  testWidgets('the menu hides amounts and a tap reveals one card', (
    tester,
  ) async {
    await phone(tester);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('৳ 1,60,350'), findsNWidgets(2));

    await tester.tap(find.bySemanticsLabel('Open menu'));
    await tester.pumpAndSettle();
    expect(find.text('Budgets'), findsOneWidget);
    await tester.tap(find.text('Hide amounts'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(settingsStore.saved.hideAmounts, isTrue); // saved for next launch
    await tester.tapAt(const Offset(195, 820)); // the dimmed area closes it
    await tester.pumpAndSettle();

    // Everything is masked, including the day total.
    expect(find.text('৳ 1,60,350'), findsNothing);
    expect(find.text('৳ 1,240'), findsNothing);
    expect(find.text('৳ ••••'), findsWidgets);

    // Tapping the hero card reveals only that card.
    await tester.tap(find.text('Safe to spend today'));
    await tester.pumpAndSettle();
    expect(find.text('৳ 1,60,350'), findsNWidgets(2));
    expect(find.text('৳ 1,240'), findsNothing); // the ledger stays hidden
    expect(tester.takeException(), isNull);
  });

  testWidgets('picking This month shows total balance and cashflow', (
    tester,
  ) async {
    await phone(tester);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('Safe to spend today'), findsOneWidget);
    expect(find.textContaining('Cashflow'), findsNothing);

    await tester.tap(find.bySemanticsLabel('Dates: Today, 25 Nov. Change'));
    await tester.pumpAndSettle();
    expect(find.text('Choose dates'), findsOneWidget);
    // The presets are a horizontal list at the bottom of the sheet.
    await tester.scrollUntilVisible(
      find.bySemanticsLabel('This month'),
      100,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .last,
    );
    await tester.ensureVisible(find.bySemanticsLabel('This month'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('This month'));
    await tester.pumpAndSettle();

    expect(find.text('Total balance'), findsOneWidget);
    expect(find.text('Safe to spend today'), findsNothing);
    expect(find.text('This month, 1–25 Nov'), findsOneWidget);
    expect(find.textContaining('Cashflow'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a custom range from the calendar', (tester) async {
    await phone(tester);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Dates: Today, 25 Nov. Change'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('20'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('24'));
    await tester.pump();
    await tester.ensureVisible(find.bySemanticsLabel('Show 20–24 Nov'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Show 20–24 Nov'));
    await tester.pumpAndSettle();

    expect(find.text('20–24 Nov'), findsOneWidget);
    // The 25 Nov bazar is outside this range.
    expect(find.text('Weekly bazar'), findsNothing);
    expect(find.text('Total balance'), findsOneWidget);
  });

  testWidgets('iOS style switches the platform look and frosts the nav', (
    tester,
  ) async {
    await phone(tester);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    Future<TargetPlatform> platform() async =>
        Theme.of(tester.element(find.text('Safe to spend today'))).platform;
    expect(await platform(), TargetPlatform.android);
    expect(find.byType(BackdropFilter), findsNothing); // solid nav

    await tester.tap(find.bySemanticsLabel('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('iOS style'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(settingsStore.saved.uiStyle, UiStyle.cupertino);
    await tester.tapAt(const Offset(195, 820));
    await tester.pumpAndSettle();

    expect(await platform(), TargetPlatform.iOS);
    // Two frosted pieces: the nav capsule and the + button.
    expect(find.byType(BackdropFilter), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('bottom tabs run Plan, Home, Money in order', (tester) async {
    await phone(tester);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    final plan = tester.getCenter(find.bySemanticsLabel('Plan')).dx;
    final home = tester.getCenter(find.bySemanticsLabel('Home')).dx;
    final money = tester.getCenter(find.bySemanticsLabel('Money')).dx;
    expect(plan, lessThan(home));
    expect(home, lessThan(money));
    // Opens on Home (Today).
    expect(find.text('Safe to spend today'), findsOneWidget);
  });

  testWidgets(
    'three tabs switch between Plan, Home and Money (with Assets segment)',
    (tester) async {
      await phone(tester);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Money'));
      await tester.pumpAndSettle();
      expect(
        find.text('Wallets, cash and banks, minus card dues'),
        findsOneWidget,
      );
      expect(find.text('Mobile wallets and cash'), findsOneWidget);
      expect(find.text('Banks and cards'), findsOneWidget);
      // Spendable 1,60,350 minus the 8,400 card due.
      expect(find.text('৳ 1,51,950'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Assets'));
      await tester.pumpAndSettle();
      expect(find.text('Net worth'), findsOneWidget);
      expect(
        find.text('Cash and accounts, minus card dues, plus wealth'),
        findsOneWidget,
      );

      await tester.tap(find.bySemanticsLabel('Plan'));
      await tester.pumpAndSettle();
      expect(find.text('Mobile recharge'), findsOneWidget);
      expect(find.text('DESCO electricity'), findsOneWidget);
      expect(find.text('New list'), findsOneWidget);
      // Plan and Money both expose the notification and top-sheet menu buttons.
      expect(find.bySemanticsLabel('Notifications'), findsWidgets);
      expect(find.bySemanticsLabel('Open menu'), findsWidgets);

      await tester.tap(find.bySemanticsLabel('Home'));
      await tester.pumpAndSettle();
      expect(find.text('Safe to spend today'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Today expandable bars expand and Money card stack switches front card',
    (tester) async {
      await phone(tester);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      expect(find.text('2 upcoming'), findsOneWidget);
      expect(find.text('1 overdue'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Show 2 upcoming'));
      await tester.pumpAndSettle();
      expect(find.text('DESCO electricity'), findsOneWidget);
      expect(find.text('Pay'), findsNWidgets(2));

      await tester.tap(find.bySemanticsLabel('Money'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dutch-Bangla'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'add flow: screen to use case to repository, then back to Today',
    (tester) async {
      await phone(tester);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Add'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Expense'));
      await tester.pumpAndSettle();

      // Keypad sheet: type 250, add 50 on the calculator, set it, pick Cash.
      await tester.tap(find.bySemanticsLabel('2'));
      await tester.tap(find.bySemanticsLabel('5'));
      await tester.tap(find.bySemanticsLabel('0'));
      await tester.pump();
      expect(find.textContaining('250.00'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Open calculator'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Plus'));
      await tester.tap(find.bySemanticsLabel('5'));
      await tester.tap(find.bySemanticsLabel('0'));
      await tester.pump();
      expect(find.text('= ৳ 300.00'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Set ৳ 300.00'));
      await tester.pumpAndSettle();
      expect(find.textContaining('300.00'), findsOneWidget);
      await tester.ensureVisible(find.bySemanticsLabel('Cash'));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Cash'));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Enter'));
      await tester.pumpAndSettle();

      // Details screen.
      await tester.enterText(find.byType(TextField).first, 'Tea and snacks');
      await tester.tap(find.bySemanticsLabel('Category: No category. Change'));
      await tester.pumpAndSettle();
      expect(find.text('Choose category'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Groceries'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Add expense'));
      await tester.pumpAndSettle();

      expect(txRepo.items.length, 2);
      final added = txRepo.items.last;
      expect(added.amountMinor, 30000);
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
    await tester.tap(find.bySemanticsLabel('Expense'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Enter'));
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

  testWidgets('Plan checklist toggles done and dark mode renders cleanly', (
    tester,
  ) async {
    await phone(tester);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark mode'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(settingsStore.saved.theme, ThemePreference.dark);
    await tester.tapAt(const Offset(195, 820));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Toggle DESCO electricity'));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Money'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Assets'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.text('Wallets, cash, banks and cards'),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(find.text('Banks and cards'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
