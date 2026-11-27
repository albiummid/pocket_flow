import 'package:pocket_flow/core/money.dart';

enum NumberStyle {
  /// 2,48,350 (South Asian grouping).
  lakh,

  /// 248,350.
  international,
}

enum MinorDisplay {
  /// Show paisa only when the amount has some.
  whenNeeded,

  /// Always show them: ৳ 1,240.00.
  always,
}

/// Groups a string of digits using [style].
String groupDigits(String digits, NumberStyle style) {
  if (digits.length <= 3) return digits;
  final tail = digits.substring(digits.length - 3);
  var head = digits.substring(0, digits.length - 3);
  final size = style == NumberStyle.lakh ? 2 : 3;
  final groups = <String>[];
  while (head.length > size) {
    groups.insert(0, head.substring(head.length - size));
    head = head.substring(0, head.length - size);
  }
  groups.insert(0, head);
  return '${groups.join(',')},$tail';
}

const _zeroBn = 0x09E6;

String toBanglaDigits(String s) => s.replaceAllMapped(
  RegExp(r'\d'),
  (m) => String.fromCharCode(_zeroBn + int.parse(m[0]!)),
);

/// Converts Bangla digits (০-৯) to ASCII so they can be parsed.
String fromBanglaDigits(String s) => s.replaceAllMapped(
  RegExp('[\u09E6-\u09EF]'),
  (m) => String.fromCharCode(0x30 + m[0]!.codeUnitAt(0) - _zeroBn),
);

/// Turns [Money] into text the way the design shows it: `৳ 2,48,350`,
/// negatives as `−৳ 8,400` (a real minus sign).
final class AmountFormat {
  const AmountFormat({
    this.style = NumberStyle.lakh,
    this.minor = MinorDisplay.whenNeeded,
    this.bangla = false,
    this.symbol = true,
  });

  final NumberStyle style;
  final MinorDisplay minor;
  final bool bangla;
  final bool symbol;

  String format(Money money) {
    final c = money.currency;
    final abs = money.minor.abs();
    final whole = groupDigits('${abs ~/ c.factor}', style);
    final fracValue = abs % c.factor;
    final showFrac =
        c.minorDigits > 0 && (minor == MinorDisplay.always || fracValue != 0);
    var body = whole;
    if (showFrac) {
      body += '.${fracValue.toString().padLeft(c.minorDigits, '0')}';
    }
    if (bangla) body = toBanglaDigits(body);
    final prefix = symbol ? '${c.symbol} ' : '';
    return '${money.isNegative ? '\u2212' : ''}$prefix$body';
  }
}
