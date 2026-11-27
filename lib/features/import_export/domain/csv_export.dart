import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/categories/domain/category.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

/// Exports [transactions] to RFC-4180 CSV text.
String exportTransactionsCsv(
  List<Transaction> transactions, {
  Map<String, Account> accounts = const {},
  Map<String, Category> categories = const {},
}) {
  final buf = StringBuffer()
    ..writeln(
      'id,date,kind,amount,currency,account,to_account,category,title,note,source',
    );
  for (final tx in transactions) {
    final accountName = accounts[tx.accountId]?.name ?? tx.accountId;
    final toName = tx.toAccountId == null
        ? ''
        : (accounts[tx.toAccountId!]?.name ?? tx.toAccountId!);
    final catName = tx.categoryId == null
        ? ''
        : (categories[tx.categoryId!]?.nameEn ?? tx.categoryId!);
    final amountStr = AmountFormat(
      style: NumberStyle.international,
      minor: MinorDisplay.whenNeeded,
      symbol: false,
    ).format(tx.amount);
    final row = [
      tx.id,
      tx.occurredAt.toIso8601String(),
      tx.kind.name,
      amountStr,
      tx.currencyCode,
      accountName,
      toName,
      catName,
      tx.title,
      tx.note,
      tx.source.name,
    ].map(_csvCell).join(',');
    buf.writeln(row);
  }
  return buf.toString();
}

String _csvCell(String raw) {
  if (raw.contains(',') ||
      raw.contains('"') ||
      raw.contains('\n') ||
      raw.contains('\r')) {
    return '"${raw.replaceAll('"', '""')}"';
  }
  return raw;
}
