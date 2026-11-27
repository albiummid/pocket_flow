import 'package:drift/drift.dart';
import 'package:pocket_flow/data/database/app_database.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/accounts/domain/account_repository.dart';

final class DriftAccountRepository implements AccountRepository {
  DriftAccountRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Account>> watchAll() {
    final query = _db.select(_db.accounts)
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Stream<Account?> watchById(String id) {
    final query = _db.select(_db.accounts)..where((t) => t.id.equals(id));
    return query.watchSingleOrNull().map(
      (row) => row == null ? null : _toDomain(row),
    );
  }

  @override
  Future<Account?> byId(String id) async {
    final row = await (_db.select(
      _db.accounts,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  @override
  Future<void> upsert(Account a) {
    return _db
        .into(_db.accounts)
        .insertOnConflictUpdate(
          AccountsCompanion(
            id: Value(a.id),
            name: Value(a.name),
            type: Value(a.type.name),
            currencyCode: Value(a.currencyCode),
            openingMinor: Value(a.openingMinor),
            ownerId: Value(a.ownerId),
            excludeFromTotals: Value(a.excludeFromTotals),
            archived: Value(a.archived),
            colorKey: Value(a.colorKey),
          ),
        );
  }

  @override
  Future<void> setArchived(String id, {required bool archived}) {
    return (_db.update(_db.accounts)..where((t) => t.id.equals(id))).write(
      AccountsCompanion(archived: Value(archived)),
    );
  }

  Account _toDomain(AccountRow r) => Account(
    id: r.id,
    name: r.name,
    type: AccountType.values.byName(r.type),
    currencyCode: r.currencyCode,
    openingMinor: r.openingMinor,
    ownerId: r.ownerId,
    excludeFromTotals: r.excludeFromTotals,
    archived: r.archived,
    colorKey: r.colorKey,
  );
}
