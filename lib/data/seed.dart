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
    b.insertAll(db.plannedPayments, [
      PlannedPaymentsCompanion.insert(
        id: 'plan_recharge',
        title: 'Mobile recharge',
        kind: 'expense',
        amountMinor: 65000,
        accountId: 'acc_bkash',
        categoryId: const Value('cat_bills'),
        dueDate: DateTime(today.year, today.month, today.day - 5, 9),
        repeat: const Value('monthly'),
      ),
      PlannedPaymentsCompanion.insert(
        id: 'plan_desco',
        title: 'DESCO electricity',
        kind: 'expense',
        amountMinor: 215000,
        accountId: 'acc_bkash',
        categoryId: const Value('cat_bills'),
        dueDate: at(today.day, 20),
        repeat: const Value('monthly'),
      ),
      PlannedPaymentsCompanion.insert(
        id: 'plan_internet',
        title: 'Internet',
        kind: 'expense',
        amountMinor: 100000,
        accountId: 'acc_bkash',
        categoryId: const Value('cat_bills'),
        dueDate: DateTime(today.year, today.month, today.day + 2, 9),
        repeat: const Value('monthly'),
        autoRecord: const Value(true),
      ),
      PlannedPaymentsCompanion.insert(
        id: 'plan_rent',
        title: 'House rent',
        kind: 'expense',
        amountMinor: 1800000,
        accountId: 'acc_dbbl',
        categoryId: const Value('cat_rent'),
        dueDate: DateTime(today.year, today.month + 1, 1, 10),
        repeat: const Value('monthly'),
      ),
      PlannedPaymentsCompanion.insert(
        id: 'plan_titas',
        title: 'Titas gas',
        kind: 'expense',
        amountMinor: 108000,
        accountId: 'acc_bkash',
        categoryId: const Value('cat_bills'),
        dueDate: DateTime(today.year, today.month, today.day - 1, 10),
        repeat: const Value('once'),
        status: const Value('paid'),
        paidAt: Value(DateTime(today.year, today.month, today.day - 1, 10)),
      ),
    ]);
    b.insertAll(db.budgets, [
      BudgetsCompanion.insert(
        id: 'bud_groceries',
        categoryId: 'cat_groceries',
        limitMinor: 1500000,
      ),
      BudgetsCompanion.insert(
        id: 'bud_eating_out',
        categoryId: 'cat_eating_out',
        limitMinor: 500000,
      ),
      BudgetsCompanion.insert(
        id: 'bud_transport',
        categoryId: 'cat_transport',
        limitMinor: 600000,
      ),
    ]);
    b.insertAll(db.goals, [
      GoalsCompanion.insert(
        id: 'goal_emergency',
        name: 'Emergency fund',
        targetMinor: 5000000,
        savedMinor: const Value(2100000),
        colorKey: const Value('indigo'),
      ),
      GoalsCompanion.insert(
        id: 'goal_eid',
        name: 'Eid shopping',
        targetMinor: 2000000,
        savedMinor: const Value(1340000),
        colorKey: const Value('amber'),
      ),
      GoalsCompanion.insert(
        id: 'goal_laptop',
        name: 'New laptop',
        targetMinor: 1500000,
        savedMinor: const Value(375000),
        colorKey: const Value('pink'),
      ),
    ]);
    b.insertAll(db.buyingListItems, [
      BuyingListItemsCompanion.insert(
        id: 'buy_rice',
        name: 'Rice',
        unit: const Value('5 kg bag'),
        unitPriceMinor: 42000,
        qty: const Value(1),
        done: const Value(true),
      ),
      BuyingListItemsCompanion.insert(
        id: 'buy_oil',
        name: 'Soybean oil',
        unit: const Value('2 L'),
        unitPriceMinor: 38000,
        qty: const Value(1),
        done: const Value(true),
      ),
      BuyingListItemsCompanion.insert(
        id: 'buy_eggs',
        name: 'Eggs',
        unit: const Value('per dozen'),
        unitPriceMinor: 15600,
        qty: const Value(1),
        done: const Value(true),
      ),
      BuyingListItemsCompanion.insert(
        id: 'buy_potato',
        name: 'Potato',
        unit: const Value('per kg'),
        unitPriceMinor: 6000,
        qty: const Value(2),
        done: const Value(true),
      ),
      BuyingListItemsCompanion.insert(
        id: 'buy_onion',
        name: 'Onion',
        unit: const Value('per kg'),
        unitPriceMinor: 9000,
        qty: const Value(1),
        done: const Value(false),
      ),
      BuyingListItemsCompanion.insert(
        id: 'buy_lentils',
        name: 'Lentils',
        unit: const Value('per kg'),
        unitPriceMinor: 14000,
        qty: const Value(1),
        done: const Value(false),
      ),
      BuyingListItemsCompanion.insert(
        id: 'buy_soap',
        name: 'Dish soap',
        unit: const Value('each'),
        unitPriceMinor: 4500,
        qty: const Value(2),
        done: const Value(false),
      ),
      BuyingListItemsCompanion.insert(
        id: 'buy_milk',
        name: 'Milk',
        unit: const Value('1 L pack'),
        unitPriceMinor: 9500,
        qty: const Value(2),
        done: const Value(false),
      ),
    ]);
    b.insertAll(db.goldRates, [
      GoldRatesCompanion.insert(
        id: 'rate_gold',
        metal: 'gold',
        ratePerGramMinor: 1200000, // ৳ 12,000 / g (24K)
        updatedAt: today,
      ),
      GoldRatesCompanion.insert(
        id: 'rate_silver',
        metal: 'silver',
        ratePerGramMinor: 20000, // ৳ 200 / g
        updatedAt: today,
      ),
    ]);
    b.insertAll(db.jewelryItems, [
      JewelryItemsCompanion.insert(
        id: 'jwl_necklace',
        name: 'Wedding necklace',
        metal: 'gold',
        purity: '22K',
        weightMg: 2 * 11664 + 4 * 729, // 2 vori 4 ana
        ownerId: const Value('wife'),
        location: const Value('Bank locker'),
        purchasedAt: Value(DateTime(2019, 3, 15)),
        purchasePriceMinor: const Value(16500000),
        makingChargeMinor: const Value(1400000),
        notes: const Value('Hallmarked'),
      ),
      JewelryItemsCompanion.insert(
        id: 'jwl_bangles',
        name: 'Bangles, pair',
        metal: 'gold',
        purity: '22K',
        weightMg: 1 * 11664 + 8 * 729, // 1 vori 8 ana
        ownerId: const Value('mother'),
        location: const Value('Home safe'),
      ),
      JewelryItemsCompanion.insert(
        id: 'jwl_ring',
        name: 'Ring',
        metal: 'gold',
        purity: '21K',
        weightMg: 6 * 729, // 6 ana
        ownerId: const Value('self'),
      ),
      JewelryItemsCompanion.insert(
        id: 'jwl_earrings',
        name: 'Earrings',
        metal: 'gold',
        purity: '18K',
        weightMg: 4 * 729, // 4 ana
        ownerId: const Value('household'),
      ),
    ]);
  });
}
