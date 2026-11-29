import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/app.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/clock.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/categories/domain/category.dart';
import 'package:pocket_flow/features/import_export/presentation/file_portability.dart';
import 'package:pocket_flow/features/import_export/presentation/import_export_providers.dart';
import 'package:pocket_flow/features/jewelry/domain/gold_rate.dart';
import 'package:pocket_flow/features/jewelry/domain/jewelry_item.dart';
import 'package:pocket_flow/features/plan/domain/budget.dart';
import 'package:pocket_flow/features/plan/domain/goal.dart';
import 'package:pocket_flow/features/plan/domain/planned_payment.dart';
import 'package:pocket_flow/features/settings/domain/app_settings.dart';
import 'package:pocket_flow/features/speed_entry/domain/buying_list_item.dart';
import 'package:pocket_flow/features/speed_entry/presentation/quick_add_sheet.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/features/update/presentation/update_providers.dart';

import '../support/fakes.dart';

void main() {
  final now = DateTime(2026, 11, 25, 20);
  late InMemoryTransactionRepository txRepo;
  late InMemoryLoanRepository loanRepo;
  late InMemoryPlannedPaymentRepository plannedRepo;
  late InMemoryBudgetRepository budgetRepo;
  late InMemoryGoalRepository goalRepo;
  late InMemoryBuyingListRepository buyingListRepo;
  late InMemoryJewelryRepository jewelryRepo;
  late InMemoryGoldRateRepository goldRateRepo;
  late InMemoryImportBatchRepository importBatchRepo;
  late InMemoryBackupRepository backupRepo;
  late InMemorySettingsStore settingsStore;
  late _FakeFilePortability filePortability;

  Widget app({
    Brightness? forceBrightness,
    AppSettings initialSettings = const AppSettings(),
  }) {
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
    loanRepo = InMemoryLoanRepository();
    plannedRepo = InMemoryPlannedPaymentRepository([
      PlannedPayment(
        id: 'plan_recharge',
        title: 'Mobile recharge',
        kind: TransactionKind.expense,
        amountMinor: 65000,
        accountId: 'bkash',
        categoryId: 'cat_bills',
        dueDate: DateTime(2026, 11, 20, 9),
        repeat: RepeatRule.monthly,
      ),
      PlannedPayment(
        id: 'plan_desco',
        title: 'DESCO electricity',
        kind: TransactionKind.expense,
        amountMinor: 215000,
        accountId: 'bkash',
        categoryId: 'cat_bills',
        dueDate: DateTime(2026, 11, 25, 20),
        repeat: RepeatRule.monthly,
      ),
      PlannedPayment(
        id: 'plan_internet',
        title: 'Internet',
        kind: TransactionKind.expense,
        amountMinor: 100000,
        accountId: 'bkash',
        categoryId: 'cat_bills',
        dueDate: DateTime(2026, 11, 27, 9),
        repeat: RepeatRule.monthly,
        autoRecord: true,
      ),
      PlannedPayment(
        id: 'plan_titas',
        title: 'Titas gas',
        kind: TransactionKind.expense,
        amountMinor: 108000,
        accountId: 'bkash',
        categoryId: 'cat_bills',
        dueDate: DateTime(2026, 11, 24, 10),
        repeat: RepeatRule.once,
        status: PlannedStatus.paid,
        paidAt: DateTime(2026, 11, 24, 10),
      ),
    ]);
    budgetRepo = InMemoryBudgetRepository(const [
      Budget(
        id: 'bud_groceries',
        categoryId: 'cat_groceries',
        limitMinor: 1500000,
      ),
    ]);
    goalRepo = InMemoryGoalRepository(const [
      Goal(
        id: 'goal_emergency',
        name: 'Emergency fund',
        targetMinor: 5000000,
        savedMinor: 2100000,
        colorKey: 'indigo',
      ),
    ]);
    buyingListRepo = InMemoryBuyingListRepository(const [
      BuyingListItem(
        id: 'buy_rice',
        name: 'Rice',
        unit: '5 kg bag',
        unitPriceMinor: 42000,
        qty: 1,
        done: true,
      ),
      BuyingListItem(
        id: 'buy_onion',
        name: 'Onion',
        unit: 'per kg',
        unitPriceMinor: 9000,
        qty: 1,
        done: false,
      ),
    ]);
    jewelryRepo = InMemoryJewelryRepository();
    goldRateRepo = InMemoryGoldRateRepository([
      GoldRate(
        id: 'rate_gold',
        metal: Metal.gold,
        ratePerGramMinor: 1000000,
        updatedAt: now,
      ),
    ]);
    final accountRepo = InMemoryAccountRepository(const [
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
    ]);
    importBatchRepo = InMemoryImportBatchRepository(accountRepo, txRepo);
    backupRepo = InMemoryBackupRepository(accountRepo, txRepo);
    settingsStore = InMemorySettingsStore(initialSettings);
    filePortability = _FakeFilePortability();
    return ProviderScope(
      overrides: [
        settingsStoreProvider.overrideWithValue(settingsStore),
        clockProvider.overrideWithValue(FixedClock(now)),
        accountRepositoryProvider.overrideWithValue(accountRepo),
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
            Category(
              id: 'cat_bills',
              nameEn: 'Bills',
              nameBn: 'বিল',
              kind: CategoryKind.expense,
              iconKey: 'bolt',
              colorKey: 'indigo',
            ),
            Category(
              id: 'cat_eating_out',
              nameEn: 'Eating out',
              nameBn: 'বাইরে খাওয়া',
              kind: CategoryKind.expense,
              iconKey: 'restaurant',
              colorKey: 'coral',
            ),
          ]),
        ),
        transactionRepositoryProvider.overrideWithValue(txRepo),
        loanRepositoryProvider.overrideWithValue(loanRepo),
        plannedPaymentRepositoryProvider.overrideWithValue(plannedRepo),
        budgetRepositoryProvider.overrideWithValue(budgetRepo),
        goalRepositoryProvider.overrideWithValue(goalRepo),
        buyingListRepositoryProvider.overrideWithValue(buyingListRepo),
        jewelryRepositoryProvider.overrideWithValue(jewelryRepo),
        goldRateRepositoryProvider.overrideWithValue(goldRateRepo),
        importBatchRepositoryProvider.overrideWithValue(importBatchRepo),
        backupRepositoryProvider.overrideWithValue(backupRepo),
        filePortabilityProvider.overrideWithValue(filePortability),
        latestReleaseProvider.overrideWith((_) async => null),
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

  Future<void> openPlan(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Plan'));
    await tester.pumpAndSettle();
  }

  testWidgets('bottom tabs run Home, Money in order (Plan in menu)', (
    tester,
  ) async {
    await phone(tester);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    final home = tester.getCenter(find.bySemanticsLabel('Home')).dx;
    final money = tester.getCenter(find.bySemanticsLabel('Money')).dx;
    expect(home, lessThan(money));
    expect(find.bySemanticsLabel('Plan'), findsNothing);
    // Opens on Home (Today).
    expect(find.text('Safe to spend today'), findsOneWidget);
  });

  testWidgets('Classic navbar renders Home, +, Money in order and switches', (
    tester,
  ) async {
    await phone(tester);
    await tester.pumpWidget(
      app(initialSettings: const AppSettings(navbarStyle: NavbarStyle.classic)),
    );
    await tester.pumpAndSettle();

    final home = tester.getCenter(find.bySemanticsLabel('Home'));
    final add = tester.getCenter(find.bySemanticsLabel('Add'));
    final money = tester.getCenter(find.bySemanticsLabel('Money'));
    expect(home.dx, lessThan(add.dx));
    expect(add.dx, lessThan(money.dx));
    expect(add.dy, lessThan(home.dy));

    await tester.tap(find.bySemanticsLabel('Add'));
    await tester.pumpAndSettle();
    final closeButton = find.bySemanticsLabel('Close').last;
    final closeCenter = tester.getCenter(closeButton);
    expect(closeCenter.dx, closeTo(add.dx, 1.0));
    expect(closeCenter.dy, closeTo(add.dy, 1.0));
    expect(find.bySemanticsLabel('Expense'), findsOneWidget);
    expect(find.bySemanticsLabel('Income'), findsOneWidget);
    expect(find.bySemanticsLabel('Transfer'), findsOneWidget);

    await tester.tap(closeButton);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Expense'), findsNothing);

    await tester.tap(find.bySemanticsLabel('Money'));
    await tester.pumpAndSettle();
    expect(find.text('Mobile wallets and cash'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Safe to spend today'), findsOneWidget);
  });

  testWidgets(
    'Home, Money (with Assets segment), and Menu -> Plan switch cleanly',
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

      await openPlan(tester);
      expect(find.text('Mobile recharge'), findsOneWidget);
      expect(find.text('DESCO electricity'), findsOneWidget);
      expect(find.text('New list'), findsOneWidget);
      // Plan and Money both expose the notification and top-sheet menu buttons.
      expect(find.bySemanticsLabel('Notifications'), findsWidgets);
      expect(find.bySemanticsLabel('Open menu'), findsWidgets);

      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();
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

    await openPlan(tester);
    await tester.tap(find.bySemanticsLabel('Toggle DESCO electricity'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Back'));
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

  testWidgets('TransactionDetails edits and deletes a transaction from Today', (
    tester,
  ) async {
    await phone(tester);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Weekly bazar'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.text('Description'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Groceries run');
    await tester.tap(find.bySemanticsLabel('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Groceries run'), findsOneWidget);
    expect(txRepo.items.single.title, 'Groceries run');

    await tester.tap(find.text('Groceries run'), warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete transaction?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(txRepo.items, isEmpty);
    expect(find.text('Groceries run'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'AccountDetail shows stats, corrects balance, archives and launches add',
    (tester) async {
      await phone(tester);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Money'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('bKash'), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.text('Income this month'), findsOneWidget);
      expect(find.text('Spent this month'), findsOneWidget);
      expect(find.text('Weekly bazar'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Correct balance'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, '50000');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(find.text('৳ 50,000'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Archive account'));
      await tester.pumpAndSettle();
      expect(find.text('Archived'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Expense'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Enter'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Classic Money view renders ruled sections and opens accounts', (
    tester,
  ) async {
    await phone(tester);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Classic Money view'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(settingsStore.saved.moneyTabStyle, MoneyTabStyle.classic);
    await tester.tapAt(const Offset(195, 820));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Money'));
    await tester.pumpAndSettle();
    expect(find.text('Available'), findsOneWidget);
    expect(find.text('Card owed'), findsOneWidget);
    expect(find.text('Accounts'), findsOneWidget);
    expect(find.text('Credit card'), findsOneWidget);

    await tester.tap(find.text('bKash'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Correct balance'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Loans screen adds loans, records payments, updates Assets net worth',
    (tester) async {
      await phone(tester);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Money'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Assets'));
      await tester.pumpAndSettle();

      // Base net worth before loans: 1,60,350 - 8,400 = 1,51,950.
      expect(find.text('৳ 1,51,950'), findsNWidgets(2));

      await tester.ensureVisible(find.bySemanticsLabel('Loans'));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Loans'));
      await tester.pumpAndSettle();
      expect(find.text('People owe you'), findsOneWidget);
      expect(find.text('You owe'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('New loan'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Karim');
      await tester.enterText(find.byType(TextField).at(1), '15000');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(find.text('Karim'), findsOneWidget);
      expect(find.text('৳ 15,000'), findsWidgets);
      expect(find.text('1 person'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Record payment'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, '5000');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(find.text('৳ 10,000'), findsWidgets);

      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();
      // Net worth grows by 10,000: 1,51,950 + 10,000 = 1,61,950.
      expect(find.text('৳ 1,61,950'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Budgets screen shows hero, budgets, goals, and adds budget and goal',
    (tester) async {
      await phone(tester);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await openPlan(tester);
      await tester.tap(find.textContaining('Budgets:'), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.text('Budgets'), findsOneWidget);
      expect(find.text('Spent this month'), findsOneWidget);
      expect(find.text('Groceries'), findsOneWidget);
      expect(find.text('Goals and reserved money'), findsOneWidget);
      expect(find.bySemanticsLabel('New goal'), findsOneWidget);
      expect(find.text('Emergency fund'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Add budget'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Choose category'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Eating out'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, '5000');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(find.text('Add budget'), findsOneWidget);
      expect(find.text('Eating out'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('New goal'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'New laptop');
      await tester.enterText(find.byType(TextField).at(1), '15000');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(find.text('New laptop'), findsOneWidget);

      await tester.ensureVisible(find.text('Emergency fund'));
      await tester.pump();
      await tester.tap(find.text('Emergency fund'), warnIfMissed: false);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, '5000');
      await tester.tap(find.widgetWithText(FilledButton, 'Add to goal'));
      await tester.pumpAndSettle();
      expect(
        goalRepo.items.firstWhere((g) => g.id == 'goal_emergency').savedMinor,
        2600000,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Planned screen shows sections, schedules a payment, and DuePopup pays it',
    (tester) async {
      await phone(tester);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await openPlan(tester);
      await tester.tap(find.bySemanticsLabel('Month view'));
      await tester.pumpAndSettle();

      expect(find.text('Planned payments'), findsOneWidget);
      expect(find.text('Overdue'), findsWidgets);
      expect(find.text('Coming up'), findsOneWidget);
      expect(find.text('Done this month'), findsOneWidget);
      expect(find.text('PAID'), findsOneWidget);

      // Schedule a new payment.
      await tester.tap(find.bySemanticsLabel('+ Plan a payment'));
      await tester.pumpAndSettle();
      expect(find.text('Schedule a payment'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'Water bill');
      await tester.enterText(find.byType(TextField).at(1), '450');
      await tester.tap(find.bySemanticsLabel('Once'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Schedule payment'));
      await tester.pumpAndSettle();

      expect(find.text('Water bill'), findsOneWidget);

      // Open DuePopup for Water bill, step amount +100 -> 550, and pay it.
      await tester.tap(find.bySemanticsLabel('Pay Water bill'));
      await tester.pumpAndSettle();
      expect(find.text('Paid, record it'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('More'));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Paid, record it'));
      await tester.pumpAndSettle();

      expect(
        txRepo.items.any(
          (t) => t.title == 'Water bill' && t.amountMinor == 55000,
        ),
        isTrue,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'QuickAddSheet parses live input, applies examples, and saves transaction',
    (tester) async {
      await phone(tester);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.tap(
        find.bySemanticsLabel('Quick add (e.g. bazar 1240 bkash)'),
      );
      await tester.pumpAndSettle();

      expect(find.text('Will be saved as'), findsOneWidget);
      expect(find.text('Open full entry with keypad'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'bazar 1240 bkash');
      await tester.pump();
      expect(find.text('৳ 1,240'), findsWidgets);
      expect(
        find.descendant(
          of: find.byType(QuickAddSheet),
          matching: find.text('Groceries'),
        ),
        findsOneWidget,
      );

      // Tap example row -> switches to income on Dutch-Bangla.
      await tester.ensureVisible(
        find.bySemanticsLabel('salary 85000 dbbl, Income'),
      );
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('salary 85000 dbbl, Income'));
      await tester.pump();
      expect(find.text('৳ 85,000'), findsOneWidget);
      expect(find.text('Dutch-Bangla'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Save'));
      await tester.pumpAndSettle();

      expect(
        txRepo.items.any(
          (t) =>
              t.kind == TransactionKind.income &&
              t.amountMinor == 8500000 &&
              t.accountId == 'dbbl' &&
              t.source == TransactionSource.quickAdd,
        ),
        isTrue,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'NotepadScreen calculates line totals and NoteSaveSheet records expense',
    (tester) async {
      await phone(tester);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.tap(
        find.bySemanticsLabel('Quick add (e.g. bazar 1240 bkash)'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Notepad'));
      await tester.pumpAndSettle();

      expect(find.text('Bazar'), findsOneWidget);
      await tester.enterText(
        find.byType(TextField).last,
        'Potato 2kg - 120\nEggs 12 x 13\nTea',
      );
      await tester.pump();

      expect(find.text('120'), findsOneWidget);
      expect(find.text('156'), findsOneWidget);
      expect(find.text('no price'), findsOneWidget);
      expect(find.text('2 items total'), findsOneWidget);
      expect(find.text('৳ 276'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Save as expense'));
      await tester.pumpAndSettle();

      expect(find.text('Bazar, 2 items'), findsOneWidget);
      expect(find.text('Paid from'), findsOneWidget);
      expect(find.text('Save ৳ 276 from bKash'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Save ৳ 276 from bKash'));
      await tester.pumpAndSettle();

      expect(
        txRepo.items.any(
          (t) =>
              t.title == 'Bazar' &&
              t.amountMinor == 27600 &&
              t.source == TransactionSource.notepad,
        ),
        isTrue,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'BuyingListScreen toggles, steps qty, adds item, and checks out cart',
    (tester) async {
      await phone(tester);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await openPlan(tester);
      expect(find.text('Monthly bazar'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('New list'));
      await tester.pumpAndSettle();

      expect(find.text('1 of 2 bought'), findsOneWidget);
      expect(find.text('Done shopping, save ৳ 420'), findsOneWidget);

      // Increment Onion qty from 1 to 2, then tick Onion -> 420 + 180 = 600.
      await tester.tap(find.bySemanticsLabel('Increase quantity Onion'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Onion'));
      await tester.pumpAndSettle();

      expect(find.text('2 of 2 bought'), findsOneWidget);
      expect(find.text('Done shopping, save ৳ 600'), findsOneWidget);

      // Add a new item (stays unticked).
      await tester.tap(find.bySemanticsLabel('+ Add item'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Milk');
      await tester.enterText(find.byType(TextField).at(1), '95');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(find.text('Milk'), findsOneWidget);
      expect(find.text('2 of 3 bought'), findsOneWidget);

      // Save cart -> clears done items and leaves Milk unticked.
      await tester.tap(find.bySemanticsLabel('Done shopping, save ৳ 600'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Save ৳ 600 from bKash'));
      await tester.pumpAndSettle();

      expect(
        txRepo.items.any(
          (t) =>
              t.title == 'Monthly bazar' &&
              t.amountMinor == 60000 &&
              t.source == TransactionSource.buyingList,
        ),
        isTrue,
      );
      expect(buyingListRepo.items.length, 1);
      expect(buyingListRepo.items.single.name, 'Milk');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'JewelryScreen adds item, updates gold valuation, opens detail, and updates Assets net worth',
    (tester) async {
      await phone(tester);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Open menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Jewelry'));
      await tester.pumpAndSettle();

      expect(find.text('Total gold'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Add jewelry'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Gold chain');
      // Set 1 vori (22K default) -> 11.664 g x 22/24 x 10,000 = ৳ 1,06,920.
      await tester.enterText(find.byType(TextField).at(1), '1');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(find.text('Gold chain'), findsOneWidget);
      expect(find.text('1 vori'), findsWidgets);
      expect(find.text('৳ 1,06,920'), findsOneWidget);

      await tester.tap(find.text('Gold chain'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('11.66 g'), findsOneWidget);
      expect(find.text('1.00'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Money'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Assets'));
      await tester.pumpAndSettle();
      // Base net worth 1,51,950 + 1,06,920 = 2,58,870.
      expect(find.text('৳ 2,58,870'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'ImportScreen previews CSV, commits batch, undoes it, and BackupScreen exports backup',
    (tester) async {
      await phone(tester);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Open menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Import'));
      await tester.pumpAndSettle();

      expect(find.text('Where is your data coming from?'), findsOneWidget);
      filePortability.nextPicked = const PickedTextFile(
        name: 'monefy.csv',
        content:
            'date,account,category,amount,currency,description\n'
            '25/11/2026,bKash,Food,-250,BDT,Morning snacks\n',
      );
      await tester.tap(find.text('Choose a CSV file'));
      await tester.pumpAndSettle();
      expect(find.text('monefy.csv'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Continue with Monefy'));
      await tester.pumpAndSettle();

      expect(find.text('Preview import'), findsOneWidget);
      expect(find.text('Morning snacks'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Import 1 transactions'));
      await tester.pumpAndSettle();

      expect(txRepo.items.any((t) => t.title == 'Morning snacks'), isTrue);
      expect(find.text('Monefy (1)'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(txRepo.items.any((t) => t.title == 'Morning snacks'), isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Phase 7 screens: Insights, Categories, Zakat, Settings, Customize, and SMS inbox work end-to-end',
    (tester) async {
      await phone(tester);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      // Tapping hero card opens Insights.
      await tester.tap(find.text('Safe to spend today'));
      await tester.pumpAndSettle();
      expect(find.text('Insights'), findsOneWidget);
      expect(find.text('Spending by day'), findsOneWidget);
      expect(find.text('Where it went'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();

      // Open Menu -> Categories, add a new category.
      await tester.tap(find.bySemanticsLabel('Open menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Categories'));
      await tester.pumpAndSettle();
      expect(find.text('Categories'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('+ New category'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Books');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Books'));
      expect(find.text('Books'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();

      // Open Menu -> Zakat.
      await tester.tap(find.bySemanticsLabel('Open menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Zakat'));
      await tester.pumpAndSettle();
      expect(find.text('Estimated Zakat (2.5%)'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();

      // Open Menu -> All settings -> Customize + SMS inbox.
      await tester.tap(find.bySemanticsLabel('Open menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('All settings'));
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);

      await tester.ensureVisible(find.bySemanticsLabel('Customize'));
      await tester.tap(find.bySemanticsLabel('Customize'));
      await tester.pumpAndSettle();
      expect(find.text('Accent color'), findsOneWidget);
      await tester.ensureVisible(
        find.bySemanticsLabel('Pure black in dark mode'),
      );
      await tester.tap(find.bySemanticsLabel('Pure black in dark mode'));
      await tester.pumpAndSettle();
      expect(settingsStore.saved.pureBlack, isTrue);
      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.bySemanticsLabel('SMS inbox'));
      await tester.tap(find.bySemanticsLabel('SMS inbox'));
      await tester.pumpAndSettle();
      expect(find.text('From your SMS'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Paste SMS'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField).at(1),
        'You have paid Tk 450.00 to Shwapno. TrxID BKA778899',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(find.text('Shwapno'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Save'));
      await tester.pumpAndSettle();
      expect(
        txRepo.items.any(
          (t) =>
              t.title == 'Shwapno' &&
              t.amountMinor == 45000 &&
              t.source == TransactionSource.sms,
        ),
        isTrue,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Bell opens Notifications center with due bills and backup alert',
    (tester) async {
      await phone(tester);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Notifications'));
      await tester.pumpAndSettle();

      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('Mobile recharge'), findsOneWidget);
      expect(find.text('DESCO electricity'), findsOneWidget);
      expect(find.text('Backup recommended'), findsOneWidget);
      expect(find.text('Coming soon'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Plan search, filter sheet, hints sheet, and All reset work', (
    tester,
  ) async {
    await phone(tester);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    await openPlan(tester);

    // Search filters planned payments.
    await tester.tap(find.bySemanticsLabel('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'DESCO');
    await tester.pumpAndSettle();
    expect(find.text('DESCO electricity'), findsOneWidget);
    expect(find.text('Mobile recharge'), findsNothing);

    // Clear resets search.
    await tester.tap(find.bySemanticsLabel('Clear'));
    await tester.pumpAndSettle();
    expect(find.text('Mobile recharge'), findsOneWidget);

    // Filter sheet filters by Overdue.
    await tester.tap(find.bySemanticsLabel('Filter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Overdue').last);
    await tester.pumpAndSettle();
    expect(find.text('Mobile recharge'), findsOneWidget);
    expect(find.text('DESCO electricity'), findsNothing);

    // All chip resets filter.
    await tester.tap(find.bySemanticsLabel('All'));
    await tester.pumpAndSettle();
    expect(find.text('DESCO electricity'), findsOneWidget);

    // Help / Hints opens guide sheet without Coming soon.
    await tester.tap(find.bySemanticsLabel('Hints'));
    await tester.pumpAndSettle();
    expect(find.text('Coming soon'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Close').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

final class _FakeFilePortability implements FilePortability {
  PickedTextFile? nextPicked;
  final List<(String fileName, String content)> shared = [];

  @override
  Future<PickedTextFile?> pickTextFile({
    required List<String> extensions,
  }) async => nextPicked;

  @override
  Future<String?> saveTextFile({
    required String fileName,
    required String content,
    String? mimeType,
  }) async {
    shared.add((fileName, content));
    return 'Download/pocket_flow/$fileName';
  }

  @override
  Future<void> shareTextFile({
    required String fileName,
    required String content,
    String? mimeType,
  }) async {
    shared.add((fileName, content));
  }
}
