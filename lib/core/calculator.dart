/// Exact arithmetic for the keypad calculator: `+ − × ÷`, brackets and
/// decimals, evaluated with rational numbers so money never touches a double.
final class Calculator {
  const Calculator._();

  /// Evaluates [expression] and returns the result as hundredths (two decimal
  /// places, rounded half away from zero), or null when the text is not a
  /// valid sum (bad syntax, empty, or division by zero).
  static int? evaluateHundredths(String expression) {
    final parser = _Parser(expression);
    final value = parser.parse();
    if (value == null) return null;
    final scaled = value.num * BigInt.from(100);
    final negative = scaled.isNegative;
    final n = scaled.abs();
    var q = n ~/ value.den;
    final r = n % value.den;
    if (r * BigInt.two >= value.den) q += BigInt.one;
    final result = negative ? -q : q;
    return result.isValidInt ? result.toInt() : null;
  }

  /// Formats hundredths as a plain decimal string (`1240.5` becomes `1240.5`,
  /// `124000` becomes `1240`), the shape `Money.parse` accepts.
  static String hundredthsToPlain(int hundredths) {
    final sign = hundredths < 0 ? '-' : '';
    final abs = hundredths.abs();
    final whole = abs ~/ 100;
    final frac = abs % 100;
    if (frac == 0) return '$sign$whole';
    final f = frac.toString().padLeft(2, '0').replaceFirst(RegExp(r'0$'), '');
    return '$sign$whole.$f';
  }
}

final class _Rat {
  _Rat(BigInt n, BigInt d) : num = d.isNegative ? -n : n, den = d.abs() {
    final g = num.gcd(den);
    if (g > BigInt.one) {
      num = num ~/ g;
      den = den ~/ g;
    }
  }

  BigInt num;
  BigInt den;

  _Rat operator +(_Rat o) => _Rat(num * o.den + o.num * den, den * o.den);
  _Rat operator -(_Rat o) => _Rat(num * o.den - o.num * den, den * o.den);
  _Rat operator *(_Rat o) => _Rat(num * o.num, den * o.den);
  _Rat operator /(_Rat o) => _Rat(num * o.den, den * o.num);
  _Rat operator -() => _Rat(-num, den);
}

class _Parser {
  _Parser(String source)
    : _s = source
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('−', '-')
          .replaceAll(' ', '');

  final String _s;
  int _i = 0;
  bool _failed = false;

  _Rat? parse() {
    if (_s.isEmpty) return null;
    final v = _expr();
    if (_failed || _i != _s.length) return null;
    return v;
  }

  String? get _peek => _i < _s.length ? _s[_i] : null;

  _Rat _expr() {
    var v = _term();
    while (!_failed && (_peek == '+' || _peek == '-')) {
      final op = _s[_i++];
      final r = _term();
      v = op == '+' ? v + r : v - r;
    }
    return v;
  }

  _Rat _term() {
    var v = _factor();
    while (!_failed && (_peek == '*' || _peek == '/')) {
      final op = _s[_i++];
      final r = _factor();
      if (op == '/') {
        if (r.num == BigInt.zero) {
          _failed = true;
          return v;
        }
        v = v / r;
      } else {
        v = v * r;
      }
    }
    return v;
  }

  _Rat _factor() {
    if (_peek == '-') {
      _i++;
      return -_factor();
    }
    if (_peek == '(') {
      _i++;
      final v = _expr();
      if (_peek != ')') {
        _failed = true;
        return v;
      }
      _i++;
      return v;
    }
    return _number();
  }

  _Rat _number() {
    final start = _i;
    while (_i < _s.length && _isDigit(_s[_i])) {
      _i++;
    }
    final whole = _s.substring(start, _i);
    var frac = '';
    if (_peek == '.') {
      _i++;
      final fs = _i;
      while (_i < _s.length && _isDigit(_s[_i])) {
        _i++;
      }
      frac = _s.substring(fs, _i);
    }
    if (whole.isEmpty && frac.isEmpty) {
      _failed = true;
      return _Rat(BigInt.zero, BigInt.one);
    }
    final digits = (whole.isEmpty ? '0' : whole) + frac;
    return _Rat(BigInt.parse(digits), BigInt.from(10).pow(frac.length));
  }

  static bool _isDigit(String c) =>
      c.codeUnitAt(0) >= 0x30 && c.codeUnitAt(0) <= 0x39;
}
