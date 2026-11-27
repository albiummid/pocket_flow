import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

/// Words that identify an account in quick-add text (`bkash`, `dutch bangla`).
final class AccountAlias {
  const AccountAlias({required this.accountId, required this.names});

  final String accountId;
  final List<String> names;
}

final class QuickAddResult {
  const QuickAddResult({
    required this.kind,
    required this.title,
    required this.amount,
    required this.accountId,
  });

  final TransactionKind kind;
  final String title;
  final Money? amount;
  final String? accountId;
}

/// Turns one typed line such as `bazar 1240 bkash` into a draft transaction.
///
///  * the LAST number in the line is the amount (`rice 2kg 240` is 240);
///  * `1.2k` means 1,200; commas and Bangla digits are accepted;
///  * a leading `+` makes it income;
///  * a word matching an account alias picks the account and is removed.
final class QuickAddParser {
  const QuickAddParser({required this.currency});

  final Currency currency;

  static final _number = RegExp(
    r'^(\d[\d,]*)(?:\.(\d+))?(k)?$',
    caseSensitive: false,
  );

  static const _incomeKeywords = <String>{
    'salary',
    'বেতন',
    'bonus',
    'বোনাস',
    'income',
    'আয়',
  };

  QuickAddResult parse(String input, {List<AccountAlias> accounts = const []}) {
    var text = fromBanglaDigits(input.trim());
    var kind = TransactionKind.expense;
    if (text.startsWith('+')) {
      kind = TransactionKind.income;
      text = text.substring(1).trimLeft();
    }

    final tokens = text.isEmpty ? <String>[] : text.split(RegExp(r'\s+'));

    Money? amount;
    var amountIndex = -1;
    for (var i = tokens.length - 1; i >= 0; i--) {
      final parsed = _parseAmount(tokens[i]);
      if (parsed != null) {
        amount = parsed;
        amountIndex = i;
        break;
      }
    }

    final rest = <String>[
      for (var i = 0; i < tokens.length; i++)
        if (i != amountIndex) tokens[i],
    ];

    if (kind == TransactionKind.expense &&
        rest.any((t) => _incomeKeywords.contains(t.toLowerCase()))) {
      kind = TransactionKind.income;
    }

    String? accountId;
    for (final alias in accounts) {
      for (final name in alias.names) {
        final words = name.toLowerCase().split(RegExp(r'\s+'));
        final at = _indexOfPhrase(
          rest.map((t) => t.toLowerCase()).toList(),
          words,
        );
        if (at >= 0) {
          accountId = alias.accountId;
          rest.removeRange(at, at + words.length);
          break;
        }
      }
      if (accountId != null) break;
    }

    return QuickAddResult(
      kind: kind,
      title: rest.join(' ').trim(),
      amount: amount,
      accountId: accountId,
    );
  }

  Money? _parseAmount(String token) {
    final m = _number.firstMatch(token);
    if (m == null) return null;
    final whole = m.group(1)!.replaceAll(',', '');
    final frac = m.group(2) ?? '';
    if (frac.length > currency.minorDigits) return null;
    var minor = BigInt.parse(whole + frac.padRight(currency.minorDigits, '0'));
    if (m.group(3) != null) minor *= BigInt.from(1000);
    // Too large to be a real amount (and to fit an int safely): not an amount.
    if (minor > BigInt.one << 53) return null;
    return Money(minor.toInt(), currency);
  }

  static int _indexOfPhrase(List<String> haystack, List<String> phrase) {
    for (var i = 0; i + phrase.length <= haystack.length; i++) {
      var ok = true;
      for (var j = 0; j < phrase.length; j++) {
        if (haystack[i + j] != phrase[j]) {
          ok = false;
          break;
        }
      }
      if (ok) return i;
    }
    return -1;
  }
}
