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

@DriftDatabase(tables: [Accounts, Categories, Transactions])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    // Add one step per schema bump here, with a test per step:
    // onUpgrade: stepByStep(from1To2: (m, schema) async { ... }),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
