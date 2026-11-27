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
  String get tabToday => 'Today';

  @override
  String get tabPlan => 'Plan';

  @override
  String get tabMoney => 'Money';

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
}
