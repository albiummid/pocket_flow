import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

/// Raw file picked by the user.
final class ImportSource {
  const ImportSource({required this.fileName, required this.text});

  final String fileName;
  final String text;
}

/// One row read from another app, before it becomes a [Transaction].
final class ImportedTransaction {
  const ImportedTransaction({
    required this.kind,
    required this.amount,
    required this.occurredAt,
    this.accountName,
    this.toAccountName,
    this.categoryName,
    this.title = '',
    this.note = '',
  });

  final TransactionKind kind;
  final Money amount;
  final DateTime occurredAt;
  final String? accountName;
  final String? toAccountName;
  final String? categoryName;
  final String title;
  final String note;
}

final class ImportRowError {
  const ImportRowError(this.line, this.reason);

  final int line;
  final String reason;
}

final class ImportPreview {
  const ImportPreview({required this.rows, required this.errors});

  final List<ImportedTransaction> rows;
  final List<ImportRowError> errors;
}

/// One adapter per source app (Ivy Wallet, Monefy, ...) plus a generic CSV
/// column mapper. Adapters only read and describe; committing the rows is a
/// separate step that creates an undoable import batch.
abstract interface class ImportAdapter {
  String get sourceId;

  String get displayName;

  bool canRead(ImportSource source);

  ImportPreview preview(ImportSource source);
}
