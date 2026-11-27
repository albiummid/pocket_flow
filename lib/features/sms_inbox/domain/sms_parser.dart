import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

/// Parsed payment/income details extracted on-device from a bank or wallet SMS.
final class ParsedSms {
  const ParsedSms({
    required this.kind,
    required this.amount,
    required this.counterparty,
    required this.accountHint,
    required this.suggestedCategoryId,
    this.trxId,
    this.balanceAfter,
  });

  final TransactionKind kind;
  final Money amount;
  final String counterparty;
  final String? accountHint;
  final String? suggestedCategoryId;
  final String? trxId;
  final Money? balanceAfter;
}

/// On-device parser for Bangladeshi bank and mobile-wallet SMS alerts.
final class SmsParser {
  const SmsParser({this.defaultCurrency = Currency.bdt});

  final Currency defaultCurrency;

  static final _amountRe = RegExp(
    r'(?:Tk|BDT|৳)\s*([\d,]+(?:\.\d{1,2})?)',
    caseSensitive: false,
  );
  static final _balanceRe = RegExp(
    r'(?:Balance|Bal|Avl\s*Bal)[:\s]*(?:Tk|BDT|৳)\s*([\d,]+(?:\.\d{1,2})?)',
    caseSensitive: false,
  );
  static final _trxRe = RegExp(
    r'(?:TrxID|TxnID|Ref)[:\s]*([A-Z0-9]{6,})',
    caseSensitive: false,
  );
  static final _toMerchantRe = RegExp(
    r'(?:\bto\b|\bat\b)\s+([A-Za-z0-9 &._-]{2,32}?)(?:[.,;]|(?:\s+Fee)|(?:\s+Trx)|(?:\s+on\s)|$)',
    caseSensitive: false,
  );
  static final _fromRe = RegExp(
    r'\bfrom\s+([A-Za-z0-9 &._-]{2,32}?)(?:[.,;]|(?:\s+Fee)|(?:\s+Trx)|$)',
    caseSensitive: false,
  );

  ParsedSms? parse({required String sender, required String body}) {
    final normalized = fromBanglaDigits(body).trim();
    if (normalized.isEmpty) return null;

    final amtMatch = _amountRe.firstMatch(normalized);
    if (amtMatch == null) return null;

    final Money amount;
    try {
      amount = Money.parse(
        amtMatch.group(1)!.replaceAll(',', ''),
        defaultCurrency,
      );
    } on FormatException {
      return null;
    }
    if (!amount.isPositive) return null;

    final lower = '$sender $normalized'.toLowerCase();
    final isIncome =
        lower.contains('received') ||
        lower.contains('cash in') ||
        lower.contains('credited') ||
        lower.contains('deposit');
    final kind = isIncome ? TransactionKind.income : TransactionKind.expense;

    String? accountHint;
    if (lower.contains('bkash')) {
      accountHint = 'bkash';
    } else if (lower.contains('nagad')) {
      accountHint = 'nagad';
    } else if (lower.contains('rocket')) {
      accountHint = 'rocket';
    } else if (lower.contains('dbbl') || lower.contains('dutch')) {
      accountHint = 'dbbl';
    } else if (lower.contains('city') || lower.contains('visa')) {
      accountHint = 'visa';
    } else if (lower.contains('brac')) {
      accountHint = 'brac';
    }

    var counterparty = '';
    if (isIncome) {
      counterparty = _fromRe.firstMatch(normalized)?.group(1)?.trim() ?? '';
    } else {
      counterparty =
          _toMerchantRe.firstMatch(normalized)?.group(1)?.trim() ?? '';
    }
    if (counterparty.isEmpty) {
      counterparty = sender.trim();
    }

    Money? balanceAfter;
    final balMatch = _balanceRe.firstMatch(normalized);
    if (balMatch != null) {
      try {
        balanceAfter = Money.parse(
          balMatch.group(1)!.replaceAll(',', ''),
          defaultCurrency,
        );
      } on FormatException {
        balanceAfter = null;
      }
    }

    final trxId = _trxRe.firstMatch(normalized)?.group(1);

    return ParsedSms(
      kind: kind,
      amount: amount,
      counterparty: counterparty,
      accountHint: accountHint,
      suggestedCategoryId: _guessCategory(counterparty, kind),
      trxId: trxId,
      balanceAfter: balanceAfter,
    );
  }

  String? _guessCategory(String counterparty, TransactionKind kind) {
    if (kind == TransactionKind.income) return 'cat_salary';
    final l = counterparty.toLowerCase();
    if (l.contains('shwapno') ||
        l.contains('agora') ||
        l.contains('meenabazar') ||
        l.contains('chaldal') ||
        l.contains('bazar')) {
      return 'cat_groceries';
    }
    if (l.contains('desco') ||
        l.contains('dpdc') ||
        l.contains('titas') ||
        l.contains('wasa') ||
        l.contains('grameenphone') ||
        l.contains('robi')) {
      return 'cat_bills';
    }
    if (l.contains('foodpanda') || l.contains('pathao food')) {
      return 'cat_eating_out';
    }
    if (l.contains('uber') || l.contains('pathao')) {
      return 'cat_transport';
    }
    return 'cat_shopping';
  }
}
