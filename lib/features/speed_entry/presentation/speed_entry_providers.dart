import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/features/speed_entry/domain/buying_list_item.dart';

final buyingListItemsProvider =
    StreamProvider.autoDispose<List<BuyingListItem>>(
      (ref) => ref.watch(buyingListRepositoryProvider).watchAll(),
    );
