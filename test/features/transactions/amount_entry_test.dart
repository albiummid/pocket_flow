import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/features/transactions/domain/amount_entry.dart';

AmountEntry type(String keys) {
  var e = const AmountEntry();
  for (final k in keys.split('')) {
    e = e.press(k);
  }
  return e;
}

void main() {
  test('types digits and drops a leading zero', () {
    expect(type('0012').text, '12');
    expect(type('1240').plain, '1240');
  });

  test('allows one point and two decimals', () {
    expect(type('12.505').text, '12.50');
    expect(type('1..2').text, '1.2');
    expect(type('.5').text, '0.5');
  });

  test('backspace and empty state', () {
    expect(type('12').press('⌫').text, '1');
    expect(const AmountEntry().press('⌫').text, '');
    expect(const AmountEntry().plain, isNull);
    expect(type('0').plain, isNull);
  });

  test('a trailing point is trimmed for parsing', () {
    expect(type('45.').plain, '45');
  });
}
