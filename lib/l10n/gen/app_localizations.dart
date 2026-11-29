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

  /// No description provided for @tabAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get tabAccounts;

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

  /// No description provided for @showMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get showMore;

  /// No description provided for @settingsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your setting. It stays on for this session.'**
  String get settingsSaveFailed;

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

  /// No description provided for @backAction.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backAction;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @confirmDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete transaction?'**
  String get confirmDeleteTitle;

  /// No description provided for @confirmDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the transaction and updates your account balance.'**
  String get confirmDeleteBody;

  /// No description provided for @transactionNotFound.
  ///
  /// In en, this message translates to:
  /// **'Transaction not found.'**
  String get transactionNotFound;

  /// No description provided for @correctBalance.
  ///
  /// In en, this message translates to:
  /// **'Correct balance'**
  String get correctBalance;

  /// No description provided for @newBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Actual balance'**
  String get newBalanceLabel;

  /// No description provided for @archiveAccount.
  ///
  /// In en, this message translates to:
  /// **'Archive account'**
  String get archiveAccount;

  /// No description provided for @unarchiveAccount.
  ///
  /// In en, this message translates to:
  /// **'Unarchive account'**
  String get unarchiveAccount;

  /// No description provided for @incomeThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Income this month'**
  String get incomeThisMonth;

  /// No description provided for @spentThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Spent this month'**
  String get spentThisMonth;

  /// No description provided for @transactionsHeading.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactionsHeading;

  /// No description provided for @transferIn.
  ///
  /// In en, this message translates to:
  /// **'Transfer in'**
  String get transferIn;

  /// No description provided for @transferOut.
  ///
  /// In en, this message translates to:
  /// **'Transfer out'**
  String get transferOut;

  /// No description provided for @fromAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String fromAccountTitle(String name);

  /// No description provided for @toAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'To {name}'**
  String toAccountTitle(String name);

  /// No description provided for @archivedBadge.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archivedBadge;

  /// No description provided for @accountNotFound.
  ///
  /// In en, this message translates to:
  /// **'Account not found.'**
  String get accountNotFound;

  /// No description provided for @menuClassicMoneyView.
  ///
  /// In en, this message translates to:
  /// **'Classic Money view'**
  String get menuClassicMoneyView;

  /// No description provided for @classicAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get classicAvailable;

  /// No description provided for @classicAvailableSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Bank, wallets and cash'**
  String get classicAvailableSubtitle;

  /// No description provided for @classicCardOwed.
  ///
  /// In en, this message translates to:
  /// **'Card owed'**
  String get classicCardOwed;

  /// No description provided for @classicAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get classicAccounts;

  /// No description provided for @classicSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get classicSavings;

  /// No description provided for @classicNoDue.
  ///
  /// In en, this message translates to:
  /// **'No dues'**
  String get classicNoDue;

  /// No description provided for @classicOwedLabel.
  ///
  /// In en, this message translates to:
  /// **'Owed'**
  String get classicOwedLabel;

  /// No description provided for @newLoan.
  ///
  /// In en, this message translates to:
  /// **'New loan'**
  String get newLoan;

  /// No description provided for @peopleOweYou.
  ///
  /// In en, this message translates to:
  /// **'People owe you'**
  String get peopleOweYou;

  /// No description provided for @youOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe'**
  String get youOwe;

  /// No description provided for @peopleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String peopleCount(int count);

  /// No description provided for @loanDirectionLent.
  ///
  /// In en, this message translates to:
  /// **'I lent'**
  String get loanDirectionLent;

  /// No description provided for @loanDirectionBorrowed.
  ///
  /// In en, this message translates to:
  /// **'I borrowed'**
  String get loanDirectionBorrowed;

  /// No description provided for @loanOwesYou.
  ///
  /// In en, this message translates to:
  /// **'owes you'**
  String get loanOwesYou;

  /// No description provided for @loanYouOwe.
  ///
  /// In en, this message translates to:
  /// **'you owe'**
  String get loanYouOwe;

  /// No description provided for @loanYouBorrowed.
  ///
  /// In en, this message translates to:
  /// **'You borrowed'**
  String get loanYouBorrowed;

  /// No description provided for @loanOverdueDays.
  ///
  /// In en, this message translates to:
  /// **'Overdue {days} days'**
  String loanOverdueDays(int days);

  /// No description provided for @loanDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String loanDueDate(String date);

  /// No description provided for @loanNoDueDate.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get loanNoDueDate;

  /// No description provided for @loanSettled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get loanSettled;

  /// No description provided for @loanPaidBackProgress.
  ///
  /// In en, this message translates to:
  /// **'{paid} of {total} paid back'**
  String loanPaidBackProgress(String paid, String total);

  /// No description provided for @loanRepaidProgress.
  ///
  /// In en, this message translates to:
  /// **'{paid} of {total} repaid'**
  String loanRepaidProgress(String paid, String total);

  /// No description provided for @loanNothingPaid.
  ///
  /// In en, this message translates to:
  /// **'Nothing paid back yet'**
  String get loanNothingPaid;

  /// No description provided for @loanRecordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get loanRecordPayment;

  /// No description provided for @loanPayBack.
  ///
  /// In en, this message translates to:
  /// **'Pay back'**
  String get loanPayBack;

  /// No description provided for @loanPersonName.
  ///
  /// In en, this message translates to:
  /// **'Person name'**
  String get loanPersonName;

  /// No description provided for @loanDueDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Due date (optional)'**
  String get loanDueDateOptional;

  /// No description provided for @loanNoteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get loanNoteOptional;

  /// No description provided for @loanPaymentAmount.
  ///
  /// In en, this message translates to:
  /// **'Payment amount'**
  String get loanPaymentAmount;

  /// No description provided for @noLoansYet.
  ///
  /// In en, this message translates to:
  /// **'No loans recorded yet.'**
  String get noLoansYet;

  /// No description provided for @loansSubtitleEmpty.
  ///
  /// In en, this message translates to:
  /// **'Tap to track lent & borrowed'**
  String get loansSubtitleEmpty;

  /// No description provided for @loansSubtitleSummary.
  ///
  /// In en, this message translates to:
  /// **'{lent} lent, {borrowed} borrowed'**
  String loansSubtitleSummary(int lent, int borrowed);

  /// No description provided for @deleteLoanTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete loan?'**
  String get deleteLoanTitle;

  /// No description provided for @deleteLoanBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the loan record.'**
  String get deleteLoanBody;

  /// No description provided for @budgetLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String budgetLeft(String amount);

  /// No description provided for @budgetOverBy.
  ///
  /// In en, this message translates to:
  /// **'Over by {amount}'**
  String budgetOverBy(String amount);

  /// No description provided for @budgetOf.
  ///
  /// In en, this message translates to:
  /// **'{spent} of {limit}'**
  String budgetOf(String spent, String limit);

  /// No description provided for @budgetOfShort.
  ///
  /// In en, this message translates to:
  /// **'of {limit}'**
  String budgetOfShort(String limit);

  /// No description provided for @budgetPace.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day left.} other{{days} days left.}} {amount} a day keeps you on plan.'**
  String budgetPace(int days, String amount);

  /// No description provided for @budgetOverPace.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day left.} other{{days} days left.}} Over budget by {amount}.'**
  String budgetOverPace(int days, String amount);

  /// No description provided for @budgetAddAction.
  ///
  /// In en, this message translates to:
  /// **'Add budget'**
  String get budgetAddAction;

  /// No description provided for @budgetEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit budget'**
  String get budgetEditAction;

  /// No description provided for @budgetMonthlyLimit.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit'**
  String get budgetMonthlyLimit;

  /// No description provided for @budgetNoBudgetsYet.
  ///
  /// In en, this message translates to:
  /// **'No category budgets yet. Add one to track monthly limits.'**
  String get budgetNoBudgetsYet;

  /// No description provided for @goalsAndReserved.
  ///
  /// In en, this message translates to:
  /// **'Goals and reserved money'**
  String get goalsAndReserved;

  /// No description provided for @newGoal.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get newGoal;

  /// No description provided for @goalProgressAria.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of goal saved'**
  String goalProgressAria(int percent);

  /// No description provided for @goalNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Goal name'**
  String get goalNameLabel;

  /// No description provided for @goalTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Target amount'**
  String get goalTargetLabel;

  /// No description provided for @goalSavedLabel.
  ///
  /// In en, this message translates to:
  /// **'Saved so far'**
  String get goalSavedLabel;

  /// No description provided for @goalAddContribution.
  ///
  /// In en, this message translates to:
  /// **'Add to goal'**
  String get goalAddContribution;

  /// No description provided for @goalContributionAmount.
  ///
  /// In en, this message translates to:
  /// **'Contribution amount'**
  String get goalContributionAmount;

  /// No description provided for @goalColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Card colour'**
  String get goalColorLabel;

  /// No description provided for @noGoalsYet.
  ///
  /// In en, this message translates to:
  /// **'No goals yet. Tap + to reserve money.'**
  String get noGoalsYet;

  /// No description provided for @errorChooseCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category.'**
  String get errorChooseCategory;

  /// No description provided for @plannedPaymentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Planned payments'**
  String get plannedPaymentsTitle;

  /// No description provided for @plannedOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get plannedOverdue;

  /// No description provided for @plannedRestOfMonth.
  ///
  /// In en, this message translates to:
  /// **'Rest of {month}'**
  String plannedRestOfMonth(String month);

  /// No description provided for @plannedEveryMonth.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get plannedEveryMonth;

  /// No description provided for @plannedComingUp.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get plannedComingUp;

  /// No description provided for @plannedDoneThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Done this month'**
  String get plannedDoneThisMonth;

  /// No description provided for @plannedTodayShort.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get plannedTodayShort;

  /// No description provided for @plannedDaysLate.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day late} other{{days} days late}}'**
  String plannedDaysLate(int days);

  /// No description provided for @plannedAsksToConfirm.
  ///
  /// In en, this message translates to:
  /// **'asks to confirm'**
  String get plannedAsksToConfirm;

  /// No description provided for @plannedRecordsItself.
  ///
  /// In en, this message translates to:
  /// **'records itself'**
  String get plannedRecordsItself;

  /// No description provided for @plannedPaidStamp.
  ///
  /// In en, this message translates to:
  /// **'PAID'**
  String get plannedPaidStamp;

  /// No description provided for @plannedPaidLabel.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get plannedPaidLabel;

  /// No description provided for @plannedPaidFrom.
  ///
  /// In en, this message translates to:
  /// **'Paid from {account}'**
  String plannedPaidFrom(String account);

  /// No description provided for @plannedPlanAPayment.
  ///
  /// In en, this message translates to:
  /// **'+ Plan a payment'**
  String get plannedPlanAPayment;

  /// No description provided for @plannedNoPayments.
  ///
  /// In en, this message translates to:
  /// **'No planned payments yet.'**
  String get plannedNoPayments;

  /// No description provided for @scheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule a payment'**
  String get scheduleTitle;

  /// No description provided for @scheduleDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get scheduleDateLabel;

  /// No description provided for @scheduleTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get scheduleTimeLabel;

  /// No description provided for @scheduleRepeatLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get scheduleRepeatLabel;

  /// No description provided for @repeatOnce.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get repeatOnce;

  /// No description provided for @repeatDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get repeatDaily;

  /// No description provided for @repeatWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get repeatWeekly;

  /// No description provided for @repeatMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get repeatMonthly;

  /// No description provided for @scheduleNextThree.
  ///
  /// In en, this message translates to:
  /// **'Next three: {dates}'**
  String scheduleNextThree(String dates);

  /// No description provided for @scheduleRemindMe.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get scheduleRemindMe;

  /// No description provided for @remindAtDueTime.
  ///
  /// In en, this message translates to:
  /// **'At due time'**
  String get remindAtDueTime;

  /// No description provided for @remindOneDayBefore.
  ///
  /// In en, this message translates to:
  /// **'1 day before'**
  String get remindOneDayBefore;

  /// No description provided for @remindOneHourBefore.
  ///
  /// In en, this message translates to:
  /// **'1 hour before'**
  String get remindOneHourBefore;

  /// No description provided for @scheduleWhenDue.
  ///
  /// In en, this message translates to:
  /// **'When it\'s due'**
  String get scheduleWhenDue;

  /// No description provided for @scheduleAskConfirm.
  ///
  /// In en, this message translates to:
  /// **'Ask me to confirm'**
  String get scheduleAskConfirm;

  /// No description provided for @scheduleAskConfirmSub.
  ///
  /// In en, this message translates to:
  /// **'A popup lets you pay, change the amount or reschedule.'**
  String get scheduleAskConfirmSub;

  /// No description provided for @scheduleAutoRecord.
  ///
  /// In en, this message translates to:
  /// **'Record it automatically'**
  String get scheduleAutoRecord;

  /// No description provided for @scheduleAutoRecordSub.
  ///
  /// In en, this message translates to:
  /// **'Good for fixed amounts like rent. You can still undo.'**
  String get scheduleAutoRecordSub;

  /// No description provided for @scheduleSubmit.
  ///
  /// In en, this message translates to:
  /// **'Schedule payment'**
  String get scheduleSubmit;

  /// No description provided for @scheduleSubmitMonthly.
  ///
  /// In en, this message translates to:
  /// **'Schedule monthly payment'**
  String get scheduleSubmitMonthly;

  /// No description provided for @errorMissingPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter a title for this payment.'**
  String get errorMissingPaymentTitle;

  /// No description provided for @duePopupDialogLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment due'**
  String get duePopupDialogLabel;

  /// No description provided for @dueNowWithTime.
  ///
  /// In en, this message translates to:
  /// **'Due now, {time}'**
  String dueNowWithTime(String time);

  /// No description provided for @dueLess.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get dueLess;

  /// No description provided for @dueMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get dueMore;

  /// No description provided for @dueAmountTapHint.
  ///
  /// In en, this message translates to:
  /// **'Amount, tap to change'**
  String get dueAmountTapHint;

  /// No description provided for @dueInOneHour.
  ///
  /// In en, this message translates to:
  /// **'In 1 hour'**
  String get dueInOneHour;

  /// No description provided for @dueTonightTen.
  ///
  /// In en, this message translates to:
  /// **'Tonight 10'**
  String get dueTonightTen;

  /// No description provided for @dueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get dueTomorrow;

  /// No description provided for @duePickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick…'**
  String get duePickDate;

  /// No description provided for @quickAddTrigger.
  ///
  /// In en, this message translates to:
  /// **'Quick add (e.g. bazar 1240 bkash)'**
  String get quickAddTrigger;

  /// No description provided for @quickAddHint.
  ///
  /// In en, this message translates to:
  /// **'bazar 1240 bkash'**
  String get quickAddHint;

  /// No description provided for @quickAddLabel.
  ///
  /// In en, this message translates to:
  /// **'Quick add'**
  String get quickAddLabel;

  /// No description provided for @quickAddWillSaveAs.
  ///
  /// In en, this message translates to:
  /// **'Will be saved as'**
  String get quickAddWillSaveAs;

  /// No description provided for @quickAddFor.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get quickAddFor;

  /// No description provided for @quickAddFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get quickAddFrom;

  /// No description provided for @quickAddWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get quickAddWhen;

  /// No description provided for @quickAddNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get quickAddNow;

  /// No description provided for @quickAddTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap any part to change it. Press Enter to save.'**
  String get quickAddTapHint;

  /// No description provided for @quickAddExamplesHeader.
  ///
  /// In en, this message translates to:
  /// **'You can also write'**
  String get quickAddExamplesHeader;

  /// No description provided for @quickAddBanglaWorks.
  ///
  /// In en, this message translates to:
  /// **'Bangla works'**
  String get quickAddBanglaWorks;

  /// No description provided for @quickAddOpenFullEntry.
  ///
  /// In en, this message translates to:
  /// **'Open full entry with keypad'**
  String get quickAddOpenFullEntry;

  /// No description provided for @notepadTitle.
  ///
  /// In en, this message translates to:
  /// **'Notepad'**
  String get notepadTitle;

  /// No description provided for @notepadTabNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get notepadTabNote;

  /// No description provided for @notepadTabBuyingList.
  ///
  /// In en, this message translates to:
  /// **'Buying list'**
  String get notepadTabBuyingList;

  /// No description provided for @notepadDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Bazar'**
  String get notepadDefaultTitle;

  /// No description provided for @notepadTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Note title'**
  String get notepadTitleLabel;

  /// No description provided for @notepadItemsLabel.
  ///
  /// In en, this message translates to:
  /// **'Items, one per line: name, then price'**
  String get notepadItemsLabel;

  /// No description provided for @notepadNoPrice.
  ///
  /// In en, this message translates to:
  /// **'no price'**
  String get notepadNoPrice;

  /// No description provided for @notepadHint.
  ///
  /// In en, this message translates to:
  /// **'One item per line, price at the end. \"12 x 13\" multiplies. বাংলা সংখ্যাও চলবে।'**
  String get notepadHint;

  /// No description provided for @notepadItemTotalCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item total} other{{count} items total}}'**
  String notepadItemTotalCount(int count);

  /// No description provided for @notepadSaveAsExpense.
  ///
  /// In en, this message translates to:
  /// **'Save as expense'**
  String get notepadSaveAsExpense;

  /// No description provided for @noteSaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Save as expense'**
  String get noteSaveTitle;

  /// No description provided for @noteSavePaidFrom.
  ///
  /// In en, this message translates to:
  /// **'Paid from'**
  String get noteSavePaidFrom;

  /// No description provided for @noteSaveDescription.
  ///
  /// In en, this message translates to:
  /// **'Description, from your note'**
  String get noteSaveDescription;

  /// No description provided for @noteSaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Save {amount} from {account}'**
  String noteSaveConfirm(String amount, String account);

  /// No description provided for @buyingListTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly bazar'**
  String get buyingListTitle;

  /// No description provided for @buyingListSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shopping checklist'**
  String get buyingListSubtitle;

  /// No description provided for @buyingListProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} bought'**
  String buyingListProgress(int done, int total);

  /// No description provided for @buyingListAddItem.
  ///
  /// In en, this message translates to:
  /// **'+ Add item'**
  String get buyingListAddItem;

  /// No description provided for @buyingListAddItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get buyingListAddItemTitle;

  /// No description provided for @buyingListItemName.
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get buyingListItemName;

  /// No description provided for @buyingListUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get buyingListUnitPrice;

  /// No description provided for @buyingListUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit (optional)'**
  String get buyingListUnit;

  /// No description provided for @buyingListQty.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get buyingListQty;

  /// No description provided for @buyingListInCart.
  ///
  /// In en, this message translates to:
  /// **'In cart'**
  String get buyingListInCart;

  /// No description provided for @buyingListPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned {amount}'**
  String buyingListPlanned(String amount);

  /// No description provided for @buyingListDoneSaving.
  ///
  /// In en, this message translates to:
  /// **'Done shopping, save {amount}'**
  String buyingListDoneSaving(String amount);

  /// No description provided for @buyingListUntickedHint.
  ///
  /// In en, this message translates to:
  /// **'Unticked items move to your next list'**
  String get buyingListUntickedHint;

  /// No description provided for @buyingListErrorName.
  ///
  /// In en, this message translates to:
  /// **'Enter an item name.'**
  String get buyingListErrorName;

  /// No description provided for @buyingListDecreaseQty.
  ///
  /// In en, this message translates to:
  /// **'Decrease quantity'**
  String get buyingListDecreaseQty;

  /// No description provided for @buyingListIncreaseQty.
  ///
  /// In en, this message translates to:
  /// **'Increase quantity'**
  String get buyingListIncreaseQty;

  /// No description provided for @buyingListEmpty.
  ///
  /// In en, this message translates to:
  /// **'No items in your buying list yet.'**
  String get buyingListEmpty;

  /// No description provided for @jewelryTitle.
  ///
  /// In en, this message translates to:
  /// **'Jewelry'**
  String get jewelryTitle;

  /// No description provided for @jewelryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add jewelry'**
  String get jewelryAdd;

  /// No description provided for @jewelryEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get jewelryEdit;

  /// No description provided for @jewelryTotalGold.
  ///
  /// In en, this message translates to:
  /// **'Total gold'**
  String get jewelryTotalGold;

  /// No description provided for @jewelryAcrossItems.
  ///
  /// In en, this message translates to:
  /// **'{grams} g across {count, plural, =1{1 item} other{{count} items}}'**
  String jewelryAcrossItems(String grams, int count);

  /// No description provided for @jewelryMarketValue.
  ///
  /// In en, this message translates to:
  /// **'Market value'**
  String get jewelryMarketValue;

  /// No description provided for @jewelryIfSoldToday.
  ///
  /// In en, this message translates to:
  /// **'If sold today'**
  String get jewelryIfSoldToday;

  /// No description provided for @jewelryUnitVori.
  ///
  /// In en, this message translates to:
  /// **'Vori'**
  String get jewelryUnitVori;

  /// No description provided for @jewelryUnitGram.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get jewelryUnitGram;

  /// No description provided for @jewelryUnitTola.
  ///
  /// In en, this message translates to:
  /// **'Tola'**
  String get jewelryUnitTola;

  /// No description provided for @jewelryVoriLabel.
  ///
  /// In en, this message translates to:
  /// **'Vori'**
  String get jewelryVoriLabel;

  /// No description provided for @jewelryAnaLabel.
  ///
  /// In en, this message translates to:
  /// **'Ana'**
  String get jewelryAnaLabel;

  /// No description provided for @jewelryRatiLabel.
  ///
  /// In en, this message translates to:
  /// **'Rati'**
  String get jewelryRatiLabel;

  /// No description provided for @jewelryWeightGrams.
  ///
  /// In en, this message translates to:
  /// **'Grams'**
  String get jewelryWeightGrams;

  /// No description provided for @jewelryGoldRate.
  ///
  /// In en, this message translates to:
  /// **'Gold rate'**
  String get jewelryGoldRate;

  /// No description provided for @jewelryRatePerGram.
  ///
  /// In en, this message translates to:
  /// **'24K rate per gram'**
  String get jewelryRatePerGram;

  /// No description provided for @jewelryRatePerVori.
  ///
  /// In en, this message translates to:
  /// **'{amount} / vori'**
  String jewelryRatePerVori(String amount);

  /// No description provided for @jewelryUpdateRates.
  ///
  /// In en, this message translates to:
  /// **'Update rates'**
  String get jewelryUpdateRates;

  /// No description provided for @jewelryMetalGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get jewelryMetalGold;

  /// No description provided for @jewelryMetalSilver.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get jewelryMetalSilver;

  /// No description provided for @jewelryMetalOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get jewelryMetalOther;

  /// No description provided for @jewelryPurityLabel.
  ///
  /// In en, this message translates to:
  /// **'Purity'**
  String get jewelryPurityLabel;

  /// No description provided for @jewelryNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get jewelryNameLabel;

  /// No description provided for @jewelryStoneWeight.
  ///
  /// In en, this message translates to:
  /// **'Stone weight (g)'**
  String get jewelryStoneWeight;

  /// No description provided for @jewelryLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Kept at (optional)'**
  String get jewelryLocationLabel;

  /// No description provided for @jewelryPurchasePrice.
  ///
  /// In en, this message translates to:
  /// **'Price paid (optional)'**
  String get jewelryPurchasePrice;

  /// No description provided for @jewelryMakingCharge.
  ///
  /// In en, this message translates to:
  /// **'Making charge (optional)'**
  String get jewelryMakingCharge;

  /// No description provided for @jewelryNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get jewelryNotesLabel;

  /// No description provided for @jewelryWorthToday.
  ///
  /// In en, this message translates to:
  /// **'Worth today'**
  String get jewelryWorthToday;

  /// No description provided for @jewelryPricePaid.
  ///
  /// In en, this message translates to:
  /// **'Price paid'**
  String get jewelryPricePaid;

  /// No description provided for @jewelryMakingChargeRow.
  ///
  /// In en, this message translates to:
  /// **'Making charge'**
  String get jewelryMakingChargeRow;

  /// No description provided for @jewelryLocationRow.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get jewelryLocationRow;

  /// No description provided for @jewelryDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete jewelry?'**
  String get jewelryDeleteTitle;

  /// No description provided for @jewelryDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the item from your holdings.'**
  String get jewelryDeleteBody;

  /// No description provided for @jewelryUnitConverter.
  ///
  /// In en, this message translates to:
  /// **'Unit converter'**
  String get jewelryUnitConverter;

  /// No description provided for @jewelryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No jewelry recorded yet. Tap + to add gold or silver.'**
  String get jewelryEmpty;

  /// No description provided for @jewelryErrorName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name for the jewelry.'**
  String get jewelryErrorName;

  /// No description provided for @jewelryErrorWeight.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid weight greater than zero.'**
  String get jewelryErrorWeight;

  /// No description provided for @jewelryBelongsTo.
  ///
  /// In en, this message translates to:
  /// **'Belongs to {owner}'**
  String jewelryBelongsTo(String owner);

  /// No description provided for @jewelryPlusGold.
  ///
  /// In en, this message translates to:
  /// **'plus {weight} of gold'**
  String jewelryPlusGold(String weight);

  /// No description provided for @jewelryWeightModeVori.
  ///
  /// In en, this message translates to:
  /// **'Vori / Ana / Rati'**
  String get jewelryWeightModeVori;

  /// No description provided for @jewelryWeightModeGram.
  ///
  /// In en, this message translates to:
  /// **'Grams'**
  String get jewelryWeightModeGram;

  /// No description provided for @jewelrySilverLabel.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get jewelrySilverLabel;

  /// No description provided for @ownerHousehold.
  ///
  /// In en, this message translates to:
  /// **'Household'**
  String get ownerHousehold;

  /// No description provided for @ownerSelf.
  ///
  /// In en, this message translates to:
  /// **'Self'**
  String get ownerSelf;

  /// No description provided for @ownerWife.
  ///
  /// In en, this message translates to:
  /// **'Wife'**
  String get ownerWife;

  /// No description provided for @ownerMother.
  ///
  /// In en, this message translates to:
  /// **'Mother'**
  String get ownerMother;

  /// No description provided for @jewelryNoteRow.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get jewelryNoteRow;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup and data'**
  String get backupTitle;

  /// No description provided for @backupLastLabel.
  ///
  /// In en, this message translates to:
  /// **'Last backup'**
  String get backupLastLabel;

  /// No description provided for @backupNever.
  ///
  /// In en, this message translates to:
  /// **'No backup created yet'**
  String get backupNever;

  /// No description provided for @backupLocalEncrypted.
  ///
  /// In en, this message translates to:
  /// **'Local JSON backup ready'**
  String get backupLocalEncrypted;

  /// No description provided for @backupNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get backupNow;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get backupRestore;

  /// No description provided for @backupAutoLabel.
  ///
  /// In en, this message translates to:
  /// **'Automatic backup'**
  String get backupAutoLabel;

  /// No description provided for @backupAutoSub.
  ///
  /// In en, this message translates to:
  /// **'Save a local copy on this device'**
  String get backupAutoSub;

  /// No description provided for @backupEncryptLabel.
  ///
  /// In en, this message translates to:
  /// **'Encrypt with a password'**
  String get backupEncryptLabel;

  /// No description provided for @backupEncryptSub.
  ///
  /// In en, this message translates to:
  /// **'Needed to restore on a new phone'**
  String get backupEncryptSub;

  /// No description provided for @backupFrequencyLabel.
  ///
  /// In en, this message translates to:
  /// **'How often'**
  String get backupFrequencyLabel;

  /// No description provided for @backupDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get backupDaily;

  /// No description provided for @backupWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get backupWeekly;

  /// No description provided for @backupFilesHeader.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get backupFilesHeader;

  /// No description provided for @backupSaveFile.
  ///
  /// In en, this message translates to:
  /// **'Save backup file'**
  String get backupSaveFile;

  /// No description provided for @backupSaveFileSub.
  ///
  /// In en, this message translates to:
  /// **'One file with all ledgers, loans, plans & jewelry'**
  String get backupSaveFileSub;

  /// No description provided for @backupRestoreFile.
  ///
  /// In en, this message translates to:
  /// **'Restore from file'**
  String get backupRestoreFile;

  /// No description provided for @backupRestoreFileSub.
  ///
  /// In en, this message translates to:
  /// **'From this app or a copy you saved'**
  String get backupRestoreFileSub;

  /// No description provided for @backupImportOther.
  ///
  /// In en, this message translates to:
  /// **'Import from another app'**
  String get backupImportOther;

  /// No description provided for @backupImportOtherSub.
  ///
  /// In en, this message translates to:
  /// **'Monefy, Ivy Wallet, any CSV'**
  String get backupImportOtherSub;

  /// No description provided for @backupExportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get backupExportCsv;

  /// No description provided for @backupExportCsvSub.
  ///
  /// In en, this message translates to:
  /// **'Transactions table for Excel or sheets'**
  String get backupExportCsvSub;

  /// No description provided for @backupPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Backup password (optional)'**
  String get backupPasswordHint;

  /// No description provided for @backupPasteJsonHint.
  ///
  /// In en, this message translates to:
  /// **'Paste backup JSON here'**
  String get backupPasteJsonHint;

  /// No description provided for @backupRestoredCount.
  ///
  /// In en, this message translates to:
  /// **'Restored {count} transactions'**
  String backupRestoredCount(int count);

  /// No description provided for @backupCreatedDone.
  ///
  /// In en, this message translates to:
  /// **'Backup ready ({count} chars)'**
  String backupCreatedDone(int count);

  /// No description provided for @backupErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'Could not read backup. Check JSON or password.'**
  String get backupErrorInvalid;

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Import data'**
  String get importTitle;

  /// No description provided for @importStepProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of 3'**
  String importStepProgress(int step);

  /// No description provided for @importHeading.
  ///
  /// In en, this message translates to:
  /// **'Where is your data coming from?'**
  String get importHeading;

  /// No description provided for @importSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick the app you used before. Columns and categories are matched for you.'**
  String get importSubtitle;

  /// No description provided for @importUndoPromise.
  ///
  /// In en, this message translates to:
  /// **'Nothing you have now is changed, and you can undo the whole import later.'**
  String get importUndoPromise;

  /// No description provided for @importContinueWith.
  ///
  /// In en, this message translates to:
  /// **'Continue with {app}'**
  String importContinueWith(String app);

  /// No description provided for @importPasteCsvLabel.
  ///
  /// In en, this message translates to:
  /// **'Choose a CSV file'**
  String get importPasteCsvLabel;

  /// No description provided for @importPreviewButton.
  ///
  /// In en, this message translates to:
  /// **'Preview import'**
  String get importPreviewButton;

  /// No description provided for @importPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Preview import'**
  String get importPreviewTitle;

  /// No description provided for @importFoundRows.
  ///
  /// In en, this message translates to:
  /// **'{count} rows ready, {dups} duplicates'**
  String importFoundRows(int count, int dups);

  /// No description provided for @importDuplicateBadge.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get importDuplicateBadge;

  /// No description provided for @importSkipDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Skip duplicates'**
  String get importSkipDuplicates;

  /// No description provided for @importCommitAction.
  ///
  /// In en, this message translates to:
  /// **'Import {count} transactions'**
  String importCommitAction(int count);

  /// No description provided for @importHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent imports'**
  String get importHistoryTitle;

  /// No description provided for @importUndoBatch.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get importUndoBatch;

  /// No description provided for @importNoRows.
  ///
  /// In en, this message translates to:
  /// **'No valid rows found in CSV.'**
  String get importNoRows;

  /// No description provided for @updateWhatsNew.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get updateWhatsNew;

  /// No description provided for @updateOptionalTitle.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get updateOptionalTitle;

  /// No description provided for @updateBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'This version is blocked'**
  String get updateBlockedTitle;

  /// No description provided for @updateSafeNote.
  ///
  /// In en, this message translates to:
  /// **'Your transactions, accounts and jewelry records stay on this phone and carry over.'**
  String get updateSafeNote;

  /// No description provided for @updateInstallAction.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateInstallAction;

  /// No description provided for @updateLaterAction.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLaterAction;

  /// No description provided for @insightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insightsTitle;

  /// No description provided for @insightsHealthScore.
  ///
  /// In en, this message translates to:
  /// **'Health score'**
  String get insightsHealthScore;

  /// No description provided for @insightsHealthSummary.
  ///
  /// In en, this message translates to:
  /// **'Savings rate, budget discipline, and emergency reserves this month.'**
  String get insightsHealthSummary;

  /// No description provided for @insightsSpendingByDay.
  ///
  /// In en, this message translates to:
  /// **'Spending by day'**
  String get insightsSpendingByDay;

  /// No description provided for @insightsDarkerMore.
  ///
  /// In en, this message translates to:
  /// **'Darker means more'**
  String get insightsDarkerMore;

  /// No description provided for @insightsWhereItWent.
  ///
  /// In en, this message translates to:
  /// **'Where it went'**
  String get insightsWhereItWent;

  /// No description provided for @insightsNoSpend.
  ///
  /// In en, this message translates to:
  /// **'No expenses recorded this month yet.'**
  String get insightsNoSpend;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @categoriesExpenseTab.
  ///
  /// In en, this message translates to:
  /// **'Expense, {count}'**
  String categoriesExpenseTab(int count);

  /// No description provided for @categoriesIncomeTab.
  ///
  /// In en, this message translates to:
  /// **'Income, {count}'**
  String categoriesIncomeTab(int count);

  /// No description provided for @categoriesSpentBudget.
  ///
  /// In en, this message translates to:
  /// **'Spent / budget'**
  String get categoriesSpentBudget;

  /// No description provided for @categoriesNoBudget.
  ///
  /// In en, this message translates to:
  /// **'No budget'**
  String get categoriesNoBudget;

  /// No description provided for @categoriesNewButton.
  ///
  /// In en, this message translates to:
  /// **'+ New category'**
  String get categoriesNewButton;

  /// No description provided for @categoriesNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get categoriesNewTitle;

  /// No description provided for @categoriesNameEn.
  ///
  /// In en, this message translates to:
  /// **'English name'**
  String get categoriesNameEn;

  /// No description provided for @categoriesNameBn.
  ///
  /// In en, this message translates to:
  /// **'Bangla name'**
  String get categoriesNameBn;

  /// No description provided for @categoriesErrorName.
  ///
  /// In en, this message translates to:
  /// **'Enter a category name.'**
  String get categoriesErrorName;

  /// No description provided for @zakatTitle.
  ///
  /// In en, this message translates to:
  /// **'Zakat'**
  String get zakatTitle;

  /// No description provided for @zakatEstimatedDue.
  ///
  /// In en, this message translates to:
  /// **'Estimated Zakat (2.5%)'**
  String get zakatEstimatedDue;

  /// No description provided for @zakatAboveNisab.
  ///
  /// In en, this message translates to:
  /// **'Above nisab'**
  String get zakatAboveNisab;

  /// No description provided for @zakatBelowNisab.
  ///
  /// In en, this message translates to:
  /// **'Below nisab'**
  String get zakatBelowNisab;

  /// No description provided for @zakatGoldNisab.
  ///
  /// In en, this message translates to:
  /// **'Gold (7.5 tola)'**
  String get zakatGoldNisab;

  /// No description provided for @zakatSilverNisab.
  ///
  /// In en, this message translates to:
  /// **'Silver (52.5 tola)'**
  String get zakatSilverNisab;

  /// No description provided for @zakatCashAndBank.
  ///
  /// In en, this message translates to:
  /// **'Cash & bank'**
  String get zakatCashAndBank;

  /// No description provided for @zakatGoldAndSilver.
  ///
  /// In en, this message translates to:
  /// **'Gold & silver'**
  String get zakatGoldAndSilver;

  /// No description provided for @zakatLoansReceivable.
  ///
  /// In en, this message translates to:
  /// **'Loans owed to you'**
  String get zakatLoansReceivable;

  /// No description provided for @zakatLessDebts.
  ///
  /// In en, this message translates to:
  /// **'Less short-term debts'**
  String get zakatLessDebts;

  /// No description provided for @zakatNetWealth.
  ///
  /// In en, this message translates to:
  /// **'Net zakatable wealth'**
  String get zakatNetWealth;

  /// No description provided for @zakatNisabThreshold.
  ///
  /// In en, this message translates to:
  /// **'Nisab threshold'**
  String get zakatNisabThreshold;

  /// No description provided for @zakatPayAction.
  ///
  /// In en, this message translates to:
  /// **'Record Zakat payment'**
  String get zakatPayAction;

  /// No description provided for @smsInboxTitle.
  ///
  /// In en, this message translates to:
  /// **'From your SMS'**
  String get smsInboxTitle;

  /// No description provided for @smsPasteAction.
  ///
  /// In en, this message translates to:
  /// **'Paste SMS'**
  String get smsPasteAction;

  /// No description provided for @smsPasteHint.
  ///
  /// In en, this message translates to:
  /// **'Paste a bKash, Nagad, or bank SMS alert'**
  String get smsPasteHint;

  /// No description provided for @smsSenderLabel.
  ///
  /// In en, this message translates to:
  /// **'Sender (optional)'**
  String get smsSenderLabel;

  /// No description provided for @smsSwipeHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe right to save, left to ignore'**
  String get smsSwipeHint;

  /// No description provided for @smsIgnoreAction.
  ///
  /// In en, this message translates to:
  /// **'Ignore'**
  String get smsIgnoreAction;

  /// No description provided for @smsEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get smsEditAction;

  /// No description provided for @smsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No pending SMS messages'**
  String get smsEmptyTitle;

  /// No description provided for @smsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Paste a bank or wallet SMS anytime. Everything is parsed on-device.'**
  String get smsEmptyBody;

  /// No description provided for @smsSavedAsHeader.
  ///
  /// In en, this message translates to:
  /// **'Saved as'**
  String get smsSavedAsHeader;

  /// No description provided for @smsPaidTo.
  ///
  /// In en, this message translates to:
  /// **'Paid to'**
  String get smsPaidTo;

  /// No description provided for @smsReceivedFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get smsReceivedFrom;

  /// No description provided for @smsParseError.
  ///
  /// In en, this message translates to:
  /// **'Could not find an amount in that SMS.'**
  String get smsParseError;

  /// No description provided for @smsOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{index} of {total}'**
  String smsOfTotal(int index, int total);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);

  /// No description provided for @settingsCustomize.
  ///
  /// In en, this message translates to:
  /// **'Customize'**
  String get settingsCustomize;

  /// No description provided for @settingsCustomizeSub.
  ///
  /// In en, this message translates to:
  /// **'Theme, colors, icons'**
  String get settingsCustomizeSub;

  /// No description provided for @settingsBackupSub.
  ///
  /// In en, this message translates to:
  /// **'JSON backup & CSV export'**
  String get settingsBackupSub;

  /// No description provided for @settingsGroupLanguageMoney.
  ///
  /// In en, this message translates to:
  /// **'Language and money'**
  String get settingsGroupLanguageMoney;

  /// No description provided for @settingsBanglaNumerals.
  ///
  /// In en, this message translates to:
  /// **'Bangla numerals'**
  String get settingsBanglaNumerals;

  /// No description provided for @settingsBanglaNumeralsSub.
  ///
  /// In en, this message translates to:
  /// **'Show ১,২৩৪ instead of 1,234'**
  String get settingsBanglaNumeralsSub;

  /// No description provided for @settingsMainCurrency.
  ///
  /// In en, this message translates to:
  /// **'Main currency'**
  String get settingsMainCurrency;

  /// No description provided for @settingsGroupPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsGroupPrivacy;

  /// No description provided for @settingsHideOnOpen.
  ///
  /// In en, this message translates to:
  /// **'Hide amounts on open'**
  String get settingsHideOnOpen;

  /// No description provided for @settingsHideOnOpenSub.
  ///
  /// In en, this message translates to:
  /// **'Tap a card to reveal only its amounts'**
  String get settingsHideOnOpenSub;

  /// No description provided for @settingsGroupAutomation.
  ///
  /// In en, this message translates to:
  /// **'Automation'**
  String get settingsGroupAutomation;

  /// No description provided for @settingsSmsInbox.
  ///
  /// In en, this message translates to:
  /// **'SMS inbox'**
  String get settingsSmsInbox;

  /// No description provided for @settingsSmsInboxSub.
  ///
  /// In en, this message translates to:
  /// **'Parse bKash, Nagad and bank alerts on-device'**
  String get settingsSmsInboxSub;

  /// No description provided for @settingsGroupOrganize.
  ///
  /// In en, this message translates to:
  /// **'Organize'**
  String get settingsGroupOrganize;

  /// No description provided for @settingsCategoriesSub.
  ///
  /// In en, this message translates to:
  /// **'{expense} expense, {income} income'**
  String settingsCategoriesSub(int expense, int income);

  /// No description provided for @settingsGroupData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get settingsGroupData;

  /// No description provided for @customizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Customize'**
  String get customizeTitle;

  /// No description provided for @customizeTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get customizeTheme;

  /// No description provided for @customizeThemeAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get customizeThemeAuto;

  /// No description provided for @customizeThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get customizeThemeLight;

  /// No description provided for @customizeThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get customizeThemeDark;

  /// No description provided for @customizePureBlack.
  ///
  /// In en, this message translates to:
  /// **'Pure black in dark mode'**
  String get customizePureBlack;

  /// No description provided for @customizePureBlackSub.
  ///
  /// In en, this message translates to:
  /// **'Saves battery on AMOLED screens'**
  String get customizePureBlackSub;

  /// No description provided for @customizeIconStyle.
  ///
  /// In en, this message translates to:
  /// **'Category icon style'**
  String get customizeIconStyle;

  /// No description provided for @customizeClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get customizeClassic;

  /// No description provided for @customizeSimple.
  ///
  /// In en, this message translates to:
  /// **'Simple'**
  String get customizeSimple;

  /// No description provided for @customizeAccentColor.
  ///
  /// In en, this message translates to:
  /// **'Accent color'**
  String get customizeAccentColor;

  /// No description provided for @customizeMoreColors.
  ///
  /// In en, this message translates to:
  /// **'More colors'**
  String get customizeMoreColors;

  /// No description provided for @customizeLedgerLines.
  ///
  /// In en, this message translates to:
  /// **'Ledger lines'**
  String get customizeLedgerLines;

  /// No description provided for @customizeLedgerLinesSub.
  ///
  /// In en, this message translates to:
  /// **'Ruled paper behind lists'**
  String get customizeLedgerLinesSub;

  /// No description provided for @customizeShowPaisa.
  ///
  /// In en, this message translates to:
  /// **'Show paisa'**
  String get customizeShowPaisa;

  /// No description provided for @customizeShowPaisaSub.
  ///
  /// In en, this message translates to:
  /// **'Amounts like ৳ 1,240.00'**
  String get customizeShowPaisaSub;

  /// No description provided for @customizeNumberStyle.
  ///
  /// In en, this message translates to:
  /// **'Number style'**
  String get customizeNumberStyle;

  /// No description provided for @customizeMoneyTabStyle.
  ///
  /// In en, this message translates to:
  /// **'Money tab style'**
  String get customizeMoneyTabStyle;

  /// No description provided for @customizeMoneyTabSub.
  ///
  /// In en, this message translates to:
  /// **'How accounts, gold and loans are shown'**
  String get customizeMoneyTabSub;

  /// No description provided for @customizeClassicSub.
  ///
  /// In en, this message translates to:
  /// **'One ledger list'**
  String get customizeClassicSub;

  /// No description provided for @customizeModern.
  ///
  /// In en, this message translates to:
  /// **'Modern'**
  String get customizeModern;

  /// No description provided for @customizeModernSub.
  ///
  /// In en, this message translates to:
  /// **'Boxes and cards'**
  String get customizeModernSub;

  /// No description provided for @customizeNavbarStyle.
  ///
  /// In en, this message translates to:
  /// **'Navbar style'**
  String get customizeNavbarStyle;

  /// No description provided for @customizeNavbarStyleSub.
  ///
  /// In en, this message translates to:
  /// **'Choose floating capsule or Ivy-style docked bar'**
  String get customizeNavbarStyleSub;

  /// No description provided for @customizeNavbarClassicSub.
  ///
  /// In en, this message translates to:
  /// **'Home, +, Money bar'**
  String get customizeNavbarClassicSub;

  /// No description provided for @customizeNavbarModernSub.
  ///
  /// In en, this message translates to:
  /// **'Floating capsule + button'**
  String get customizeNavbarModernSub;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptySub.
  ///
  /// In en, this message translates to:
  /// **'Due bills, budget warnings, pending SMS and backup reminders appear here.'**
  String get notificationsEmptySub;

  /// No description provided for @notificationsOverdueBill.
  ///
  /// In en, this message translates to:
  /// **'Overdue bill'**
  String get notificationsOverdueBill;

  /// No description provided for @notificationsDueBill.
  ///
  /// In en, this message translates to:
  /// **'Due bill'**
  String get notificationsDueBill;

  /// No description provided for @notificationsBudgetNear.
  ///
  /// In en, this message translates to:
  /// **'Near budget limit'**
  String get notificationsBudgetNear;

  /// No description provided for @notificationsBudgetOver.
  ///
  /// In en, this message translates to:
  /// **'Over budget'**
  String get notificationsBudgetOver;

  /// No description provided for @notificationsPendingSms.
  ///
  /// In en, this message translates to:
  /// **'{count} pending SMS to review'**
  String notificationsPendingSms(int count);

  /// No description provided for @notificationsBackupDue.
  ///
  /// In en, this message translates to:
  /// **'Backup recommended'**
  String get notificationsBackupDue;

  /// No description provided for @notificationsBackupDueSub.
  ///
  /// In en, this message translates to:
  /// **'Back up your encrypted khata so nothing is lost.'**
  String get notificationsBackupDueSub;

  /// No description provided for @settingsCheckUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get settingsCheckUpdates;

  /// No description provided for @updateUpToDate.
  ///
  /// In en, this message translates to:
  /// **'You are on the latest version'**
  String get updateUpToDate;

  /// No description provided for @updateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading update...'**
  String get updateDownloading;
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
