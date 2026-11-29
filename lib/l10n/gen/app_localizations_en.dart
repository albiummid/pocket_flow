// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Pocket Flow';

  @override
  String get tabHome => 'Home';

  @override
  String get tabPlan => 'Plan';

  @override
  String get tabMoney => 'Money';

  @override
  String get tabAccounts => 'Accounts';

  @override
  String get tabAssets => 'Assets';

  @override
  String get closeAction => 'Close';

  @override
  String get addAction => 'Add';

  @override
  String get safeToSpendToday => 'Safe to spend today';

  @override
  String ofBudget(Object amount) {
    return 'of $amount';
  }

  @override
  String get totalBalance => 'Total balance';

  @override
  String get income => 'Income';

  @override
  String get expenses => 'Expenses';

  @override
  String get balance => 'Balance';

  @override
  String get reserved => 'Reserved';

  @override
  String get free => 'Free';

  @override
  String get ledger => 'Ledger';

  @override
  String get noTransactions => 'Nothing recorded for this day yet.';

  @override
  String get showMore => 'Show more';

  @override
  String get settingsSaveFailed =>
      'Couldn\'t save your setting. It stays on for this session.';

  @override
  String get newExpense => 'New expense';

  @override
  String get newIncome => 'New income';

  @override
  String get newTransfer => 'New transfer';

  @override
  String get kindExpense => 'Expense';

  @override
  String get kindIncome => 'Income';

  @override
  String get kindTransfer => 'Transfer';

  @override
  String get fieldAmount => 'Amount';

  @override
  String get fieldTitle => 'Title';

  @override
  String get fieldAccount => 'Pay with';

  @override
  String get fieldToAccount => 'To account';

  @override
  String get save => 'Save';

  @override
  String get errorInvalidAmount => 'Enter an amount greater than zero.';

  @override
  String get errorSameAccount => 'Choose two different accounts.';

  @override
  String get errorCurrencyMismatch =>
      'The amount\'s currency must match the account\'s currency.';

  @override
  String get addAccount => 'Add account';

  @override
  String get fieldAccountName => 'Account name';

  @override
  String get fieldAccountType => 'Type';

  @override
  String get fieldOpeningBalance => 'Opening balance';

  @override
  String get fieldAmountOwed => 'Amount owed';

  @override
  String get accountTypeBank => 'Bank';

  @override
  String get accountTypeWallet => 'Mobile wallet';

  @override
  String get accountTypeCash => 'Cash';

  @override
  String get accountTypeCreditCard => 'Credit card';

  @override
  String get accountTypeSavings => 'Savings';

  @override
  String get accountTypeGold => 'Gold';

  @override
  String get errorMissingName => 'Enter a name for the account.';

  @override
  String get noAccountsYet => 'No accounts yet. Add one to start recording.';

  @override
  String get errorMissingDestination => 'Choose the account to transfer to.';

  @override
  String get planPlaceholder =>
      'Planned payments, bills and goals will live here.';

  @override
  String get assetsPlaceholder =>
      'Net worth, gold, savings and loans will live here.';

  @override
  String get moneyHeading => 'Money';

  @override
  String get moneySubtitle => 'Wallets, cash and banks, minus card dues';

  @override
  String get updateRequiredTitle => 'Update needed';

  @override
  String get updateRequiredBody =>
      'This version is no longer supported. You can still export a backup.';

  @override
  String get exportBackup => 'Export backup';

  @override
  String get entryNewTransaction => 'New transaction';

  @override
  String get entryEnter => 'Enter';

  @override
  String get entryOpenCalculator => 'Open calculator';

  @override
  String get entryDelete => 'Delete';

  @override
  String get entryDecimalPoint => 'Decimal point';

  @override
  String get calcTitle => 'Calculator';

  @override
  String get calcSet => 'Set';

  @override
  String calcSetAmount(String amount) {
    return 'Set $amount';
  }

  @override
  String get calcCheckSum => 'Check the sum';

  @override
  String get calcClear => 'Clear';

  @override
  String get calcBack => 'Back to keypad';

  @override
  String get detailsDescription => 'Description';

  @override
  String detailsCategory(String name) {
    return 'Category: $name. Change';
  }

  @override
  String get chooseCategory => 'Choose category';

  @override
  String get closeCategories => 'Close categories';

  @override
  String get detailsBackToAmount => 'Back to amount';

  @override
  String detailsAmountTap(String amount) {
    return 'Amount $amount. Tap to change';
  }

  @override
  String get addExpenseAction => 'Add expense';

  @override
  String get addIncomeAction => 'Add income';

  @override
  String get addTransferAction => 'Add transfer';

  @override
  String get noCategory => 'No category';

  @override
  String todayAt(String time) {
    return 'Today, $time';
  }

  @override
  String dayAt(String date, String time) {
    return '$date, $time';
  }

  @override
  String get calcPlus => 'Plus';

  @override
  String get calcMinus => 'Minus';

  @override
  String get calcMultiply => 'Multiply';

  @override
  String get calcDivide => 'Divide';

  @override
  String get calcEquals => 'Equals';

  @override
  String get calcOpenBracket => 'Open bracket';

  @override
  String get calcCloseBracket => 'Close bracket';

  @override
  String get rangeToday => 'Today';

  @override
  String get rangeYesterday => 'Yesterday';

  @override
  String get rangeThisWeek => 'This week';

  @override
  String get rangeThisMonth => 'This month';

  @override
  String rangeAria(String range) {
    return 'Dates: $range. Change';
  }

  @override
  String get rangeSheetTitle => 'Choose dates';

  @override
  String get rangePickEnd => 'Now tap the last day';

  @override
  String get rangePickStart => 'Tap a start day';

  @override
  String rangeApply(String range) {
    return 'Show $range';
  }

  @override
  String rangeNotYet(String date) {
    return '$date, not yet';
  }

  @override
  String get prevMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get notificationsLabel => 'Notifications';

  @override
  String get openMenu => 'Open menu';

  @override
  String get closeMenu => 'Close menu';

  @override
  String get menuTitle => 'Menu';

  @override
  String get menuBudgets => 'Budgets';

  @override
  String get menuLoans => 'Loans';

  @override
  String get menuJewelry => 'Jewelry';

  @override
  String get menuInsights => 'Insights';

  @override
  String get menuCategories => 'Categories';

  @override
  String get menuPlanned => 'Planned';

  @override
  String get menuImport => 'Import';

  @override
  String get menuZakat => 'Zakat';

  @override
  String get menuDarkMode => 'Dark mode';

  @override
  String get menuHideAmounts => 'Hide amounts';

  @override
  String get menuNavLabelSelectedOnly => 'Show nav label on selected';

  @override
  String get menuCurrency => 'Currency';

  @override
  String get menuLanguage => 'Language';

  @override
  String get menuAllSettings => 'All settings';

  @override
  String get languageName => 'English';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String cashflow(String amount) {
    return 'Cashflow $amount';
  }

  @override
  String get amountsShownHint => 'Amounts shown. Tap the card to hide them';

  @override
  String get amountsHiddenHint => 'Amounts hidden. Tap the card to show them';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get menuCupertinoStyle => 'iOS style';

  @override
  String get tabToday => 'Today';

  @override
  String get mobileWalletsAndCash => 'Mobile wallets and cash';

  @override
  String get banksAndCards => 'Banks and cards';

  @override
  String get tapACard => 'Tap a card';

  @override
  String get inWallet => 'In wallet';

  @override
  String get personal => 'Personal';

  @override
  String get addBalance => 'Add balance';

  @override
  String get netWorth => 'Net worth';

  @override
  String get netWorthSubtitle =>
      'Cash and accounts, minus card dues, plus wealth';

  @override
  String get moneyLinkSubtitle => 'Wallets, cash, banks and cards';

  @override
  String get addAsset => 'Add asset';

  @override
  String get wealth => 'Wealth';

  @override
  String get goldRateLabel => 'Gold rate 10 AM';

  @override
  String get addType => 'Add type';

  @override
  String get savingsAndLoans => 'Savings and loans';

  @override
  String get planNewList => 'New list';

  @override
  String get planAll => 'All';

  @override
  String get planSearch => 'Search';

  @override
  String get planMonthView => 'Month view';

  @override
  String get planHelp => 'Help';

  @override
  String get planFilter => 'Filter';

  @override
  String get planHints => 'Hints';

  @override
  String get planClear => 'Clear';

  @override
  String get planTagOverdue => 'Overdue';

  @override
  String get planTagBill => 'Bill';

  @override
  String get planTagList => 'List';

  @override
  String get planTagGoal => 'Goal';

  @override
  String planBudgetsPrefix(int onTrack) {
    return 'Budgets: $onTrack on track, ';
  }

  @override
  String planBudgetsOver(int over) {
    return '$over over';
  }

  @override
  String upcomingCount(int count) {
    return '$count upcoming';
  }

  @override
  String overdueCount(int count) {
    return '$count overdue';
  }

  @override
  String inExpenses(String amount) {
    return '$amount in expenses';
  }

  @override
  String get payAction => 'Pay';

  @override
  String get paidRecordIt => 'Paid, record it';

  @override
  String get remindMeLater => 'Not now? Remind me';

  @override
  String get skipThisMonth => 'Skip this month';

  @override
  String get payFrom => 'Pay from';

  @override
  String get goldLabel => 'Gold';

  @override
  String get diamondLabel => 'Diamond';

  @override
  String get bronzeLabel => 'Bronze';

  @override
  String get loansLabel => 'Loans';

  @override
  String get dpsSavingsLabel => 'DPS savings';

  @override
  String itemCountLabel(int count) {
    return '$count items';
  }

  @override
  String worthLabel(String amount) {
    return 'Worth $amount';
  }

  @override
  String get dueNowLabel => 'Due now';

  @override
  String get backAction => 'Back';

  @override
  String get deleteAction => 'Delete';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get confirmDeleteTitle => 'Delete transaction?';

  @override
  String get confirmDeleteBody =>
      'This removes the transaction and updates your account balance.';

  @override
  String get transactionNotFound => 'Transaction not found.';

  @override
  String get correctBalance => 'Correct balance';

  @override
  String get newBalanceLabel => 'Actual balance';

  @override
  String get archiveAccount => 'Archive account';

  @override
  String get unarchiveAccount => 'Unarchive account';

  @override
  String get incomeThisMonth => 'Income this month';

  @override
  String get spentThisMonth => 'Spent this month';

  @override
  String get transactionsHeading => 'Transactions';

  @override
  String get transferIn => 'Transfer in';

  @override
  String get transferOut => 'Transfer out';

  @override
  String fromAccountTitle(String name) {
    return 'From $name';
  }

  @override
  String toAccountTitle(String name) {
    return 'To $name';
  }

  @override
  String get archivedBadge => 'Archived';

  @override
  String get accountNotFound => 'Account not found.';

  @override
  String get menuClassicMoneyView => 'Classic Money view';

  @override
  String get classicAvailable => 'Available';

  @override
  String get classicAvailableSubtitle => 'Bank, wallets and cash';

  @override
  String get classicCardOwed => 'Card owed';

  @override
  String get classicAccounts => 'Accounts';

  @override
  String get classicSavings => 'Savings';

  @override
  String get classicNoDue => 'No dues';

  @override
  String get classicOwedLabel => 'Owed';

  @override
  String get newLoan => 'New loan';

  @override
  String get peopleOweYou => 'People owe you';

  @override
  String get youOwe => 'You owe';

  @override
  String peopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String get loanDirectionLent => 'I lent';

  @override
  String get loanDirectionBorrowed => 'I borrowed';

  @override
  String get loanOwesYou => 'owes you';

  @override
  String get loanYouOwe => 'you owe';

  @override
  String get loanYouBorrowed => 'You borrowed';

  @override
  String loanOverdueDays(int days) {
    return 'Overdue $days days';
  }

  @override
  String loanDueDate(String date) {
    return 'Due $date';
  }

  @override
  String get loanNoDueDate => 'No due date';

  @override
  String get loanSettled => 'Settled';

  @override
  String loanPaidBackProgress(String paid, String total) {
    return '$paid of $total paid back';
  }

  @override
  String loanRepaidProgress(String paid, String total) {
    return '$paid of $total repaid';
  }

  @override
  String get loanNothingPaid => 'Nothing paid back yet';

  @override
  String get loanRecordPayment => 'Record payment';

  @override
  String get loanPayBack => 'Pay back';

  @override
  String get loanPersonName => 'Person name';

  @override
  String get loanDueDateOptional => 'Due date (optional)';

  @override
  String get loanNoteOptional => 'Note (optional)';

  @override
  String get loanPaymentAmount => 'Payment amount';

  @override
  String get noLoansYet => 'No loans recorded yet.';

  @override
  String get loansSubtitleEmpty => 'Tap to track lent & borrowed';

  @override
  String loansSubtitleSummary(int lent, int borrowed) {
    return '$lent lent, $borrowed borrowed';
  }

  @override
  String get deleteLoanTitle => 'Delete loan?';

  @override
  String get deleteLoanBody => 'This removes the loan record.';

  @override
  String budgetLeft(String amount) {
    return '$amount left';
  }

  @override
  String budgetOverBy(String amount) {
    return 'Over by $amount';
  }

  @override
  String budgetOf(String spent, String limit) {
    return '$spent of $limit';
  }

  @override
  String budgetOfShort(String limit) {
    return 'of $limit';
  }

  @override
  String budgetPace(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left.',
      one: '1 day left.',
    );
    return '$_temp0 $amount a day keeps you on plan.';
  }

  @override
  String budgetOverPace(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left.',
      one: '1 day left.',
    );
    return '$_temp0 Over budget by $amount.';
  }

  @override
  String get budgetAddAction => 'Add budget';

  @override
  String get budgetEditAction => 'Edit budget';

  @override
  String get budgetMonthlyLimit => 'Monthly limit';

  @override
  String get budgetNoBudgetsYet =>
      'No category budgets yet. Add one to track monthly limits.';

  @override
  String get goalsAndReserved => 'Goals and reserved money';

  @override
  String get newGoal => 'New goal';

  @override
  String goalProgressAria(int percent) {
    return '$percent% of goal saved';
  }

  @override
  String get goalNameLabel => 'Goal name';

  @override
  String get goalTargetLabel => 'Target amount';

  @override
  String get goalSavedLabel => 'Saved so far';

  @override
  String get goalAddContribution => 'Add to goal';

  @override
  String get goalContributionAmount => 'Contribution amount';

  @override
  String get goalColorLabel => 'Card colour';

  @override
  String get noGoalsYet => 'No goals yet. Tap + to reserve money.';

  @override
  String get errorChooseCategory => 'Choose a category.';

  @override
  String get plannedPaymentsTitle => 'Planned payments';

  @override
  String get plannedOverdue => 'Overdue';

  @override
  String plannedRestOfMonth(String month) {
    return 'Rest of $month';
  }

  @override
  String get plannedEveryMonth => 'Every month';

  @override
  String get plannedComingUp => 'Coming up';

  @override
  String get plannedDoneThisMonth => 'Done this month';

  @override
  String get plannedTodayShort => 'TODAY';

  @override
  String plannedDaysLate(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days late',
      one: '1 day late',
    );
    return '$_temp0';
  }

  @override
  String get plannedAsksToConfirm => 'asks to confirm';

  @override
  String get plannedRecordsItself => 'records itself';

  @override
  String get plannedPaidStamp => 'PAID';

  @override
  String get plannedPaidLabel => 'Paid';

  @override
  String plannedPaidFrom(String account) {
    return 'Paid from $account';
  }

  @override
  String get plannedPlanAPayment => '+ Plan a payment';

  @override
  String get plannedNoPayments => 'No planned payments yet.';

  @override
  String get scheduleTitle => 'Schedule a payment';

  @override
  String get scheduleDateLabel => 'Date';

  @override
  String get scheduleTimeLabel => 'Time';

  @override
  String get scheduleRepeatLabel => 'Repeat';

  @override
  String get repeatOnce => 'Once';

  @override
  String get repeatDaily => 'Daily';

  @override
  String get repeatWeekly => 'Weekly';

  @override
  String get repeatMonthly => 'Monthly';

  @override
  String scheduleNextThree(String dates) {
    return 'Next three: $dates';
  }

  @override
  String get scheduleRemindMe => 'Remind me';

  @override
  String get remindAtDueTime => 'At due time';

  @override
  String get remindOneDayBefore => '1 day before';

  @override
  String get remindOneHourBefore => '1 hour before';

  @override
  String get scheduleWhenDue => 'When it\'s due';

  @override
  String get scheduleAskConfirm => 'Ask me to confirm';

  @override
  String get scheduleAskConfirmSub =>
      'A popup lets you pay, change the amount or reschedule.';

  @override
  String get scheduleAutoRecord => 'Record it automatically';

  @override
  String get scheduleAutoRecordSub =>
      'Good for fixed amounts like rent. You can still undo.';

  @override
  String get scheduleSubmit => 'Schedule payment';

  @override
  String get scheduleSubmitMonthly => 'Schedule monthly payment';

  @override
  String get errorMissingPaymentTitle => 'Enter a title for this payment.';

  @override
  String get duePopupDialogLabel => 'Payment due';

  @override
  String dueNowWithTime(String time) {
    return 'Due now, $time';
  }

  @override
  String get dueLess => 'Less';

  @override
  String get dueMore => 'More';

  @override
  String get dueAmountTapHint => 'Amount, tap to change';

  @override
  String get dueInOneHour => 'In 1 hour';

  @override
  String get dueTonightTen => 'Tonight 10';

  @override
  String get dueTomorrow => 'Tomorrow';

  @override
  String get duePickDate => 'Pick…';

  @override
  String get quickAddTrigger => 'Quick add (e.g. bazar 1240 bkash)';

  @override
  String get quickAddHint => 'bazar 1240 bkash';

  @override
  String get quickAddLabel => 'Quick add';

  @override
  String get quickAddWillSaveAs => 'Will be saved as';

  @override
  String get quickAddFor => 'For';

  @override
  String get quickAddFrom => 'From';

  @override
  String get quickAddWhen => 'When';

  @override
  String get quickAddNow => 'Now';

  @override
  String get quickAddTapHint =>
      'Tap any part to change it. Press Enter to save.';

  @override
  String get quickAddExamplesHeader => 'You can also write';

  @override
  String get quickAddBanglaWorks => 'Bangla works';

  @override
  String get quickAddOpenFullEntry => 'Open full entry with keypad';

  @override
  String get notepadTitle => 'Notepad';

  @override
  String get notepadTabNote => 'Note';

  @override
  String get notepadTabBuyingList => 'Buying list';

  @override
  String get notepadDefaultTitle => 'Bazar';

  @override
  String get notepadTitleLabel => 'Note title';

  @override
  String get notepadItemsLabel => 'Items, one per line: name, then price';

  @override
  String get notepadNoPrice => 'no price';

  @override
  String get notepadHint =>
      'One item per line, price at the end. \"12 x 13\" multiplies. বাংলা সংখ্যাও চলবে।';

  @override
  String notepadItemTotalCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items total',
      one: '1 item total',
    );
    return '$_temp0';
  }

  @override
  String get notepadSaveAsExpense => 'Save as expense';

  @override
  String get noteSaveTitle => 'Save as expense';

  @override
  String get noteSavePaidFrom => 'Paid from';

  @override
  String get noteSaveDescription => 'Description, from your note';

  @override
  String noteSaveConfirm(String amount, String account) {
    return 'Save $amount from $account';
  }

  @override
  String get buyingListTitle => 'Monthly bazar';

  @override
  String get buyingListSubtitle => 'Shopping checklist';

  @override
  String buyingListProgress(int done, int total) {
    return '$done of $total bought';
  }

  @override
  String get buyingListAddItem => '+ Add item';

  @override
  String get buyingListAddItemTitle => 'Add item';

  @override
  String get buyingListItemName => 'Item name';

  @override
  String get buyingListUnitPrice => 'Unit price';

  @override
  String get buyingListUnit => 'Unit (optional)';

  @override
  String get buyingListQty => 'Quantity';

  @override
  String get buyingListInCart => 'In cart';

  @override
  String buyingListPlanned(String amount) {
    return 'Planned $amount';
  }

  @override
  String buyingListDoneSaving(String amount) {
    return 'Done shopping, save $amount';
  }

  @override
  String get buyingListUntickedHint => 'Unticked items move to your next list';

  @override
  String get buyingListErrorName => 'Enter an item name.';

  @override
  String get buyingListDecreaseQty => 'Decrease quantity';

  @override
  String get buyingListIncreaseQty => 'Increase quantity';

  @override
  String get buyingListEmpty => 'No items in your buying list yet.';

  @override
  String get jewelryTitle => 'Jewelry';

  @override
  String get jewelryAdd => 'Add jewelry';

  @override
  String get jewelryEdit => 'Edit';

  @override
  String get jewelryTotalGold => 'Total gold';

  @override
  String jewelryAcrossItems(String grams, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$grams g across $_temp0';
  }

  @override
  String get jewelryMarketValue => 'Market value';

  @override
  String get jewelryIfSoldToday => 'If sold today';

  @override
  String get jewelryUnitVori => 'Vori';

  @override
  String get jewelryUnitGram => 'g';

  @override
  String get jewelryUnitTola => 'Tola';

  @override
  String get jewelryVoriLabel => 'Vori';

  @override
  String get jewelryAnaLabel => 'Ana';

  @override
  String get jewelryRatiLabel => 'Rati';

  @override
  String get jewelryWeightGrams => 'Grams';

  @override
  String get jewelryGoldRate => 'Gold rate';

  @override
  String get jewelryRatePerGram => '24K rate per gram';

  @override
  String jewelryRatePerVori(String amount) {
    return '$amount / vori';
  }

  @override
  String get jewelryUpdateRates => 'Update rates';

  @override
  String get jewelryMetalGold => 'Gold';

  @override
  String get jewelryMetalSilver => 'Silver';

  @override
  String get jewelryMetalOther => 'Other';

  @override
  String get jewelryPurityLabel => 'Purity';

  @override
  String get jewelryNameLabel => 'Item name';

  @override
  String get jewelryStoneWeight => 'Stone weight (g)';

  @override
  String get jewelryLocationLabel => 'Kept at (optional)';

  @override
  String get jewelryPurchasePrice => 'Price paid (optional)';

  @override
  String get jewelryMakingCharge => 'Making charge (optional)';

  @override
  String get jewelryNotesLabel => 'Notes (optional)';

  @override
  String get jewelryWorthToday => 'Worth today';

  @override
  String get jewelryPricePaid => 'Price paid';

  @override
  String get jewelryMakingChargeRow => 'Making charge';

  @override
  String get jewelryLocationRow => 'Location';

  @override
  String get jewelryDeleteTitle => 'Delete jewelry?';

  @override
  String get jewelryDeleteBody => 'This removes the item from your holdings.';

  @override
  String get jewelryUnitConverter => 'Unit converter';

  @override
  String get jewelryEmpty =>
      'No jewelry recorded yet. Tap + to add gold or silver.';

  @override
  String get jewelryErrorName => 'Enter a name for the jewelry.';

  @override
  String get jewelryErrorWeight => 'Enter a valid weight greater than zero.';

  @override
  String jewelryBelongsTo(String owner) {
    return 'Belongs to $owner';
  }

  @override
  String jewelryPlusGold(String weight) {
    return 'plus $weight of gold';
  }

  @override
  String get jewelryWeightModeVori => 'Vori / Ana / Rati';

  @override
  String get jewelryWeightModeGram => 'Grams';

  @override
  String get jewelrySilverLabel => 'Silver';

  @override
  String get ownerHousehold => 'Household';

  @override
  String get ownerSelf => 'Self';

  @override
  String get ownerWife => 'Wife';

  @override
  String get ownerMother => 'Mother';

  @override
  String get jewelryNoteRow => 'Notes';

  @override
  String get backupTitle => 'Backup and data';

  @override
  String get backupLastLabel => 'Last backup';

  @override
  String get backupNever => 'No backup created yet';

  @override
  String get backupLocalEncrypted => 'Local JSON backup ready';

  @override
  String get backupNow => 'Back up now';

  @override
  String get backupRestore => 'Restore';

  @override
  String get backupAutoLabel => 'Automatic backup';

  @override
  String get backupAutoSub => 'Save a local copy on this device';

  @override
  String get backupEncryptLabel => 'Encrypt with a password';

  @override
  String get backupEncryptSub => 'Needed to restore on a new phone';

  @override
  String get backupFrequencyLabel => 'How often';

  @override
  String get backupDaily => 'Daily';

  @override
  String get backupWeekly => 'Weekly';

  @override
  String get backupFilesHeader => 'Files';

  @override
  String get backupSaveFile => 'Save backup file';

  @override
  String get backupSaveFileSub =>
      'One file with all ledgers, loans, plans & jewelry';

  @override
  String get backupRestoreFile => 'Restore from file';

  @override
  String get backupRestoreFileSub => 'From this app or a copy you saved';

  @override
  String get backupImportOther => 'Import from another app';

  @override
  String get backupImportOtherSub => 'Monefy, Ivy Wallet, any CSV';

  @override
  String get backupExportCsv => 'Export CSV';

  @override
  String get backupExportCsvSub => 'Transactions table for Excel or sheets';

  @override
  String get backupPasswordHint => 'Backup password (optional)';

  @override
  String get backupPasteJsonHint => 'Paste backup JSON here';

  @override
  String backupRestoredCount(int count) {
    return 'Restored $count transactions';
  }

  @override
  String backupCreatedDone(int count) {
    return 'Backup ready ($count chars)';
  }

  @override
  String get backupErrorInvalid =>
      'Could not read backup. Check JSON or password.';

  @override
  String get importTitle => 'Import data';

  @override
  String importStepProgress(int step) {
    return 'Step $step of 3';
  }

  @override
  String get importHeading => 'Where is your data coming from?';

  @override
  String get importSubtitle =>
      'Pick the app you used before. Columns and categories are matched for you.';

  @override
  String get importUndoPromise =>
      'Nothing you have now is changed, and you can undo the whole import later.';

  @override
  String importContinueWith(String app) {
    return 'Continue with $app';
  }

  @override
  String get importPasteCsvLabel => 'Choose a CSV file';

  @override
  String get importPreviewButton => 'Preview import';

  @override
  String get importPreviewTitle => 'Preview import';

  @override
  String importFoundRows(int count, int dups) {
    return '$count rows ready, $dups duplicates';
  }

  @override
  String get importDuplicateBadge => 'Duplicate';

  @override
  String get importSkipDuplicates => 'Skip duplicates';

  @override
  String importCommitAction(int count) {
    return 'Import $count transactions';
  }

  @override
  String get importHistoryTitle => 'Recent imports';

  @override
  String get importUndoBatch => 'Undo';

  @override
  String get importNoRows => 'No valid rows found in CSV.';

  @override
  String get updateWhatsNew => 'What\'s new';

  @override
  String get updateOptionalTitle => 'Update available';

  @override
  String get updateBlockedTitle => 'This version is blocked';

  @override
  String get updateSafeNote =>
      'Your transactions, accounts and jewelry records stay on this phone and carry over.';

  @override
  String get updateInstallAction => 'Update now';

  @override
  String get updateLaterAction => 'Later';

  @override
  String get insightsTitle => 'Insights';

  @override
  String get insightsHealthScore => 'Health score';

  @override
  String get insightsHealthSummary =>
      'Savings rate, budget discipline, and emergency reserves this month.';

  @override
  String get insightsSpendingByDay => 'Spending by day';

  @override
  String get insightsDarkerMore => 'Darker means more';

  @override
  String get insightsWhereItWent => 'Where it went';

  @override
  String get insightsNoSpend => 'No expenses recorded this month yet.';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String categoriesExpenseTab(int count) {
    return 'Expense, $count';
  }

  @override
  String categoriesIncomeTab(int count) {
    return 'Income, $count';
  }

  @override
  String get categoriesSpentBudget => 'Spent / budget';

  @override
  String get categoriesNoBudget => 'No budget';

  @override
  String get categoriesNewButton => '+ New category';

  @override
  String get categoriesNewTitle => 'New category';

  @override
  String get categoriesNameEn => 'English name';

  @override
  String get categoriesNameBn => 'Bangla name';

  @override
  String get categoriesErrorName => 'Enter a category name.';

  @override
  String get zakatTitle => 'Zakat';

  @override
  String get zakatEstimatedDue => 'Estimated Zakat (2.5%)';

  @override
  String get zakatAboveNisab => 'Above nisab';

  @override
  String get zakatBelowNisab => 'Below nisab';

  @override
  String get zakatGoldNisab => 'Gold (7.5 tola)';

  @override
  String get zakatSilverNisab => 'Silver (52.5 tola)';

  @override
  String get zakatCashAndBank => 'Cash & bank';

  @override
  String get zakatGoldAndSilver => 'Gold & silver';

  @override
  String get zakatLoansReceivable => 'Loans owed to you';

  @override
  String get zakatLessDebts => 'Less short-term debts';

  @override
  String get zakatNetWealth => 'Net zakatable wealth';

  @override
  String get zakatNisabThreshold => 'Nisab threshold';

  @override
  String get zakatPayAction => 'Record Zakat payment';

  @override
  String get smsInboxTitle => 'From your SMS';

  @override
  String get smsPasteAction => 'Paste SMS';

  @override
  String get smsPasteHint => 'Paste a bKash, Nagad, or bank SMS alert';

  @override
  String get smsSenderLabel => 'Sender (optional)';

  @override
  String get smsSwipeHint => 'Swipe right to save, left to ignore';

  @override
  String get smsIgnoreAction => 'Ignore';

  @override
  String get smsEditAction => 'Edit';

  @override
  String get smsEmptyTitle => 'No pending SMS messages';

  @override
  String get smsEmptyBody =>
      'Paste a bank or wallet SMS anytime. Everything is parsed on-device.';

  @override
  String get smsSavedAsHeader => 'Saved as';

  @override
  String get smsPaidTo => 'Paid to';

  @override
  String get smsReceivedFrom => 'From';

  @override
  String get smsParseError => 'Could not find an amount in that SMS.';

  @override
  String smsOfTotal(int index, int total) {
    return '$index of $total';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsCustomize => 'Customize';

  @override
  String get settingsCustomizeSub => 'Theme, colors, icons';

  @override
  String get settingsBackupSub => 'JSON backup & CSV export';

  @override
  String get settingsGroupLanguageMoney => 'Language and money';

  @override
  String get settingsBanglaNumerals => 'Bangla numerals';

  @override
  String get settingsBanglaNumeralsSub => 'Show ১,২৩৪ instead of 1,234';

  @override
  String get settingsMainCurrency => 'Main currency';

  @override
  String get settingsGroupPrivacy => 'Privacy';

  @override
  String get settingsHideOnOpen => 'Hide amounts on open';

  @override
  String get settingsHideOnOpenSub => 'Tap a card to reveal only its amounts';

  @override
  String get settingsGroupAutomation => 'Automation';

  @override
  String get settingsSmsInbox => 'SMS inbox';

  @override
  String get settingsSmsInboxSub =>
      'Parse bKash, Nagad and bank alerts on-device';

  @override
  String get settingsGroupOrganize => 'Organize';

  @override
  String settingsCategoriesSub(int expense, int income) {
    return '$expense expense, $income income';
  }

  @override
  String get settingsGroupData => 'Your data';

  @override
  String get customizeTitle => 'Customize';

  @override
  String get customizeTheme => 'Theme';

  @override
  String get customizeThemeAuto => 'Auto';

  @override
  String get customizeThemeLight => 'Light';

  @override
  String get customizeThemeDark => 'Dark';

  @override
  String get customizePureBlack => 'Pure black in dark mode';

  @override
  String get customizePureBlackSub => 'Saves battery on AMOLED screens';

  @override
  String get customizeIconStyle => 'Category icon style';

  @override
  String get customizeClassic => 'Classic';

  @override
  String get customizeSimple => 'Simple';

  @override
  String get customizeAccentColor => 'Accent color';

  @override
  String get customizeMoreColors => 'More colors';

  @override
  String get customizeLedgerLines => 'Ledger lines';

  @override
  String get customizeLedgerLinesSub => 'Ruled paper behind lists';

  @override
  String get customizeShowPaisa => 'Show paisa';

  @override
  String get customizeShowPaisaSub => 'Amounts like ৳ 1,240.00';

  @override
  String get customizeNumberStyle => 'Number style';

  @override
  String get customizeMoneyTabStyle => 'Money tab style';

  @override
  String get customizeMoneyTabSub => 'How accounts, gold and loans are shown';

  @override
  String get customizeClassicSub => 'One ledger list';

  @override
  String get customizeModern => 'Modern';

  @override
  String get customizeModernSub => 'Boxes and cards';

  @override
  String get customizeNavbarStyle => 'Navbar style';

  @override
  String get customizeNavbarStyleSub =>
      'Choose floating capsule or Ivy-style docked bar';

  @override
  String get customizeNavbarClassicSub => 'Home, +, Money bar';

  @override
  String get customizeNavbarModernSub => 'Floating capsule + button';

  @override
  String get notificationsEmptyTitle => 'All caught up';

  @override
  String get notificationsEmptySub =>
      'Due bills, budget warnings, pending SMS and backup reminders appear here.';

  @override
  String get notificationsOverdueBill => 'Overdue bill';

  @override
  String get notificationsDueBill => 'Due bill';

  @override
  String get notificationsBudgetNear => 'Near budget limit';

  @override
  String get notificationsBudgetOver => 'Over budget';

  @override
  String notificationsPendingSms(int count) {
    return '$count pending SMS to review';
  }

  @override
  String get notificationsBackupDue => 'Backup recommended';

  @override
  String get notificationsBackupDueSub =>
      'Back up your encrypted khata so nothing is lost.';

  @override
  String get settingsCheckUpdates => 'Check for updates';

  @override
  String get updateUpToDate => 'You are on the latest version';

  @override
  String get updateDownloading => 'Downloading update...';
}
