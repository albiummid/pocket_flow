import 'package:drift/drift.dart';

part 'app_database.g.dart';

// Domain enums are stored as their `name` text and mapped in each feature's
// repository, so renaming a Dart enum never silently rewrites the schema.

@DataClassName('AccountRow')
class Accounts extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get type => text()();
  TextColumn get currencyCode => text().withDefault(const Constant('BDT'))();
  IntColumn get openingMinor => integer().withDefault(const Constant(0))();
  TextColumn get ownerId => text().withDefault(const Constant('household'))();
  BoolColumn get excludeFromTotals =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  TextColumn get colorKey => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CategoryRow')
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get nameEn => text()();
  TextColumn get nameBn => text()();
  TextColumn get kind => text()();
  TextColumn get iconKey => text()();
  TextColumn get colorKey => text()();
  TextColumn get parentId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TransactionRow')
@TableIndex(name: 'tx_occurred_at', columns: {#occurredAt})
@TableIndex(name: 'tx_account', columns: {#accountId})
class Transactions extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()();
  IntColumn get amountMinor => integer()();
  TextColumn get currencyCode => text()();
  @ReferenceName('outgoingTransactions')
  TextColumn get accountId => text().references(Accounts, #id)();
  @ReferenceName('incomingTransactions')
  TextColumn get toAccountId => text().nullable().references(Accounts, #id)();
  TextColumn get categoryId => text().nullable().references(Categories, #id)();
  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get occurredAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get source => text().withDefault(const Constant('manual'))();
  TextColumn get importBatchId => text().nullable()();
  TextColumn get recurringId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LoanRow')
class Loans extends Table {
  TextColumn get id => text()();
  TextColumn get personName => text()();
  TextColumn get direction => text()();
  IntColumn get principalMinor => integer()();
  IntColumn get paidMinor => integer().withDefault(const Constant(0))();
  TextColumn get currencyCode => text().withDefault(const Constant('BDT'))();
  DateTimeColumn get dueDate => dateTime().nullable()();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PlannedPaymentRow')
class PlannedPayments extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get kind => text()();
  IntColumn get amountMinor => integer()();
  TextColumn get currencyCode => text().withDefault(const Constant('BDT'))();
  TextColumn get accountId => text()();
  TextColumn get categoryId => text().nullable()();
  DateTimeColumn get dueDate => dateTime()();
  TextColumn get repeat => text().withDefault(const Constant('once'))();
  BoolColumn get autoRecord => boolean().withDefault(const Constant(false))();
  TextColumn get remindOffsets => text().withDefault(const Constant('0,1'))();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  DateTimeColumn get paidAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('BudgetRow')
class Budgets extends Table {
  TextColumn get id => text()();
  TextColumn get categoryId => text()();
  IntColumn get limitMinor => integer()();
  TextColumn get currencyCode => text().withDefault(const Constant('BDT'))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('GoalRow')
class Goals extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get targetMinor => integer()();
  IntColumn get savedMinor => integer().withDefault(const Constant(0))();
  TextColumn get currencyCode => text().withDefault(const Constant('BDT'))();
  TextColumn get accountId => text().nullable()();
  TextColumn get colorKey => text().withDefault(const Constant('violet'))();
  DateTimeColumn get deadline => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('BuyingListItemRow')
class BuyingListItems extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get unit => text().withDefault(const Constant(''))();
  IntColumn get unitPriceMinor => integer()();
  IntColumn get qty => integer().withDefault(const Constant(1))();
  BoolColumn get done => boolean().withDefault(const Constant(false))();
  TextColumn get currencyCode => text().withDefault(const Constant('BDT'))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('JewelryItemRow')
class JewelryItems extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get metal => text()();
  TextColumn get purity => text()();
  IntColumn get weightMg => integer()();
  IntColumn get stoneWeightMg => integer().withDefault(const Constant(0))();
  IntColumn get makingChargeMinor => integer().nullable()();
  IntColumn get purchasePriceMinor => integer().nullable()();
  DateTimeColumn get purchasedAt => dateTime().nullable()();
  TextColumn get ownerId => text().withDefault(const Constant('household'))();
  TextColumn get location => text().nullable()();
  TextColumn get photosJson => text().withDefault(const Constant('[]'))();
  TextColumn get model3dRef => text().nullable()();
  TextColumn get nfcTagId => text().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('GoldRateRow')
class GoldRates extends Table {
  TextColumn get id => text()();
  TextColumn get metal => text()();
  IntColumn get ratePerGramMinor => integer()();
  TextColumn get currencyCode => text().withDefault(const Constant('BDT'))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ImportBatchRow')
class ImportBatches extends Table {
  TextColumn get id => text()();
  TextColumn get sourceApp => text()();
  TextColumn get fileName => text()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get rowCount => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    Accounts,
    Categories,
    Transactions,
    Loans,
    PlannedPayments,
    Budgets,
    Goals,
    BuyingListItems,
    JewelryItems,
    GoldRates,
    ImportBatches,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(loans);
      }
      if (from < 3) {
        await m.createTable(plannedPayments);
        await m.createTable(budgets);
        await m.createTable(goals);
      }
      if (from < 4) {
        await m.createTable(buyingListItems);
      }
      if (from < 5) {
        await m.createTable(jewelryItems);
        await m.createTable(goldRates);
      }
      if (from < 6) {
        await m.createTable(importBatches);
      }
      if (from >= 3 && from < 7) {
        await m.addColumn(plannedPayments, plannedPayments.remindOffsets);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
