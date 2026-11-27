import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Pocket Flow'**
  String get appName;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get tabPlan;

  /// No description provided for @tabMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get tabMoney;

  /// No description provided for @tabAssets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get tabAssets;

  /// No description provided for @closeAction.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeAction;

  /// No description provided for @addAction.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addAction;

  /// No description provided for @safeToSpendToday.
  ///
  /// In en, this message translates to:
  /// **'Safe to spend today'**
  String get safeToSpendToday;

  /// No description provided for @ofBudget.
  ///
  /// In en, this message translates to:
  /// **'of {amount}'**
  String ofBudget(Object amount);

  /// No description provided for @totalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total balance'**
  String get totalBalance;

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// No description provided for @reserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get reserved;

  /// No description provided for @free.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get free;

  /// No description provided for @ledger.
  ///
  /// In en, this message translates to:
  /// **'Ledger'**
  String get ledger;

  /// No description provided for @noTransactions.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded for this day yet.'**
  String get noTransactions;

  /// No description provided for @newExpense.
  ///
  /// In en, this message translates to:
  /// **'New expense'**
  String get newExpense;

  /// No description provided for @newIncome.
  ///
  /// In en, this message translates to:
  /// **'New income'**
  String get newIncome;

  /// No description provided for @newTransfer.
  ///
  /// In en, this message translates to:
  /// **'New transfer'**
  String get newTransfer;

  /// No description provided for @kindExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get kindExpense;

  /// No description provided for @kindIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get kindIncome;

  /// No description provided for @kindTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get kindTransfer;

  /// No description provided for @fieldAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get fieldAmount;

  /// No description provided for @fieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get fieldTitle;

  /// No description provided for @fieldAccount.
  ///
  /// In en, this message translates to:
  /// **'Pay with'**
  String get fieldAccount;

  /// No description provided for @fieldToAccount.
  ///
  /// In en, this message translates to:
  /// **'To account'**
  String get fieldToAccount;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @errorInvalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero.'**
  String get errorInvalidAmount;

  /// No description provided for @errorSameAccount.
  ///
  /// In en, this message translates to:
  /// **'Choose two different accounts.'**
  String get errorSameAccount;

  /// No description provided for @errorCurrencyMismatch.
  ///
  /// In en, this message translates to:
  /// **'The amount\'s currency must match the account\'s currency.'**
  String get errorCurrencyMismatch;

  /// No description provided for @addAccount.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get addAccount;

  /// No description provided for @fieldAccountName.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get fieldAccountName;

  /// No description provided for @fieldAccountType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get fieldAccountType;

  /// No description provided for @fieldOpeningBalance.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get fieldOpeningBalance;

  /// No description provided for @fieldAmountOwed.
  ///
  /// In en, this message translates to:
  /// **'Amount owed'**
  String get fieldAmountOwed;

  /// No description provided for @accountTypeBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get accountTypeBank;

  /// No description provided for @accountTypeWallet.
  ///
  /// In en, this message translates to:
  /// **'Mobile wallet'**
  String get accountTypeWallet;

  /// No description provided for @accountTypeCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get accountTypeCash;

  /// No description provided for @accountTypeCreditCard.
  ///
  /// In en, this message translates to:
  /// **'Credit card'**
  String get accountTypeCreditCard;

  /// No description provided for @accountTypeSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get accountTypeSavings;

  /// No description provided for @accountTypeGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get accountTypeGold;

  /// No description provided for @errorMissingName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name for the account.'**
  String get errorMissingName;

  /// No description provided for @noAccountsYet.
  ///
  /// In en, this message translates to:
  /// **'No accounts yet. Add one to start recording.'**
  String get noAccountsYet;

  /// No description provided for @errorMissingDestination.
  ///
  /// In en, this message translates to:
  /// **'Choose the account to transfer to.'**
  String get errorMissingDestination;

  /// No description provided for @planPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Planned payments, bills and goals will live here.'**
  String get planPlaceholder;

  /// No description provided for @assetsPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Net worth, gold, savings and loans will live here.'**
  String get assetsPlaceholder;

  /// No description provided for @moneyHeading.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get moneyHeading;

  /// No description provided for @moneySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Wallets, cash and banks, minus card dues'**
  String get moneySubtitle;

  /// No description provided for @updateRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Update needed'**
  String get updateRequiredTitle;

  /// No description provided for @updateRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'This version is no longer supported. You can still export a backup.'**
  String get updateRequiredBody;

  /// No description provided for @exportBackup.
  ///
  /// In en, this message translates to:
  /// **'Export backup'**
  String get exportBackup;

  /// No description provided for @entryNewTransaction.
  ///
  /// In en, this message translates to:
  /// **'New transaction'**
  String get entryNewTransaction;

  /// No description provided for @entryEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get entryEnter;

  /// No description provided for @entryOpenCalculator.
  ///
  /// In en, this message translates to:
  /// **'Open calculator'**
  String get entryOpenCalculator;

  /// No description provided for @entryDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get entryDelete;

  /// No description provided for @entryDecimalPoint.
  ///
  /// In en, this message translates to:
  /// **'Decimal point'**
  String get entryDecimalPoint;

  /// No description provided for @calcTitle.
  ///
  /// In en, this message translates to:
  /// **'Calculator'**
  String get calcTitle;

  /// No description provided for @calcSet.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get calcSet;

  /// No description provided for @calcSetAmount.
  ///
  /// In en, this message translates to:
  /// **'Set {amount}'**
  String calcSetAmount(String amount);

  /// No description provided for @calcCheckSum.
  ///
  /// In en, this message translates to:
  /// **'Check the sum'**
  String get calcCheckSum;

  /// No description provided for @calcClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get calcClear;

  /// No description provided for @calcBack.
  ///
  /// In en, this message translates to:
  /// **'Back to keypad'**
  String get calcBack;

  /// No description provided for @detailsDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get detailsDescription;

  /// No description provided for @detailsCategory.
  ///
  /// In en, this message translates to:
  /// **'Category: {name}. Change'**
  String detailsCategory(String name);

  /// No description provided for @chooseCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose category'**
  String get chooseCategory;

  /// No description provided for @closeCategories.
  ///
  /// In en, this message translates to:
  /// **'Close categories'**
  String get closeCategories;

  /// No description provided for @detailsBackToAmount.
  ///
  /// In en, this message translates to:
  /// **'Back to amount'**
  String get detailsBackToAmount;

  /// No description provided for @detailsAmountTap.
  ///
  /// In en, this message translates to:
  /// **'Amount {amount}. Tap to change'**
  String detailsAmountTap(String amount);

  /// No description provided for @addExpenseAction.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get addExpenseAction;

  /// No description provided for @addIncomeAction.
  ///
  /// In en, this message translates to:
  /// **'Add income'**
  String get addIncomeAction;

  /// No description provided for @addTransferAction.
  ///
  /// In en, this message translates to:
  /// **'Add transfer'**
  String get addTransferAction;

  /// No description provided for @noCategory.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get noCategory;

  /// No description provided for @todayAt.
  ///
  /// In en, this message translates to:
  /// **'Today, {time}'**
  String todayAt(String time);

  /// No description provided for @dayAt.
  ///
  /// In en, this message translates to:
  /// **'{date}, {time}'**
  String dayAt(String date, String time);

  /// No description provided for @calcPlus.
  ///
  /// In en, this message translates to:
  /// **'Plus'**
  String get calcPlus;

  /// No description provided for @calcMinus.
  ///
  /// In en, this message translates to:
  /// **'Minus'**
  String get calcMinus;

  /// No description provided for @calcMultiply.
  ///
  /// In en, this message translates to:
  /// **'Multiply'**
  String get calcMultiply;

  /// No description provided for @calcDivide.
  ///
  /// In en, this message translates to:
  /// **'Divide'**
  String get calcDivide;

  /// No description provided for @calcEquals.
  ///
  /// In en, this message translates to:
  /// **'Equals'**
  String get calcEquals;

  /// No description provided for @calcOpenBracket.
  ///
  /// In en, this message translates to:
  /// **'Open bracket'**
  String get calcOpenBracket;

  /// No description provided for @calcCloseBracket.
  ///
  /// In en, this message translates to:
  /// **'Close bracket'**
  String get calcCloseBracket;

  /// No description provided for @rangeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get rangeToday;

  /// No description provided for @rangeYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get rangeYesterday;

  /// No description provided for @rangeThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get rangeThisWeek;

  /// No description provided for @rangeThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get rangeThisMonth;

  /// No description provided for @rangeAria.
  ///
  /// In en, this message translates to:
  /// **'Dates: {range}. Change'**
  String rangeAria(String range);

  /// No description provided for @rangeSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose dates'**
  String get rangeSheetTitle;

  /// No description provided for @rangePickEnd.
  ///
  /// In en, this message translates to:
  /// **'Now tap the last day'**
  String get rangePickEnd;

  /// No description provided for @rangePickStart.
  ///
  /// In en, this message translates to:
  /// **'Tap a start day'**
  String get rangePickStart;

  /// No description provided for @rangeApply.
  ///
  /// In en, this message translates to:
  /// **'Show {range}'**
  String rangeApply(String range);

  /// No description provided for @rangeNotYet.
  ///
  /// In en, this message translates to:
  /// **'{date}, not yet'**
  String rangeNotYet(String date);

  /// No description provided for @prevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get prevMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @notificationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsLabel;

  /// No description provided for @openMenu.
  ///
  /// In en, this message translates to:
  /// **'Open menu'**
  String get openMenu;

  /// No description provided for @closeMenu.
  ///
  /// In en, this message translates to:
  /// **'Close menu'**
  String get closeMenu;

  /// No description provided for @menuTitle.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menuTitle;

  /// No description provided for @menuBudgets.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get menuBudgets;

  /// No description provided for @menuLoans.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get menuLoans;

  /// No description provided for @menuJewelry.
  ///
  /// In en, this message translates to:
  /// **'Jewelry'**
  String get menuJewelry;

  /// No description provided for @menuInsights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get menuInsights;

  /// No description provided for @menuCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get menuCategories;

  /// No description provided for @menuPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get menuPlanned;

  /// No description provided for @menuImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get menuImport;

  /// No description provided for @menuZakat.
  ///
  /// In en, this message translates to:
  /// **'Zakat'**
  String get menuZakat;

  /// No description provided for @menuDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get menuDarkMode;

  /// No description provided for @menuHideAmounts.
  ///
  /// In en, this message translates to:
  /// **'Hide amounts'**
  String get menuHideAmounts;

  /// No description provided for @menuNavLabelSelectedOnly.
  ///
  /// In en, this message translates to:
  /// **'Show nav label on selected'**
  String get menuNavLabelSelectedOnly;

  /// No description provided for @menuCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get menuCurrency;

  /// No description provided for @menuLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get menuLanguage;

  /// No description provided for @menuAllSettings.
  ///
  /// In en, this message translates to:
  /// **'All settings'**
  String get menuAllSettings;

  /// No description provided for @languageName.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageName;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @cashflow.
  ///
  /// In en, this message translates to:
  /// **'Cashflow {amount}'**
  String cashflow(String amount);

  /// No description provided for @amountsShownHint.
  ///
  /// In en, this message translates to:
  /// **'Amounts shown. Tap the card to hide them'**
  String get amountsShownHint;

  /// No description provided for @amountsHiddenHint.
  ///
  /// In en, this message translates to:
  /// **'Amounts hidden. Tap the card to show them'**
  String get amountsHiddenHint;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @menuCupertinoStyle.
  ///
  /// In en, this message translates to:
  /// **'iOS style'**
  String get menuCupertinoStyle;

  /// No description provided for @tabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabToday;

  /// No description provided for @mobileWalletsAndCash.
  ///
  /// In en, this message translates to:
  /// **'Mobile wallets and cash'**
  String get mobileWalletsAndCash;

  /// No description provided for @banksAndCards.
  ///
  /// In en, this message translates to:
  /// **'Banks and cards'**
  String get banksAndCards;

  /// No description provided for @tapACard.
  ///
  /// In en, this message translates to:
  /// **'Tap a card'**
  String get tapACard;

  /// No description provided for @inWallet.
  ///
  /// In en, this message translates to:
  /// **'In wallet'**
  String get inWallet;

  /// No description provided for @personal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get personal;

  /// No description provided for @addBalance.
  ///
  /// In en, this message translates to:
  /// **'Add balance'**
  String get addBalance;

  /// No description provided for @netWorth.
  ///
  /// In en, this message translates to:
  /// **'Net worth'**
  String get netWorth;

  /// No description provided for @netWorthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cash and accounts, minus card dues, plus wealth'**
  String get netWorthSubtitle;

  /// No description provided for @moneyLinkSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Wallets, cash, banks and cards'**
  String get moneyLinkSubtitle;

  /// No description provided for @addAsset.
  ///
  /// In en, this message translates to:
  /// **'Add asset'**
  String get addAsset;

  /// No description provided for @wealth.
  ///
  /// In en, this message translates to:
  /// **'Wealth'**
  String get wealth;

  /// No description provided for @goldRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Gold rate 10 AM'**
  String get goldRateLabel;

  /// No description provided for @addType.
  ///
  /// In en, this message translates to:
  /// **'Add type'**
  String get addType;

  /// No description provided for @savingsAndLoans.
  ///
  /// In en, this message translates to:
  /// **'Savings and loans'**
  String get savingsAndLoans;

  /// No description provided for @planNewList.
  ///
  /// In en, this message translates to:
  /// **'New list'**
  String get planNewList;

  /// No description provided for @planAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get planAll;

  /// No description provided for @planSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get planSearch;

  /// No description provided for @planMonthView.
  ///
  /// In en, this message translates to:
  /// **'Month view'**
  String get planMonthView;

  /// No description provided for @planHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get planHelp;

  /// No description provided for @planFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get planFilter;

  /// No description provided for @planHints.
  ///
  /// In en, this message translates to:
  /// **'Hints'**
  String get planHints;

  /// No description provided for @planClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get planClear;

  /// No description provided for @planTagOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get planTagOverdue;

  /// No description provided for @planTagBill.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get planTagBill;

  /// No description provided for @planTagList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get planTagList;

  /// No description provided for @planTagGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get planTagGoal;

  /// No description provided for @planBudgetsPrefix.
  ///
  /// In en, this message translates to:
  /// **'Budgets: {onTrack} on track, '**
  String planBudgetsPrefix(int onTrack);

  /// No description provided for @planBudgetsOver.
  ///
  /// In en, this message translates to:
  /// **'{over} over'**
  String planBudgetsOver(int over);

  /// No description provided for @upcomingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} upcoming'**
  String upcomingCount(int count);

  /// No description provided for @overdueCount.
  ///
  /// In en, this message translates to:
  /// **'{count} overdue'**
  String overdueCount(int count);

  /// No description provided for @inExpenses.
  ///
  /// In en, this message translates to:
  /// **'{amount} in expenses'**
  String inExpenses(String amount);

  /// No description provided for @payAction.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get payAction;

  /// No description provided for @paidRecordIt.
  ///
  /// In en, this message translates to:
  /// **'Paid, record it'**
  String get paidRecordIt;

  /// No description provided for @remindMeLater.
  ///
  /// In en, this message translates to:
  /// **'Not now? Remind me'**
  String get remindMeLater;

  /// No description provided for @skipThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Skip this month'**
  String get skipThisMonth;

  /// No description provided for @payFrom.
  ///
  /// In en, this message translates to:
  /// **'Pay from'**
  String get payFrom;

  /// No description provided for @goldLabel.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get goldLabel;

  /// No description provided for @diamondLabel.
  ///
  /// In en, this message translates to:
  /// **'Diamond'**
  String get diamondLabel;

  /// No description provided for @bronzeLabel.
  ///
  /// In en, this message translates to:
  /// **'Bronze'**
  String get bronzeLabel;

  /// No description provided for @loansLabel.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get loansLabel;

  /// No description provided for @dpsSavingsLabel.
  ///
  /// In en, this message translates to:
  /// **'DPS savings'**
  String get dpsSavingsLabel;

  /// No description provided for @itemCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String itemCountLabel(int count);

  /// No description provided for @worthLabel.
  ///
  /// In en, this message translates to:
  /// **'Worth {amount}'**
  String worthLabel(String amount);

  /// No description provided for @dueNowLabel.
  ///
  /// In en, this message translates to:
  /// **'Due now'**
  String get dueNowLabel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
