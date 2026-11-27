import 'package:drift/drift.dart';
import 'package:pocket_flow/data/database/app_database.dart';
import 'package:pocket_flow/features/speed_entry/domain/buying_list_item.dart';
import 'package:pocket_flow/features/speed_entry/domain/buying_list_repository.dart';

final class DriftBuyingListRepository implements BuyingListRepository {
  DriftBuyingListRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<BuyingListItem>> watchAll() {
    return _db
        .select(_db.buyingListItems)
        .watch()
        .map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Future<void> upsert(BuyingListItem item) {
    return _db.transaction(() async {
      await _db
          .into(_db.buyingListItems)
          .insertOnConflictUpdate(
            BuyingListItemsCompanion(
              id: Value(item.id),
              name: Value(item.name),
              unit: Value(item.unit),
              unitPriceMinor: Value(item.unitPriceMinor),
              qty: Value(item.qty),
              done: Value(item.done),
              currencyCode: Value(item.currencyCode),
            ),
          );
    });
  }

  @override
  Future<void> delete(String id) {
    return _db.transaction(() async {
      await (_db.delete(
        _db.buyingListItems,
      )..where((t) => t.id.equals(id))).go();
    });
  }

  @override
  Future<void> clearDone() {
    return _db.transaction(() async {
      await (_db.delete(
        _db.buyingListItems,
      )..where((t) => t.done.equals(true))).go();
    });
  }

  BuyingListItem _toDomain(BuyingListItemRow r) => BuyingListItem(
    id: r.id,
    name: r.name,
    unit: r.unit,
    unitPriceMinor: r.unitPriceMinor,
    qty: r.qty,
    done: r.done,
    currencyCode: r.currencyCode,
  );
}
