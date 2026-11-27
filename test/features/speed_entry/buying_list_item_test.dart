import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/speed_entry/domain/buying_list_item.dart';

void main() {
  test('lineMinor multiplies unitPriceMinor by qty', () {
    const item = BuyingListItem(
      id: 'b1',
      name: 'Potato',
      unit: 'per kg',
      unitPriceMinor: 6000,
      qty: 2,
      done: true,
      currencyCode: 'BDT',
    );
    expect(item.lineMinor, 12000);
    expect(item.currency, Currency.bdt);
    expect(item.unitPrice, const Money(6000, Currency.bdt));
    expect(item.lineTotal, const Money(12000, Currency.bdt));
  });

  test('defaults and copyWith update qty and done', () {
    const item = BuyingListItem(id: 'b2', name: 'Onion', unitPriceMinor: 9000);
    expect(item.unit, '');
    expect(item.qty, 1);
    expect(item.done, isFalse);
    expect(item.currencyCode, 'BDT');
    expect(item.lineMinor, 9000);

    final updated = item.copyWith(qty: 3, done: true);
    expect(updated.qty, 3);
    expect(updated.done, isTrue);
    expect(updated.lineMinor, 27000);
  });
}
