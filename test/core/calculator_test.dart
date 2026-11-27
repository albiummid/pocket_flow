import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/core/calculator.dart';

void main() {
  int? eval(String s) => Calculator.evaluateHundredths(s);

  test('adds the design sample 10+30+10+10+30', () {
    expect(eval('10+30+10+10+30'), 9000);
  });

  test('precedence, brackets and unicode operators', () {
    expect(eval('2+3×4'), 1400);
    expect(eval('(2+3)×4'), 2000);
    expect(eval('100÷8'), 1250);
    expect(eval('10−3'), 700);
  });

  test('decimals are exact, not floating point', () {
    expect(eval('0.1+0.2'), 30);
    expect(eval('1240.5'), 124050);
  });

  test('rounds half away from zero to two places', () {
    expect(eval('1÷3'), 33);
    expect(eval('2÷3'), 67);
    expect(eval('0−2÷3'), -67);
  });

  test('invalid or empty input gives null', () {
    expect(eval(''), isNull);
    expect(eval('5÷0'), isNull);
    expect(eval('5+'), isNull);
    expect(eval('(5'), isNull);
    expect(eval('abc'), isNull);
  });

  test('hundredthsToPlain matches what Money.parse accepts', () {
    expect(Calculator.hundredthsToPlain(124000), '1240');
    expect(Calculator.hundredthsToPlain(124050), '1240.5');
    expect(Calculator.hundredthsToPlain(124005), '1240.05');
    expect(Calculator.hundredthsToPlain(-67), '-0.67');
  });
}
