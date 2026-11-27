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
  String get tabToday => 'আজ';

  @override
  String get tabPlan => 'পরিকল্পনা';

  @override
  String get tabMoney => 'টাকা';

  @override
  String get tabAssets => 'সম্পদ';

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
}
