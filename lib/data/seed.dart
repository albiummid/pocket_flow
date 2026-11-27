import 'package:drift/drift.dart';
import 'package:pocket_flow/data/database/app_database.dart';

/// Default categories, shipped on first launch.
const defaultCategories = <(String, String, String, String, String, String)>[
  // id, English, Bangla, kind, iconKey, colorKey
  ('cat_groceries', 'Groceries', 'বাজার', 'expense', 'cart', 'mint'),
  (
    'cat_eating_out',
    'Eating out',
    'বাইরে খাওয়া',
    'expense',
    'restaurant',
    'coral',
  ),
  ('cat_transport', 'Transport', 'যাতায়াত', 'expense', 'bus', 'blue'),
  ('cat_bills', 'Bills', 'বিল', 'expense', 'bolt', 'indigo'),
  ('cat_rent', 'Rent', 'বাসা ভাড়া', 'expense', 'home', 'violet'),
  ('cat_shopping', 'Shopping', 'কেনাকাটা', 'expense', 'bag', 'pink'),
  ('cat_family', 'Family', 'পরিবার', 'expense', 'family', 'amber'),
  ('cat_health', 'Health', 'স্বাস্থ্য', 'expense', 'heart', 'rose'),
  ('cat_education', 'Education', 'শিক্ষা', 'expense', 'school', 'green'),
  ('cat_gifts', 'Gifts', 'উপহার', 'expense', 'gift', 'lilac'),
  ('cat_zakat', 'Zakat and sadaqah', 'যাকাত ও সদকা', 'expense', 'moon', 'sand'),
  ('cat_salary', 'Salary', 'বেতন', 'income', 'wallet', 'mint'),
];

Future<void> seedDefaultCategories(AppDatabase db) async {
  final existing = await db.select(db.categories).get();
  if (existing.isNotEmpty) return;
  await db.batch((b) {
    b.insertAll(db.categories, [
      for (final c in defaultCategories)
        CategoriesCompanion.insert(
          id: c.$1,
          nameEn: c.$2,
          nameBn: c.$3,
          kind: c.$4,
          iconKey: c.$5,
          colorKey: c.$6,
        ),
    ]);
  });
}

/// Loads the design's sample figures (debug builds and tests only).
///
/// After this runs, spendable accounts total ৳ 2,48,350, the credit card is
/// −৳ 8,400 and DPS is ৳ 1,20,000, whatever transactions are recorded:
/// opening balances are computed so the *current* balances hit those targets.
Future<void> seedSampleData(AppDatabase db, {required DateTime today}) async {
  final existing = await db.select(db.accounts).get();
  if (existing.isNotEmpty) return;
  await seedDefaultCategories(db);

  // id, name, type, target balance in paisa
  const accounts = <(String, String, String, int)>[
    ('acc_dbbl', 'Dutch-Bangla', 'bank', 14500000),
    ('acc_brac', 'Brac Bank', 'bank', 3200000),
    ('acc_bkash', 'bKash', 'wallet', 4235000),
    ('acc_nagad', 'Nagad', 'wallet', 1100000),
    ('acc_cash', 'Cash', 'cash', 1800000),
    ('acc_visa', 'City Visa', 'creditCard', -840000),
    ('acc_dps', 'DPS', 'savings', 12000000),
  ];

  DateTime at(int day, int hour, [int minute = 0]) =>
      DateTime(today.year, today.month, day, hour, minute);

  // id, kind, paisa, account, category, title, when
  final txs = <(String, String, int, String, String?, String, DateTime)>[
    (
      'tx_salary',
      'income',
      8500000,
      'acc_dbbl',
      'cat_salary',
      'Salary',
      at(1, 10),
    ),
    (
      'tx_rent',
      'expense',
      1800000,
      'acc_dbbl',
      'cat_rent',
      'House rent',
      at(2, 9),
    ),
    (
      'tx_desco',
      'expense',
      215000,
      'acc_bkash',
      'cat_bills',
      'DESCO electricity',
      at(3, 18),
    ),
    (
      'tx_lunch',
      'expense',
      32000,
      'acc_cash',
      'cat_eating_out',
      'Lunch',
      at(today.day, 13, 10),
    ),
    (
      'tx_bazar',
      'expense',
      124000,
      'acc_bkash',
      'cat_groceries',
      'Weekly bazar',
      at(today.day, 19, 40),
    ),
  ];

  final flow = <String, int>{};
  for (final t in txs) {
    final delta = t.$2 == 'income' ? t.$3 : -t.$3;
    flow[t.$4] = (flow[t.$4] ?? 0) + delta;
  }

  await db.batch((b) {
    b.insertAll(db.accounts, [
      for (final a in accounts)
        AccountsCompanion.insert(
          id: a.$1,
          name: a.$2,
          type: a.$3,
          openingMinor: Value(a.$4 - (flow[a.$1] ?? 0)),
        ),
    ]);
    b.insertAll(db.transactions, [
      for (final t in txs)
        TransactionsCompanion.insert(
          id: t.$1,
          kind: t.$2,
          amountMinor: t.$3,
          currencyCode: 'BDT',
          accountId: t.$4,
          categoryId: Value(t.$5),
          title: Value(t.$6),
          occurredAt: t.$7,
          createdAt: t.$7,
        ),
    ]);
  });
}
