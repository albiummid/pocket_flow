import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';

final class NotepadItem {
  const NotepadItem(this.title, this.amount);

  final String title;
  final Money amount;
}

final class NotepadResult {
  const NotepadResult({
    required this.items,
    required this.skipped,
    required this.total,
    required this.note,
  });

  final List<NotepadItem> items;

  /// Lines with no usable amount.
  final List<String> skipped;
  final Money total;

  /// The original text, kept as the transaction's description.
  final String note;
}

/// Parses the quick-expense notepad. One item per line:
///
///   `Rice - 240`, `Eggs - 12 x 13`, `Oil 1,240`
///
/// A product (`12 x 13`, `12*13`, `12×13`) multiplies exactly; decimals are
/// handled with integer arithmetic. The result is one expense (the total)
/// with the whole text as its description.
final class NotepadParser {
  const NotepadParser({required this.currency});

  final Currency currency;

  static final _trailing = RegExp(
    r'(\d[\d,]*(?:\.\d+)?(?:\s*[x×*]\s*\d[\d,]*(?:\.\d+)?)*)\s*$',
    caseSensitive: false,
  );

  NotepadResult parse(String text) {
    final cleaned = fromBanglaDigits(text);
    final items = <NotepadItem>[];
    final skipped = <String>[];

    for (final raw in cleaned.split('\n')) {
      final line = raw.trim();
      if (line.isEmpty) continue;
      final m = _trailing.firstMatch(line);
      if (m == null) {
        skipped.add(line);
        continue;
      }
      final amount = _evaluate(m.group(1)!);
      if (amount == null) {
        skipped.add(line);
        continue;
      }
      var title = line.substring(0, m.start).trim();
      title = title.replaceFirst(RegExp(r'[-–—:]\s*$'), '').trim();
      items.add(NotepadItem(title, amount));
    }

    return NotepadResult(
      items: items,
      skipped: skipped,
      total: Money.sum(items.map((i) => i.amount), currency),
      note: text.trim(),
    );
  }

  /// Multiplies the factors exactly and converts to minor units
  /// (round half up). Returns null if it does not fit the currency sensibly.
  Money? _evaluate(String expr) {
    final factors = expr.split(RegExp(r'\s*[x×*]\s*', caseSensitive: false));
    var units = BigInt.one;
    var scale = 0;
    for (final f in factors) {
      final clean = f.replaceAll(',', '');
      final parts = clean.split('.');
      final digits = parts[0] + (parts.length > 1 ? parts[1] : '');
      units *= BigInt.parse(digits);
      scale += parts.length > 1 ? parts[1].length : 0;
    }
    final target = currency.minorDigits;
    final BigInt minor;
    if (scale <= target) {
      minor = units * BigInt.from(10).pow(target - scale);
    } else {
      final div = BigInt.from(10).pow(scale - target);
      minor = (units * BigInt.two + div) ~/ (div * BigInt.two);
    }
    if (minor > BigInt.one << 53) return null;
    return Money(minor.toInt(), currency);
  }
}
