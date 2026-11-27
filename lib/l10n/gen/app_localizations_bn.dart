// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appName => 'পকেট ফ্লো';

  @override
  String get tabHome => 'হোম';

  @override
  String get tabPlan => 'পরিকল্পনা';

  @override
  String get tabMoney => 'টাকা';

  @override
  String get tabAssets => 'সম্পদ';

  @override
  String get closeAction => 'বন্ধ করুন';

  @override
  String get addAction => 'যোগ করুন';

  @override
  String get safeToSpendToday => 'আজ নিরাপদে খরচ করা যাবে';

  @override
  String ofBudget(Object amount) {
    return '$amount এর মধ্যে';
  }

  @override
  String get totalBalance => 'মোট ব্যালেন্স';

  @override
  String get income => 'আয়';

  @override
  String get expenses => 'খরচ';

  @override
  String get balance => 'ব্যালেন্স';

  @override
  String get reserved => 'সংরক্ষিত';

  @override
  String get free => 'ফাঁকা';

  @override
  String get ledger => 'খাতা';

  @override
  String get noTransactions => 'এই দিনে এখনো কিছু লেখা হয়নি।';

  @override
  String get newExpense => 'নতুন খরচ';

  @override
  String get newIncome => 'নতুন আয়';

  @override
  String get newTransfer => 'নতুন ট্রান্সফার';

  @override
  String get kindExpense => 'খরচ';

  @override
  String get kindIncome => 'আয়';

  @override
  String get kindTransfer => 'ট্রান্সফার';

  @override
  String get fieldAmount => 'পরিমাণ';

  @override
  String get fieldTitle => 'শিরোনাম';

  @override
  String get fieldAccount => 'যে অ্যাকাউন্ট থেকে';

  @override
  String get fieldToAccount => 'যে অ্যাকাউন্টে';

  @override
  String get save => 'সংরক্ষণ';

  @override
  String get errorInvalidAmount => 'শূন্যের চেয়ে বেশি পরিমাণ লিখুন।';

  @override
  String get errorSameAccount => 'দুটি আলাদা অ্যাকাউন্ট বেছে নিন।';

  @override
  String get errorCurrencyMismatch =>
      'পরিমাণের মুদ্রা অ্যাকাউন্টের মুদ্রার সাথে মিলতে হবে।';

  @override
  String get addAccount => 'অ্যাকাউন্ট যোগ করুন';

  @override
  String get fieldAccountName => 'অ্যাকাউন্টের নাম';

  @override
  String get fieldAccountType => 'ধরন';

  @override
  String get fieldOpeningBalance => 'শুরুর ব্যালেন্স';

  @override
  String get fieldAmountOwed => 'বকেয়া পরিমাণ';

  @override
  String get accountTypeBank => 'ব্যাংক';

  @override
  String get accountTypeWallet => 'মোবাইল ওয়ালেট';

  @override
  String get accountTypeCash => 'নগদ';

  @override
  String get accountTypeCreditCard => 'ক্রেডিট কার্ড';

  @override
  String get accountTypeSavings => 'সঞ্চয়';

  @override
  String get accountTypeGold => 'সোনা';

  @override
  String get errorMissingName => 'অ্যাকাউন্টের একটি নাম লিখুন।';

  @override
  String get noAccountsYet =>
      'এখনও কোনো অ্যাকাউন্ট নেই। লেখা শুরু করতে একটি যোগ করুন।';

  @override
  String get errorMissingDestination => 'যে অ্যাকাউন্টে পাঠাবেন সেটি বেছে নিন।';

  @override
  String get planPlaceholder => 'পরিকল্পিত পেমেন্ট, বিল ও লক্ষ্য এখানে থাকবে।';

  @override
  String get assetsPlaceholder => 'নেট ওয়ার্থ, সোনা, সঞ্চয় ও ঋণ এখানে থাকবে।';

  @override
  String get moneyHeading => 'টাকা';

  @override
  String get moneySubtitle => 'ওয়ালেট, নগদ ও ব্যাংক, কার্ডের বকেয়া বাদে';

  @override
  String get updateRequiredTitle => 'আপডেট প্রয়োজন';

  @override
  String get updateRequiredBody =>
      'এই সংস্করণ আর সমর্থিত নয়। তবে আপনি ব্যাকআপ এক্সপোর্ট করতে পারবেন।';

  @override
  String get exportBackup => 'ব্যাকআপ এক্সপোর্ট';

  @override
  String get entryNewTransaction => 'নতুন লেনদেন';

  @override
  String get entryEnter => 'এন্টার';

  @override
  String get entryOpenCalculator => 'ক্যালকুলেটর খুলুন';

  @override
  String get entryDelete => 'মুছুন';

  @override
  String get entryDecimalPoint => 'দশমিক বিন্দু';

  @override
  String get calcTitle => 'ক্যালকুলেটর';

  @override
  String get calcSet => 'সেট';

  @override
  String calcSetAmount(String amount) {
    return 'সেট $amount';
  }

  @override
  String get calcCheckSum => 'যোগফল দেখুন';

  @override
  String get calcClear => 'মুছে ফেলুন';

  @override
  String get calcBack => 'কীপ্যাডে ফিরুন';

  @override
  String get detailsDescription => 'বিবরণ';

  @override
  String detailsCategory(String name) {
    return 'ক্যাটাগরি: $name। পরিবর্তন করুন';
  }

  @override
  String get chooseCategory => 'ক্যাটাগরি বাছুন';

  @override
  String get closeCategories => 'ক্যাটাগরি বন্ধ করুন';

  @override
  String get detailsBackToAmount => 'পরিমাণে ফিরুন';

  @override
  String detailsAmountTap(String amount) {
    return 'পরিমাণ $amount। বদলাতে ট্যাপ করুন';
  }

  @override
  String get addExpenseAction => 'খরচ যোগ করুন';

  @override
  String get addIncomeAction => 'আয় যোগ করুন';

  @override
  String get addTransferAction => 'ট্রান্সফার যোগ করুন';

  @override
  String get noCategory => 'ক্যাটাগরি নেই';

  @override
  String todayAt(String time) {
    return 'আজ, $time';
  }

  @override
  String dayAt(String date, String time) {
    return '$date, $time';
  }

  @override
  String get calcPlus => 'যোগ';

  @override
  String get calcMinus => 'বিয়োগ';

  @override
  String get calcMultiply => 'গুণ';

  @override
  String get calcDivide => 'ভাগ';

  @override
  String get calcEquals => 'সমান';

  @override
  String get calcOpenBracket => 'বন্ধনী খুলুন';

  @override
  String get calcCloseBracket => 'বন্ধনী বন্ধ করুন';

  @override
  String get rangeToday => 'আজ';

  @override
  String get rangeYesterday => 'গতকাল';

  @override
  String get rangeThisWeek => 'এই সপ্তাহ';

  @override
  String get rangeThisMonth => 'এই মাস';

  @override
  String rangeAria(String range) {
    return 'তারিখ: $range। পরিবর্তন করুন';
  }

  @override
  String get rangeSheetTitle => 'তারিখ বাছুন';

  @override
  String get rangePickEnd => 'এবার শেষ দিনে ট্যাপ করুন';

  @override
  String get rangePickStart => 'শুরুর দিনে ট্যাপ করুন';

  @override
  String rangeApply(String range) {
    return '$range দেখুন';
  }

  @override
  String rangeNotYet(String date) {
    return '$date, এখনও আসেনি';
  }

  @override
  String get prevMonth => 'আগের মাস';

  @override
  String get nextMonth => 'পরের মাস';

  @override
  String get notificationsLabel => 'নোটিফিকেশন';

  @override
  String get openMenu => 'মেনু খুলুন';

  @override
  String get closeMenu => 'মেনু বন্ধ করুন';

  @override
  String get menuTitle => 'মেনু';

  @override
  String get menuBudgets => 'বাজেট';

  @override
  String get menuLoans => 'ঋণ';

  @override
  String get menuJewelry => 'গয়না';

  @override
  String get menuInsights => 'ইনসাইট';

  @override
  String get menuCategories => 'ক্যাটাগরি';

  @override
  String get menuPlanned => 'পরিকল্পিত';

  @override
  String get menuImport => 'ইমপোর্ট';

  @override
  String get menuZakat => 'যাকাত';

  @override
  String get menuDarkMode => 'ডার্ক মোড';

  @override
  String get menuHideAmounts => 'অঙ্ক লুকান';

  @override
  String get menuNavLabelSelectedOnly => 'শুধু নির্বাচিত ট্যাবে লেবেল';

  @override
  String get menuCurrency => 'মুদ্রা';

  @override
  String get menuLanguage => 'ভাষা';

  @override
  String get menuAllSettings => 'সব সেটিংস';

  @override
  String get languageName => 'বাংলা';

  @override
  String get comingSoon => 'শীঘ্রই আসছে';

  @override
  String cashflow(String amount) {
    return 'ক্যাশফ্লো $amount';
  }

  @override
  String get amountsShownHint => 'অঙ্ক দেখানো হচ্ছে। লুকাতে কার্ডে ট্যাপ করুন';

  @override
  String get amountsHiddenHint => 'অঙ্ক লুকানো। দেখতে কার্ডে ট্যাপ করুন';

  @override
  String get yesterday => 'গতকাল';

  @override
  String get menuCupertinoStyle => 'আইওএস স্টাইল';

  @override
  String get tabToday => 'আজ';

  @override
  String get mobileWalletsAndCash => 'মোবাইল ওয়ালেট ও নগদ';

  @override
  String get banksAndCards => 'ব্যাংক ও কার্ড';

  @override
  String get tapACard => 'কার্ডে ট্যাপ করুন';

  @override
  String get inWallet => 'ওয়ালেটে';

  @override
  String get personal => 'ব্যক্তিগত';

  @override
  String get addBalance => 'ব্যালেন্স যোগ করুন';

  @override
  String get netWorth => 'নেট ওয়ার্থ';

  @override
  String get netWorthSubtitle =>
      'নগদ ও অ্যাকাউন্ট, কার্ডের বকেয়া বাদে, সম্পদসহ';

  @override
  String get moneyLinkSubtitle => 'ওয়ালেট, নগদ, ব্যাংক ও কার্ড';

  @override
  String get addAsset => 'সম্পদ যোগ করুন';

  @override
  String get wealth => 'সম্পদ';

  @override
  String get goldRateLabel => 'সোনার দর সকাল ১০টা';

  @override
  String get addType => 'ধরন যোগ করুন';

  @override
  String get savingsAndLoans => 'সঞ্চয় ও ঋণ';

  @override
  String get planNewList => 'নতুন তালিকা';

  @override
  String get planAll => 'সব';

  @override
  String get planSearch => 'খুঁজুন';

  @override
  String get planMonthView => 'মাসের দৃশ্য';

  @override
  String get planHelp => 'সাহায্য';

  @override
  String get planFilter => 'ফিল্টার';

  @override
  String get planHints => 'ইঙ্গিত';

  @override
  String get planClear => 'মুছুন';

  @override
  String get planTagOverdue => 'বকেয়া';

  @override
  String get planTagBill => 'বিল';

  @override
  String get planTagList => 'তালিকা';

  @override
  String get planTagGoal => 'লক্ষ্য';

  @override
  String planBudgetsPrefix(int onTrack) {
    return 'বাজেট: $onTrackটি ঠিক আছে, ';
  }

  @override
  String planBudgetsOver(int over) {
    return '$overটি বেশি';
  }

  @override
  String upcomingCount(int count) {
    return '$countটি আসন্ন';
  }

  @override
  String overdueCount(int count) {
    return '$countটি বকেয়া';
  }

  @override
  String inExpenses(String amount) {
    return 'খরচ $amount';
  }

  @override
  String get payAction => 'পরিশোধ';

  @override
  String get paidRecordIt => 'পরিশোধিত, লিখে রাখুন';

  @override
  String get remindMeLater => 'এখন নয়? মনে করান';

  @override
  String get skipThisMonth => 'এই মাস বাদ দিন';

  @override
  String get payFrom => 'যেখান থেকে পরিশোধ';

  @override
  String get goldLabel => 'সোনা';

  @override
  String get diamondLabel => 'হীরা';

  @override
  String get bronzeLabel => 'ব্রোঞ্জ';

  @override
  String get loansLabel => 'ঋণ';

  @override
  String get dpsSavingsLabel => 'ডিপিএস সঞ্চয়';

  @override
  String itemCountLabel(int count) {
    return '$countটি আইটেম';
  }

  @override
  String worthLabel(String amount) {
    return 'মূল্য $amount';
  }

  @override
  String get dueNowLabel => 'এখন পরিশোধের সময়';
}
