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
  String get tabAccounts => 'অ্যাকাউন্টস';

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
  String get showMore => 'আরও দেখুন';

  @override
  String get settingsSaveFailed =>
      'সেটিংস সংরক্ষণ করা যায়নি। এই সেশনে এটি চালু থাকবে।';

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

  @override
  String get backAction => 'ফিরে যান';

  @override
  String get deleteAction => 'মুছুন';

  @override
  String get cancelAction => 'বাতিল';

  @override
  String get confirmDeleteTitle => 'লেনদেন মুছবেন?';

  @override
  String get confirmDeleteBody =>
      'এটি লেনদেনটি মুছে ফেলবে এবং আপনার অ্যাকাউন্টের ব্যালেন্স আপডেট করবে।';

  @override
  String get transactionNotFound => 'লেনদেনটি পাওয়া যায়নি।';

  @override
  String get correctBalance => 'ব্যালেন্স ঠিক করুন';

  @override
  String get newBalanceLabel => 'সঠিক ব্যালেন্স';

  @override
  String get archiveAccount => 'অ্যাকাউন্ট আর্কাইভ করুন';

  @override
  String get unarchiveAccount => 'অ্যাকাউন্ট আনআর্কাইভ করুন';

  @override
  String get incomeThisMonth => 'এই মাসে আয়';

  @override
  String get spentThisMonth => 'এই মাসে খরচ';

  @override
  String get transactionsHeading => 'লেনদেনসমূহ';

  @override
  String get transferIn => 'ট্রান্সফার ইন';

  @override
  String get transferOut => 'ট্রান্সফার আউট';

  @override
  String fromAccountTitle(String name) {
    return '$name থেকে';
  }

  @override
  String toAccountTitle(String name) {
    return '$name-এ';
  }

  @override
  String get archivedBadge => 'আর্কাইভড';

  @override
  String get accountNotFound => 'অ্যাকাউন্ট পাওয়া যায়নি।';

  @override
  String get menuClassicMoneyView => 'ক্লাসিক মানি ভিউ';

  @override
  String get classicAvailable => 'ব্যবহারযোগ্য';

  @override
  String get classicAvailableSubtitle => 'ব্যাংক, ওয়ালেট ও নগদ';

  @override
  String get classicCardOwed => 'কার্ডের বকেয়া';

  @override
  String get classicAccounts => 'অ্যাকাউন্টসমূহ';

  @override
  String get classicSavings => 'সঞ্চয়';

  @override
  String get classicNoDue => 'কোনো বকেয়া নেই';

  @override
  String get classicOwedLabel => 'বকেয়া';

  @override
  String get newLoan => 'নতুন ঋণ';

  @override
  String get peopleOweYou => 'পাওনা';

  @override
  String get youOwe => 'দেনা';

  @override
  String peopleCount(int count) {
    return '$count জন';
  }

  @override
  String get loanDirectionLent => 'ধার দিয়েছি';

  @override
  String get loanDirectionBorrowed => 'ধার নিয়েছি';

  @override
  String get loanOwesYou => 'আপনার পাওনা';

  @override
  String get loanYouOwe => 'আপনার দেনা';

  @override
  String get loanYouBorrowed => 'আপনি ধার নিয়েছেন';

  @override
  String loanOverdueDays(int days) {
    return '$days দিন বকেয়া';
  }

  @override
  String loanDueDate(String date) {
    return 'শেষ তারিখ $date';
  }

  @override
  String get loanNoDueDate => 'কোনো শেষ তারিখ নেই';

  @override
  String get loanSettled => 'পরিশোধিত';

  @override
  String loanPaidBackProgress(String paid, String total) {
    return '$total-এর মধ্যে $paid ফেরত';
  }

  @override
  String loanRepaidProgress(String paid, String total) {
    return '$total-এর মধ্যে $paid পরিশোধিত';
  }

  @override
  String get loanNothingPaid => 'এখনো কিছু ফেরত দেওয়া হয়নি';

  @override
  String get loanRecordPayment => 'পেমেন্ট লিখুন';

  @override
  String get loanPayBack => 'পরিশোধ করুন';

  @override
  String get loanPersonName => 'ব্যক্তির নাম';

  @override
  String get loanDueDateOptional => 'শেষ তারিখ (ঐচ্ছিক)';

  @override
  String get loanNoteOptional => 'নোট (ঐচ্ছিক)';

  @override
  String get loanPaymentAmount => 'পেমেন্টের পরিমাণ';

  @override
  String get noLoansYet => 'এখনো কোনো ঋণ লেখা হয়নি।';

  @override
  String get loansSubtitleEmpty => 'পাওনা ও দেনা হিসাব করতে ট্যাপ করুন';

  @override
  String loansSubtitleSummary(int lent, int borrowed) {
    return '$lentটি পাওনা, $borrowedটি দেনা';
  }

  @override
  String get deleteLoanTitle => 'ঋণটি মুছবেন?';

  @override
  String get deleteLoanBody => 'এটি ঋণের রেকর্ডটি মুছে ফেলবে।';

  @override
  String budgetLeft(String amount) {
    return '$amount বাকি';
  }

  @override
  String budgetOverBy(String amount) {
    return '$amount বেশি খরচ';
  }

  @override
  String budgetOf(String spent, String limit) {
    return '$limit-এর মধ্যে $spent';
  }

  @override
  String budgetOfShort(String limit) {
    return '$limit-এর মধ্যে';
  }

  @override
  String budgetPace(int days, String amount) {
    return '$days দিন বাকি। প্রতিদিন $amount খরচ করলে পরিকল্পনায় থাকবেন।';
  }

  @override
  String budgetOverPace(int days, String amount) {
    return '$days দিন বাকি। বাজেটের চেয়ে $amount বেশি।';
  }

  @override
  String get budgetAddAction => 'বাজেট যোগ করুন';

  @override
  String get budgetEditAction => 'বাজেট সম্পাদনা';

  @override
  String get budgetMonthlyLimit => 'মাসিক সীমা';

  @override
  String get budgetNoBudgetsYet =>
      'এখনো কোনো ক্যাটাগরি বাজেট নেই। মাসিক সীমা ঠিক করতে একটি যোগ করুন।';

  @override
  String get goalsAndReserved => 'লক্ষ্য ও সংরক্ষিত টাকা';

  @override
  String get newGoal => 'নতুন লক্ষ্য';

  @override
  String goalProgressAria(int percent) {
    return 'লক্ষ্যের $percent% সঞ্চিত';
  }

  @override
  String get goalNameLabel => 'লক্ষ্যের নাম';

  @override
  String get goalTargetLabel => 'লক্ষ্যমাত্রা';

  @override
  String get goalSavedLabel => 'এখনো পর্যন্ত সঞ্চিত';

  @override
  String get goalAddContribution => 'লক্ষ্যে যোগ করুন';

  @override
  String get goalContributionAmount => 'জমার পরিমাণ';

  @override
  String get goalColorLabel => 'কার্ডের রঙ';

  @override
  String get noGoalsYet =>
      'এখনো কোনো লক্ষ্য নেই। টাকা সংরক্ষণ করতে + ট্যাপ করুন।';

  @override
  String get errorChooseCategory => 'একটি ক্যাটাগরি বাছুন।';

  @override
  String get plannedPaymentsTitle => 'পরিকল্পিত পেমেন্ট';

  @override
  String get plannedOverdue => 'বকেয়া';

  @override
  String plannedRestOfMonth(String month) {
    return '$month-এর বাকি';
  }

  @override
  String get plannedEveryMonth => 'প্রতি মাসে';

  @override
  String get plannedComingUp => 'আসন্ন';

  @override
  String get plannedDoneThisMonth => 'এই মাসে সম্পন্ন';

  @override
  String get plannedTodayShort => 'আজ';

  @override
  String plannedDaysLate(int days) {
    return '$days দিন দেরি';
  }

  @override
  String get plannedAsksToConfirm => 'নিশ্চিত করতে বলবে';

  @override
  String get plannedRecordsItself => 'নিজে থেকেই লেখা হবে';

  @override
  String get plannedPaidStamp => 'পরিশোধিত';

  @override
  String get plannedPaidLabel => 'পরিশোধিত';

  @override
  String plannedPaidFrom(String account) {
    return '$account থেকে পরিশোধিত';
  }

  @override
  String get plannedPlanAPayment => '+ একটি পেমেন্ট পরিকল্পনা করুন';

  @override
  String get plannedNoPayments => 'এখনো কোনো পরিকল্পিত পেমেন্ট নেই।';

  @override
  String get scheduleTitle => 'পেমেন্টের সময়সূচি';

  @override
  String get scheduleDateLabel => 'তারিখ';

  @override
  String get scheduleTimeLabel => 'সময়';

  @override
  String get scheduleRepeatLabel => 'পুনরাবৃত্তি';

  @override
  String get repeatOnce => 'একবার';

  @override
  String get repeatDaily => 'প্রতিদিন';

  @override
  String get repeatWeekly => 'সাপ্তাহিক';

  @override
  String get repeatMonthly => 'মাসিক';

  @override
  String scheduleNextThree(String dates) {
    return 'পরবর্তী তিনটি: $dates';
  }

  @override
  String get scheduleRemindMe => 'মনে করিয়ে দিন';

  @override
  String get remindAtDueTime => 'নির্ধারিত সময়ে';

  @override
  String get remindOneDayBefore => '১ দিন আগে';

  @override
  String get remindOneHourBefore => '১ ঘণ্টা আগে';

  @override
  String get scheduleWhenDue => 'নির্ধারিত সময়ে হলে';

  @override
  String get scheduleAskConfirm => 'আমাকে নিশ্চিত করতে বলুন';

  @override
  String get scheduleAskConfirmSub =>
      'একটি পপআপে পরিশোধ, পরিমাণ পরিবর্তন বা সময় বদলানো যাবে।';

  @override
  String get scheduleAutoRecord => 'স্বয়ংক্রিয়ভাবে লিখে রাখুন';

  @override
  String get scheduleAutoRecordSub =>
      'ভাড়ার মতো নির্দিষ্ট খরচের জন্য ভালো। পরে বদলাতে পারবেন।';

  @override
  String get scheduleSubmit => 'পেমেন্ট সময়সূচি করুন';

  @override
  String get scheduleSubmitMonthly => 'মাসিক পেমেন্ট সময়সূচি করুন';

  @override
  String get errorMissingPaymentTitle => 'এই পেমেন্টের একটি শিরোনাম লিখুন।';

  @override
  String get duePopupDialogLabel => 'পরিশোধের সময়';

  @override
  String dueNowWithTime(String time) {
    return 'এখন পরিশোধের সময়, $time';
  }

  @override
  String get dueLess => 'কম';

  @override
  String get dueMore => 'বেশি';

  @override
  String get dueAmountTapHint => 'পরিমাণ, বদলাতে ট্যাপ করুন';

  @override
  String get dueInOneHour => '১ ঘণ্টা পরে';

  @override
  String get dueTonightTen => 'আজ রাত ১০টা';

  @override
  String get dueTomorrow => 'আগামীকাল';

  @override
  String get duePickDate => 'বাছুন…';

  @override
  String get quickAddTrigger => 'দ্রুত লিখুন (যেমন: বাজার ১২৪০ বিকাশ)';

  @override
  String get quickAddHint => 'বাজার ১২৪০ বিকাশ';

  @override
  String get quickAddLabel => 'দ্রুত যোগ';

  @override
  String get quickAddWillSaveAs => 'যেভাবে সংরক্ষণ হবে';

  @override
  String get quickAddFor => 'খাত';

  @override
  String get quickAddFrom => 'অ্যাকাউন্ট';

  @override
  String get quickAddWhen => 'সময়';

  @override
  String get quickAddNow => 'এখন';

  @override
  String get quickAddTapHint =>
      'বদলাতে যেকোনো অংশে ট্যাপ করুন। সেভ করতে এন্টার চাপুন।';

  @override
  String get quickAddExamplesHeader => 'এভাবেও লিখতে পারেন';

  @override
  String get quickAddBanglaWorks => 'বাংলা সংখ্যাও চলে';

  @override
  String get quickAddOpenFullEntry => 'কীপ্যাডসহ পুরো এন্ট্রি খুলুন';

  @override
  String get notepadTitle => 'নোটপ্যাড';

  @override
  String get notepadTabNote => 'নোট';

  @override
  String get notepadTabBuyingList => 'কেনার তালিকা';

  @override
  String get notepadDefaultTitle => 'বাজার';

  @override
  String get notepadTitleLabel => 'নোটের শিরোনাম';

  @override
  String get notepadItemsLabel => 'আইটেম, প্রতি লাইনে একটি: নাম, তারপর দাম';

  @override
  String get notepadNoPrice => 'দাম নেই';

  @override
  String get notepadHint =>
      'প্রতি লাইনে একটি আইটেম, শেষে দাম। \"১২ x ১৩\" গুণ করবে।';

  @override
  String notepadItemTotalCount(int count) {
    return '$countটি আইটেম মোট';
  }

  @override
  String get notepadSaveAsExpense => 'খরচ হিসেবে সেভ করুন';

  @override
  String get noteSaveTitle => 'খরচ হিসেবে সংরক্ষণ';

  @override
  String get noteSavePaidFrom => 'যেখান থেকে পরিশোধ';

  @override
  String get noteSaveDescription => 'বিবরণ, আপনার নোট থেকে';

  @override
  String noteSaveConfirm(String amount, String account) {
    return '$account থেকে $amount সেভ করুন';
  }

  @override
  String get buyingListTitle => 'মাসিক বাজার';

  @override
  String get buyingListSubtitle => 'কেনাকাটার তালিকা';

  @override
  String buyingListProgress(int done, int total) {
    return '$total-এর মধ্যে $doneটি কেনা';
  }

  @override
  String get buyingListAddItem => '+ আইটেম যোগ করুন';

  @override
  String get buyingListAddItemTitle => 'আইটেম যোগ করুন';

  @override
  String get buyingListItemName => 'আইটেমের নাম';

  @override
  String get buyingListUnitPrice => 'একক দাম';

  @override
  String get buyingListUnit => 'একক (ঐচ্ছিক)';

  @override
  String get buyingListQty => 'পরিমাণ';

  @override
  String get buyingListInCart => 'কার্টে আছে';

  @override
  String buyingListPlanned(String amount) {
    return 'পরিকল্পিত $amount';
  }

  @override
  String buyingListDoneSaving(String amount) {
    return 'কেনা শেষ, $amount সেভ করুন';
  }

  @override
  String get buyingListUntickedHint =>
      'টিক না দেওয়া আইটেম পরের তালিকায় থাকবে';

  @override
  String get buyingListErrorName => 'আইটেমের একটি নাম লিখুন।';

  @override
  String get buyingListDecreaseQty => 'পরিমাণ কমান';

  @override
  String get buyingListIncreaseQty => 'পরিমাণ বাড়ান';

  @override
  String get buyingListEmpty => 'কেনার তালিকায় এখনো কোনো আইটেম নেই।';

  @override
  String get jewelryTitle => 'গহনা';

  @override
  String get jewelryAdd => 'গহনা যোগ করুন';

  @override
  String get jewelryEdit => 'সম্পাদনা';

  @override
  String get jewelryTotalGold => 'মোট সোনা';

  @override
  String jewelryAcrossItems(String grams, int count) {
    return '$countটি গহনায় $grams গ্রাম';
  }

  @override
  String get jewelryMarketValue => 'বাজার মূল্য';

  @override
  String get jewelryIfSoldToday => 'আজ বিক্রি করলে';

  @override
  String get jewelryUnitVori => 'ভরি';

  @override
  String get jewelryUnitGram => 'গ্রাম';

  @override
  String get jewelryUnitTola => 'তোলা';

  @override
  String get jewelryVoriLabel => 'ভরি';

  @override
  String get jewelryAnaLabel => 'আনা';

  @override
  String get jewelryRatiLabel => 'রতি';

  @override
  String get jewelryWeightGrams => 'গ্রাম';

  @override
  String get jewelryGoldRate => 'সোনার দর';

  @override
  String get jewelryRatePerGram => 'প্রতি গ্রাম ২৪ ক্যারেট দর';

  @override
  String jewelryRatePerVori(String amount) {
    return '$amount / ভরি';
  }

  @override
  String get jewelryUpdateRates => 'দর হালনাগাদ';

  @override
  String get jewelryMetalGold => 'সোনা';

  @override
  String get jewelryMetalSilver => 'রুপা';

  @override
  String get jewelryMetalOther => 'অন্যান্য';

  @override
  String get jewelryPurityLabel => 'ক্যারেট / মান';

  @override
  String get jewelryNameLabel => 'গহনার নাম';

  @override
  String get jewelryStoneWeight => 'পাথরের ওজন (গ্রাম)';

  @override
  String get jewelryLocationLabel => 'কোথায় রাখা (ঐচ্ছিক)';

  @override
  String get jewelryPurchasePrice => 'কেনার দাম (ঐচ্ছিক)';

  @override
  String get jewelryMakingCharge => 'মজুরি (ঐচ্ছিক)';

  @override
  String get jewelryNotesLabel => 'নোট (ঐচ্ছিক)';

  @override
  String get jewelryWorthToday => 'আজকের মূল্য';

  @override
  String get jewelryPricePaid => 'কেনার দাম';

  @override
  String get jewelryMakingChargeRow => 'মজুরি';

  @override
  String get jewelryLocationRow => 'অবস্থান';

  @override
  String get jewelryDeleteTitle => 'গহনা মুছে ফেলবেন?';

  @override
  String get jewelryDeleteBody => 'এটি আপনার গহনার তালিকা থেকে মুছে যাবে।';

  @override
  String get jewelryUnitConverter => 'ওজন রূপান্তরকারী';

  @override
  String get jewelryEmpty =>
      'এখনো কোনো গহনা যোগ করা হয়নি। যোগ করতে + ট্যাপ করুন।';

  @override
  String get jewelryErrorName => 'গহনার একটি নাম লিখুন।';

  @override
  String get jewelryErrorWeight => 'শূন্যের চেয়ে বড় সঠিক ওজন লিখুন।';

  @override
  String jewelryBelongsTo(String owner) {
    return 'মালিক: $owner';
  }

  @override
  String jewelryPlusGold(String weight) {
    return 'সাথে $weight সোনা';
  }

  @override
  String get jewelryWeightModeVori => 'ভরি / আনা / রতি';

  @override
  String get jewelryWeightModeGram => 'গ্রাম';

  @override
  String get jewelrySilverLabel => 'রুপা';

  @override
  String get ownerHousehold => 'পরিবার';

  @override
  String get ownerSelf => 'নিজে';

  @override
  String get ownerWife => 'স্ত্রী';

  @override
  String get ownerMother => 'মা';

  @override
  String get jewelryNoteRow => 'নোট';

  @override
  String get backupTitle => 'ব্যাকআপ ও ডাটা';

  @override
  String get backupLastLabel => 'সর্বশেষ ব্যাকআপ';

  @override
  String get backupNever => 'এখনো কোনো ব্যাকআপ নেওয়া হয়নি';

  @override
  String get backupLocalEncrypted => 'লোকাল JSON ব্যাকআপ প্রস্তুত';

  @override
  String get backupNow => 'এখনই ব্যাকআপ';

  @override
  String get backupRestore => 'রিস্টোর';

  @override
  String get backupAutoLabel => 'স্বয়ংক্রিয় ব্যাকআপ';

  @override
  String get backupAutoSub => 'এই ডিভাইসে কপি সংরক্ষণ করুন';

  @override
  String get backupEncryptLabel => 'পাসওয়ার্ড দিয়ে এনক্রিপ্ট করুন';

  @override
  String get backupEncryptSub => 'নতুন ফোনে রিস্টোর করতে প্রয়োজন হবে';

  @override
  String get backupFrequencyLabel => 'কতদিন পর পর';

  @override
  String get backupDaily => 'দৈনিক';

  @override
  String get backupWeekly => 'সাপ্তাহিক';

  @override
  String get backupFilesHeader => 'ফাইল';

  @override
  String get backupSaveFile => 'ব্যাকআপ ফাইল সেভ করুন';

  @override
  String get backupSaveFileSub => 'সব খাতা, ঋণ, প্ল্যান ও গহনা সহ এক ফাইল';

  @override
  String get backupRestoreFile => 'ফাইল থেকে রিস্টোর করুন';

  @override
  String get backupRestoreFileSub => 'এই অ্যাপ বা সংরক্ষিত কপি থেকে';

  @override
  String get backupImportOther => 'অন্য অ্যাপ থেকে ইমপোর্ট';

  @override
  String get backupImportOtherSub => 'Monefy, Ivy Wallet, যেকোনো CSV';

  @override
  String get backupExportCsv => 'CSV এক্সপোর্ট';

  @override
  String get backupExportCsvSub => 'Excel বা শিটের জন্য লেনদেন তালিকা';

  @override
  String get backupPasswordHint => 'ব্যাকআপ পাসওয়ার্ড (ঐচ্ছিক)';

  @override
  String get backupPasteJsonHint => 'এখানে ব্যাকআপ JSON পেস্ট করুন';

  @override
  String backupRestoredCount(int count) {
    return '$countটি লেনদেন রিস্টোর হয়েছে';
  }

  @override
  String backupCreatedDone(int count) {
    return 'ব্যাকআপ প্রস্তুত ($count অক্ষর)';
  }

  @override
  String get backupErrorInvalid =>
      'ব্যাকআপ পড়া যায়নি। JSON বা পাসওয়ার্ড যাচাই করুন।';

  @override
  String get importTitle => 'ডাটা ইমপোর্ট';

  @override
  String importStepProgress(int step) {
    return 'ধাপ $step / ৩';
  }

  @override
  String get importHeading => 'আপনার ডাটা কোথা থেকে আসছে?';

  @override
  String get importSubtitle =>
      'আগে ব্যবহার করা অ্যাপ বেছে নিন। কলাম ও ক্যাটাগরি মিলিয়ে নেওয়া হবে।';

  @override
  String get importUndoPromise =>
      'বর্তমান ডাটা বদলাবে না, আর পুরো ইমপোর্ট পরে বাতিলও করতে পারবেন।';

  @override
  String importContinueWith(String app) {
    return '$app দিয়ে এগিয়ে যান';
  }

  @override
  String get importPasteCsvLabel => 'CSV ফাইল বেছে নিন';

  @override
  String get importPreviewButton => 'প্রিভিউ দেখুন';

  @override
  String get importPreviewTitle => 'ইমপোর্ট প্রিভিউ';

  @override
  String importFoundRows(int count, int dups) {
    return '$countটি সারি প্রস্তুত, $dupsটি ডুপ্লিকেট';
  }

  @override
  String get importDuplicateBadge => 'ডুপ্লিকেট';

  @override
  String get importSkipDuplicates => 'ডুপ্লিকেট বাদ দিন';

  @override
  String importCommitAction(int count) {
    return '$countটি লেনদেন ইমপোর্ট করুন';
  }

  @override
  String get importHistoryTitle => 'সাম্প্রতিক ইমপোর্ট';

  @override
  String get importUndoBatch => 'বাতিল';

  @override
  String get importNoRows => 'CSV-তে কোনো সঠিক সারি পাওয়া যায়নি।';

  @override
  String get updateWhatsNew => 'নতুন কী আছে';

  @override
  String get updateOptionalTitle => 'নতুন আপডেট আছে';

  @override
  String get updateBlockedTitle => 'এই সংস্করণটি বন্ধ';

  @override
  String get updateSafeNote =>
      'আপনার লেনদেন, অ্যাকাউন্ট এবং গহনার তথ্য এই ফোনেই সুরক্ষিত থাকবে।';

  @override
  String get updateInstallAction => 'এখনই আপডেট';

  @override
  String get updateLaterAction => 'পরে';

  @override
  String get insightsTitle => 'বিশ্লেষণ';

  @override
  String get insightsHealthScore => 'আর্থিক স্বাস্থ্য স্কোর';

  @override
  String get insightsHealthSummary =>
      'এই মাসের সঞ্চয় হার, বাজেট এবং জরুরি তহবিলের অবস্থা।';

  @override
  String get insightsSpendingByDay => 'দৈনিক খরচ';

  @override
  String get insightsDarkerMore => 'গাঢ় রঙ মানে বেশি খরচ';

  @override
  String get insightsWhereItWent => 'কোথায় খরচ হয়েছে';

  @override
  String get insightsNoSpend => 'এই মাসে এখনো কোনো খরচ রেকর্ড হয়নি।';

  @override
  String get categoriesTitle => 'ক্যাটাগরি';

  @override
  String categoriesExpenseTab(int count) {
    return 'খরচ, $count';
  }

  @override
  String categoriesIncomeTab(int count) {
    return 'আয়, $count';
  }

  @override
  String get categoriesSpentBudget => 'খরচ / বাজেট';

  @override
  String get categoriesNoBudget => 'বাজেট নেই';

  @override
  String get categoriesNewButton => '+ নতুন ক্যাটাগরি';

  @override
  String get categoriesNewTitle => 'নতুন ক্যাটাগরি';

  @override
  String get categoriesNameEn => 'ইংরেজি নাম';

  @override
  String get categoriesNameBn => 'বাংলা নাম';

  @override
  String get categoriesErrorName => 'ক্যাটাগরির নাম লিখুন।';

  @override
  String get zakatTitle => 'যাকাত';

  @override
  String get zakatEstimatedDue => 'আনুমানিক যাকাত (২.৫%)';

  @override
  String get zakatAboveNisab => 'নিসাবের উপরে';

  @override
  String get zakatBelowNisab => 'নিসাবের নিচে';

  @override
  String get zakatGoldNisab => 'সোনা (৭.৫ ভরি)';

  @override
  String get zakatSilverNisab => 'রুপা (৫২.৫ ভরি)';

  @override
  String get zakatCashAndBank => 'নগদ ও ব্যাংক';

  @override
  String get zakatGoldAndSilver => 'সোনা ও রুপা';

  @override
  String get zakatLoansReceivable => 'পাওনা ঋণ';

  @override
  String get zakatLessDebts => 'দেনা বাদ';

  @override
  String get zakatNetWealth => 'মোট যাকাতযোগ্য সম্পদ';

  @override
  String get zakatNisabThreshold => 'নিসাব পরিমাণ';

  @override
  String get zakatPayAction => 'যাকাত পরিশোধ রেকর্ড করুন';

  @override
  String get smsInboxTitle => 'এসএমএস থেকে';

  @override
  String get smsPasteAction => 'এসএমএস পেস্ট';

  @override
  String get smsPasteHint => 'bKash, Nagad বা ব্যাংকের এসএমএস পেস্ট করুন';

  @override
  String get smsSenderLabel => 'প্রেরক (ঐচ্ছিক)';

  @override
  String get smsSwipeHint => 'সেভ করতে ডানে, বাদ দিতে বামে সোয়াইপ করুন';

  @override
  String get smsIgnoreAction => 'বাদ দিন';

  @override
  String get smsEditAction => 'সম্পাদনা';

  @override
  String get smsEmptyTitle => 'কোনো অপেক্ষমাণ এসএমএস নেই';

  @override
  String get smsEmptyBody =>
      'যেকোনো সময় ব্যাংক বা ওয়ালেট এসএমএস পেস্ট করুন। সবকিছু ফোনেই প্রসেস হয়।';

  @override
  String get smsSavedAsHeader => 'সেভ হবে';

  @override
  String get smsPaidTo => 'প্রাপক';

  @override
  String get smsReceivedFrom => 'প্রেরক';

  @override
  String get smsParseError => 'এই এসএমএসে কোনো পরিমাণ পাওয়া যায়নি।';

  @override
  String smsOfTotal(int index, int total) {
    return '$index / $total';
  }

  @override
  String get settingsTitle => 'সেটিংস';

  @override
  String settingsVersion(String version) {
    return 'সংস্করণ $version';
  }

  @override
  String get settingsCustomize => 'কাস্টমাইজ';

  @override
  String get settingsCustomizeSub => 'থিম, রঙ, আইকন';

  @override
  String get settingsBackupSub => 'JSON ব্যাকআপ ও CSV এক্সপোর্ট';

  @override
  String get settingsGroupLanguageMoney => 'ভাষা ও মুদ্রা';

  @override
  String get settingsBanglaNumerals => 'বাংলা সংখ্যা';

  @override
  String get settingsBanglaNumeralsSub => '1,234-এর বদলে ১,২৩৪ দেখান';

  @override
  String get settingsMainCurrency => 'মূল মুদ্রা';

  @override
  String get settingsGroupPrivacy => 'গোপনীয়তা';

  @override
  String get settingsHideOnOpen => 'খোলার সময় পরিমাণ লুকান';

  @override
  String get settingsHideOnOpenSub => 'কার্ডে ট্যাপ করে পরিমাণ দেখুন';

  @override
  String get settingsGroupAutomation => 'স্বয়ংক্রিয়';

  @override
  String get settingsSmsInbox => 'এসএমএস ইনবক্স';

  @override
  String get settingsSmsInboxSub => 'bKash, Nagad ও ব্যাংক বার্তা ফোনেই পড়ুন';

  @override
  String get settingsGroupOrganize => 'সাজান';

  @override
  String settingsCategoriesSub(int expense, int income) {
    return '$expense খরচ, $income আয়';
  }

  @override
  String get settingsGroupData => 'আপনার ডাটা';

  @override
  String get customizeTitle => 'কাস্টমাইজ';

  @override
  String get customizeTheme => 'থিম';

  @override
  String get customizeThemeAuto => 'অটো';

  @override
  String get customizeThemeLight => 'লাইট';

  @override
  String get customizeThemeDark => 'ডার্ক';

  @override
  String get customizePureBlack => 'ডার্ক মোডে পিওর ব্ল্যাক';

  @override
  String get customizePureBlackSub => 'AMOLED স্ক্রিনে ব্যাটারি বাঁচায়';

  @override
  String get customizeIconStyle => 'ক্যাটাগরি আইকন স্টাইল';

  @override
  String get customizeClassic => 'ক্লাসিক';

  @override
  String get customizeSimple => 'সিম্পল';

  @override
  String get customizeAccentColor => 'অ্যাকসেন্ট রঙ';

  @override
  String get customizeMoreColors => 'আরও রঙ';

  @override
  String get customizeLedgerLines => 'খাতার লাইন';

  @override
  String get customizeLedgerLinesSub => 'তালিকার পেছনে রুলড লাইন';

  @override
  String get customizeShowPaisa => 'পয়সা দেখান';

  @override
  String get customizeShowPaisaSub => '৳ ১,২৪০.০০ এর মতো পরিমাণ';

  @override
  String get customizeNumberStyle => 'সংখ্যার ধরন';

  @override
  String get customizeMoneyTabStyle => 'মানি ট্যাব স্টাইল';

  @override
  String get customizeMoneyTabSub => 'অ্যাকাউন্ট, সোনা ও ঋণ যেভাবে দেখাবে';

  @override
  String get customizeClassicSub => 'একটি খাতার তালিকা';

  @override
  String get customizeModern => 'মডার্ন';

  @override
  String get customizeModernSub => 'বক্স এবং কার্ড';

  @override
  String get customizeNavbarStyle => 'ন্যাভবার স্টাইল';

  @override
  String get customizeNavbarStyleSub =>
      'ভাসমান ক্যাপসুল বা ক্লাসিক ডকড বার বেছে নিন';

  @override
  String get customizeNavbarClassicSub => 'হোম, +, মানি বার';

  @override
  String get customizeNavbarModernSub => 'ভাসমান ক্যাপসুল + বাটন';

  @override
  String get notificationsEmptyTitle => 'সব আপডেট দেখা হয়েছে';

  @override
  String get notificationsEmptySub =>
      'বকেয়া বিল, বাজেট সতর্কতা, পেন্ডিং SMS ও ব্যাকআপ রিমাইন্ডার এখানে দেখাবে।';

  @override
  String get notificationsOverdueBill => 'মেয়াদোত্তীর্ণ বিল';

  @override
  String get notificationsDueBill => 'বকেয়া বিল';

  @override
  String get notificationsBudgetNear => 'বাজেট সীমার কাছাকাছি';

  @override
  String get notificationsBudgetOver => 'বাজেট ছাড়িয়ে গেছে';

  @override
  String notificationsPendingSms(int count) {
    return '$countটি পেন্ডিং SMS পর্যালোচনার জন্য';
  }

  @override
  String get notificationsBackupDue => 'ব্যাকআপ নেওয়া প্রয়োজন';

  @override
  String get notificationsBackupDueSub =>
      'আপনার এনক্রিপ্টেড খাতা নিরাপদ রাখতে ব্যাকআপ নিন।';

  @override
  String get settingsCheckUpdates => 'আপডেট খুঁজুন';

  @override
  String get updateUpToDate => 'আপনি সর্বশেষ সংস্করণ ব্যবহার করছেন';

  @override
  String get updateDownloading => 'আপডেট ডাউনলোড হচ্ছে...';
}
