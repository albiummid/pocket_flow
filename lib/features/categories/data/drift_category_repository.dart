import 'package:drift/drift.dart';
import 'package:pocket_flow/data/database/app_database.dart';
import 'package:pocket_flow/features/categories/domain/category.dart';
import 'package:pocket_flow/features/categories/domain/category_repository.dart';

final class DriftCategoryRepository implements CategoryRepository {
  DriftCategoryRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Category>> watchAll() {
    return _db
        .select(_db.categories)
        .watch()
        .map(
          (rows) => [
            for (final r in rows)
              Category(
                id: r.id,
                nameEn: r.nameEn,
                nameBn: r.nameBn,
                kind: CategoryKind.values.byName(r.kind),
                iconKey: r.iconKey,
                colorKey: r.colorKey,
                parentId: r.parentId,
              ),
          ],
        );
  }

  @override
  Future<void> upsert(Category c) {
    return _db
        .into(_db.categories)
        .insertOnConflictUpdate(
          CategoriesCompanion(
            id: Value(c.id),
            nameEn: Value(c.nameEn),
            nameBn: Value(c.nameBn),
            kind: Value(c.kind.name),
            iconKey: Value(c.iconKey),
            colorKey: Value(c.colorKey),
            parentId: Value(c.parentId),
          ),
        );
  }
}
