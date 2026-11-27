import 'package:pocket_flow/features/speed_entry/domain/buying_list_item.dart';

abstract interface class BuyingListRepository {
  Stream<List<BuyingListItem>> watchAll();

  Future<void> upsert(BuyingListItem item);

  Future<void> delete(String id);

  Future<void> clearDone();
}
