import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pocket_flow/core/money.dart';

part 'buying_list_item.freezed.dart';

@freezed
abstract class BuyingListItem with _$BuyingListItem {
  const factory BuyingListItem({
    required String id,
    required String name,
    @Default('') String unit,
    required int unitPriceMinor,
    @Default(1) int qty,
    @Default(false) bool done,
    @Default('BDT') String currencyCode,
  }) = _BuyingListItem;

  const BuyingListItem._();

  Currency get currency => Currency.byCode(currencyCode);

  int get lineMinor => unitPriceMinor * qty;

  Money get unitPrice => Money(unitPriceMinor, currency);

  Money get lineTotal => Money(lineMinor, currency);
}
