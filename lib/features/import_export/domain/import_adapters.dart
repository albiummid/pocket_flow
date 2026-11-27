import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/import_export/domain/import_adapter.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

/// Column mapping for arbitrary CSV files.
final class CsvColumnMapping {
  const CsvColumnMapping({
    required this.dateIndex,
    required this.amountIndex,
    this.titleIndex,
    this.categoryIndex,
    this.accountIndex,
    this.kindIndex,
    this.noteIndex,
    this.hasHeader = true,
  });

  final int dateIndex;
  final int amountIndex;
  final int? titleIndex;
  final int? categoryIndex;
  final int? accountIndex;
  final int? kindIndex;
  final int? noteIndex;
  final bool hasHeader;

  static CsvColumnMapping autoDetect(List<String> headers) {
    int find(List<String> candidates, int fallback) {
      for (var i = 0; i < headers.length; i++) {
        final h = headers[i].trim().toLowerCase();
        if (candidates.any(h.contains)) return i;
      }
      return fallback;
    }

    int? findOpt(List<String> candidates) {
      for (var i = 0; i < headers.length; i++) {
        final h = headers[i].trim().toLowerCase();
        if (candidates.any(h.contains)) return i;
      }
      return null;
    }

    return CsvColumnMapping(
      dateIndex: find(['date', 'time', 'occurred'], 0),
      amountIndex: find(['amount', 'sum', 'value'], 1),
      titleIndex: findOpt(['title', 'merchant', 'payee', 'name']),
      categoryIndex: findOpt(['category', 'group']),
      accountIndex: findOpt(['account', 'wallet', 'card']),
      kindIndex: findOpt(['type', 'kind']),
      noteIndex: findOpt(['note', 'description', 'memo']),
    );
  }
}

/// Parses RFC-4180 CSV text into rows of cell strings.
List<List<String>> parseCsvRows(String input) {
  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var inQuotes = false;

  for (var i = 0; i < input.length; i++) {
    final ch = input[i];
    if (inQuotes) {
      if (ch == '"') {
        if (i + 1 < input.length && input[i + 1] == '"') {
          cell.write('"');
          i++;
        } else {
          inQuotes = false;
        }
      } else {
        cell.write(ch);
      }
    } else {
      if (ch == '"') {
        inQuotes = true;
      } else if (ch == ',') {
        row.add(cell.toString());
        cell.clear();
      } else if (ch == '\r') {
        if (i + 1 < input.length && input[i + 1] == '\n') i++;
        row.add(cell.toString());
        cell.clear();
        if (row.any((c) => c.isNotEmpty)) rows.add(row);
        row = <String>[];
      } else if (ch == '\n') {
        row.add(cell.toString());
        cell.clear();
        if (row.any((c) => c.isNotEmpty)) rows.add(row);
        row = <String>[];
      } else {
        cell.write(ch);
      }
    }
  }
  if (cell.isNotEmpty || row.isNotEmpty) {
    row.add(cell.toString());
    if (row.any((c) => c.isNotEmpty)) rows.add(row);
  }
  return rows;
}

/// Flags indices in [rows] that appear to duplicate an entry in [existing].
Set<int> findDuplicateImportIndices(
  List<ImportedTransaction> rows,
  List<Transaction> existing,
) {
  final duplicates = <int>{};
  for (var i = 0; i < rows.length; i++) {
    final r = rows[i];
    final match = existing.any(
      (t) =>
          t.kind == r.kind &&
          t.amountMinor == r.amount.minor &&
          t.occurredAt.year == r.occurredAt.year &&
          t.occurredAt.month == r.occurredAt.month &&
          t.occurredAt.day == r.occurredAt.day &&
          (r.title.isEmpty ||
              t.title.trim().toLowerCase() == r.title.trim().toLowerCase()),
    );
    if (match) duplicates.add(i);
  }
  return duplicates;
}

/// Adapter for Ivy Wallet CSV exports.
final class IvyWalletImportAdapter implements ImportAdapter {
  const IvyWalletImportAdapter({this.defaultCurrency = Currency.bdt});

  final Currency defaultCurrency;

  @override
  String get sourceId => 'ivy_wallet';

  @override
  String get displayName => 'Ivy Wallet';

  @override
  bool canRead(ImportSource source) {
    final rows = parseCsvRows(source.text);
    if (rows.isEmpty) return false;
    final header = rows.first.map((h) => h.trim().toLowerCase()).toList();
    return header.contains('date') &&
        header.contains('amount') &&
        header.contains('type');
  }

  @override
  ImportPreview preview(ImportSource source) {
    final rows = parseCsvRows(source.text);
    if (rows.length <= 1) {
      return const ImportPreview(rows: [], errors: []);
    }
    final header = rows.first.map((h) => h.trim().toLowerCase()).toList();
    int col(String name) => header.indexOf(name);

    final iDate = col('date');
    final iTitle = col('title');
    final iCategory = col('category');
    final iAccount = col('account');
    final iAmount = col('amount');
    final iCurrency = col('currency');
    final iType = col('type');
    final iToAccount = col('to account');
    final iNotes = col('description') >= 0 ? col('description') : col('notes');

    final out = <ImportedTransaction>[];
    final errors = <ImportRowError>[];

    for (var r = 1; r < rows.length; r++) {
      final line = rows[r];
      try {
        final date = _parseDate(_cell(line, iDate));
        final curCode = _cell(line, iCurrency).trim().toUpperCase();
        final cur = curCode.isEmpty
            ? defaultCurrency
            : Currency.byCode(curCode);
        final rawType = _cell(line, iType).trim().toLowerCase();
        final kind = switch (rawType) {
          'income' => TransactionKind.income,
          'transfer' => TransactionKind.transfer,
          _ => TransactionKind.expense,
        };
        final amount = _parseSignedMoney(_cell(line, iAmount), cur).$1;
        out.add(
          ImportedTransaction(
            kind: kind,
            amount: amount,
            occurredAt: date,
            accountName: _optCell(line, iAccount),
            toAccountName: _optCell(line, iToAccount),
            categoryName: _optCell(line, iCategory),
            title: _cell(line, iTitle).trim(),
            note: _cell(line, iNotes).trim(),
          ),
        );
      } on Object catch (e) {
        errors.add(ImportRowError(r + 1, '$e'));
      }
    }
    return ImportPreview(rows: out, errors: errors);
  }
}

/// Adapter for Monefy CSV exports.
final class MonefyImportAdapter implements ImportAdapter {
  const MonefyImportAdapter({this.defaultCurrency = Currency.bdt});

  final Currency defaultCurrency;

  @override
  String get sourceId => 'monefy';

  @override
  String get displayName => 'Monefy';

  @override
  bool canRead(ImportSource source) {
    final rows = parseCsvRows(source.text);
    if (rows.isEmpty) return false;
    final header = rows.first.map((h) => h.trim().toLowerCase()).toList();
    return header.contains('date') &&
        header.contains('account') &&
        header.contains('category') &&
        header.contains('amount');
  }

  @override
  ImportPreview preview(ImportSource source) {
    final rows = parseCsvRows(source.text);
    if (rows.length <= 1) {
      return const ImportPreview(rows: [], errors: []);
    }
    final header = rows.first.map((h) => h.trim().toLowerCase()).toList();
    int col(String name) => header.indexOf(name);

    final iDate = col('date');
    final iAccount = col('account');
    final iCategory = col('category');
    final iAmount = col('amount');
    final iCurrency = col('currency');
    final iDesc = col('description');

    final out = <ImportedTransaction>[];
    final errors = <ImportRowError>[];

    for (var r = 1; r < rows.length; r++) {
      final line = rows[r];
      try {
        final date = _parseDate(_cell(line, iDate));
        final curCode = _cell(line, iCurrency).trim().toUpperCase();
        final cur = curCode.isEmpty
            ? defaultCurrency
            : Currency.byCode(curCode);
        final (money, isNeg) = _parseSignedMoney(_cell(line, iAmount), cur);
        final category = _optCell(line, iCategory);
        final desc = _cell(line, iDesc).trim();
        out.add(
          ImportedTransaction(
            kind: isNeg ? TransactionKind.expense : TransactionKind.income,
            amount: money,
            occurredAt: date,
            accountName: _optCell(line, iAccount),
            categoryName: category,
            title: desc.isNotEmpty ? desc : (category ?? ''),
            note: desc,
          ),
        );
      } on Object catch (e) {
        errors.add(ImportRowError(r + 1, '$e'));
      }
    }
    return ImportPreview(rows: out, errors: errors);
  }
}

/// Configurable generic CSV column-mapper adapter.
final class GenericCsvImportAdapter implements ImportAdapter {
  const GenericCsvImportAdapter({
    this.mapping,
    this.defaultCurrency = Currency.bdt,
  });

  final CsvColumnMapping? mapping;
  final Currency defaultCurrency;

  @override
  String get sourceId => 'generic_csv';

  @override
  String get displayName => 'Any CSV file';

  @override
  bool canRead(ImportSource source) => parseCsvRows(source.text).isNotEmpty;

  @override
  ImportPreview preview(ImportSource source) {
    final rows = parseCsvRows(source.text);
    if (rows.isEmpty) return const ImportPreview(rows: [], errors: []);
    final effectiveMap = mapping ?? CsvColumnMapping.autoDetect(rows.first);
    final start = effectiveMap.hasHeader ? 1 : 0;

    final out = <ImportedTransaction>[];
    final errors = <ImportRowError>[];

    for (var r = start; r < rows.length; r++) {
      final line = rows[r];
      try {
        final date = _parseDate(_cell(line, effectiveMap.dateIndex));
        final (money, isNeg) = _parseSignedMoney(
          _cell(line, effectiveMap.amountIndex),
          defaultCurrency,
        );
        final kindCell = effectiveMap.kindIndex == null
            ? ''
            : _cell(line, effectiveMap.kindIndex!).trim().toLowerCase();
        final kind = switch (kindCell) {
          'income' || 'credit' || 'in' => TransactionKind.income,
          'transfer' => TransactionKind.transfer,
          'expense' || 'debit' || 'out' => TransactionKind.expense,
          _ => isNeg ? TransactionKind.expense : TransactionKind.income,
        };
        final title = effectiveMap.titleIndex == null
            ? ''
            : _cell(line, effectiveMap.titleIndex!).trim();
        final cat = effectiveMap.categoryIndex == null
            ? null
            : _optCell(line, effectiveMap.categoryIndex!);
        final acc = effectiveMap.accountIndex == null
            ? null
            : _optCell(line, effectiveMap.accountIndex!);
        final note = effectiveMap.noteIndex == null
            ? ''
            : _cell(line, effectiveMap.noteIndex!).trim();
        out.add(
          ImportedTransaction(
            kind: kind,
            amount: money,
            occurredAt: date,
            accountName: acc,
            categoryName: cat,
            title: title.isNotEmpty ? title : (cat ?? ''),
            note: note,
          ),
        );
      } on Object catch (e) {
        errors.add(ImportRowError(r + 1, '$e'));
      }
    }
    return ImportPreview(rows: out, errors: errors);
  }
}

String _cell(List<String> row, int index) {
  if (index < 0 || index >= row.length) return '';
  return row[index];
}

String? _optCell(List<String> row, int index) {
  final v = _cell(row, index).trim();
  return v.isEmpty ? null : v;
}

(Money, bool) _parseSignedMoney(String raw, Currency currency) {
  var s = raw.trim().replaceAll(',', '');
  var neg = false;
  if (s.startsWith('-')) {
    neg = true;
    s = s.substring(1).trim();
  } else if (s.startsWith('+')) {
    s = s.substring(1).trim();
  }
  if (s.isEmpty) {
    throw const FormatException('Empty amount');
  }
  final parsed = Money.parse(s, currency);
  if (!parsed.isPositive) {
    throw const FormatException('Amount must be positive');
  }
  return (parsed, neg);
}

DateTime _parseDate(String raw) {
  final s = raw.trim();
  final iso = DateTime.tryParse(s);
  if (iso != null) return iso;

  // dd/MM/yyyy or dd-MM-yyyy (common in Monefy / BD bank statements).
  final dmy = RegExp(
    r'^(\d{1,2})[/-](\d{1,2})[/-](\d{4})(?:\s+(\d{1,2}):(\d{2}))?$',
  ).firstMatch(s);
  if (dmy != null) {
    return DateTime(
      int.parse(dmy.group(3)!),
      int.parse(dmy.group(2)!),
      int.parse(dmy.group(1)!),
      int.tryParse(dmy.group(4) ?? '12') ?? 12,
      int.tryParse(dmy.group(5) ?? '0') ?? 0,
    );
  }
  throw FormatException('Invalid date: $raw');
}
