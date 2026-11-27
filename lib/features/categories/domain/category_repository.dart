import 'package:pocket_flow/features/categories/domain/category.dart';

abstract interface class CategoryRepository {
  Stream<List<Category>> watchAll();

  Future<void> upsert(Category category);
}
