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
}
