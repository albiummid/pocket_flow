import 'package:pocket_flow/features/jewelry/domain/gold_rate.dart';
import 'package:pocket_flow/features/jewelry/domain/jewelry_item.dart';

abstract interface class JewelryRepository {
  Stream<List<JewelryItem>> watchAll();

  Future<JewelryItem?> byId(String id);

  Future<void> upsert(JewelryItem item);

  Future<void> delete(String id);
}

abstract interface class GoldRateRepository {
  Stream<List<GoldRate>> watchAll();

  Future<void> upsert(GoldRate rate);
}
