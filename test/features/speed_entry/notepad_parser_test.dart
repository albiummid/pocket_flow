import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/speed_entry/domain/notepad_parser.dart';

void main() {
  const parser = NotepadParser(currency: Currency.bdt);

  test('sums lines, multiplies "12 x 13", keeps the text as the note', () {
    const text = 'Rice - 240\nEggs - 12 x 13\nOil 1,240\nTea';
    final r = parser.parse(text);
    expect(r.items.map((i) => i.title), ['Rice', 'Eggs', 'Oil']);
    expect(r.items.map((i) => i.amount.minor), [24000, 15600, 124000]);
    expect(r.total, const Money(163600, Currency.bdt));
    expect(r.skipped, ['Tea']);
    expect(r.note, text);
  });

  test('product symbols x, × and * are equivalent', () {
    for (final line in ['a - 12 x 13', 'a - 12×13', 'a - 12*13']) {
      expect(
        parser.parse(line).total,
        const Money(15600, Currency.bdt),
        reason: line,
      );
    }
  });

  test('decimals multiply exactly', () {
    expect(
      parser.parse('milk - 2.5 x 4').total,
      const Money(1000, Currency.bdt),
    );
  });

  test('extra decimals round half up to paisa', () {
    expect(parser.parse('x - 0.333 x 3').total, const Money(100, Currency.bdt));
  });

  test('Bangla digits and blank lines', () {
    final r = parser.parse('চাল - ২৪০\n\nডাল - ১২ x ১৩');
    expect(r.total, const Money(39600, Currency.bdt));
  });

  test('empty input has a zero total', () {
    final r = parser.parse('');
    expect(r.items, isEmpty);
    expect(r.total, const Money.zero(Currency.bdt));
  });

  test('an uppercase X multiplies and never throws', () {
    final r = parser.parse('Eggs 12 X 13');
    expect(r.items.single.amount, const Money(15600, Currency.bdt));
    expect(r.skipped, isEmpty);
  });

  test('an absurdly large number is skipped, not thrown', () {
    final r = parser.parse('x - ${'9' * 40}');
    expect(r.items, isEmpty);
    expect(r.skipped, hasLength(1));
  });
}
