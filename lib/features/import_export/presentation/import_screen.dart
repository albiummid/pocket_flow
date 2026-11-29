import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/category_palette.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/accounts/presentation/account_providers.dart';
import 'package:pocket_flow/features/import_export/domain/import_adapter.dart';
import 'package:pocket_flow/features/import_export/domain/import_adapters.dart';
import 'package:pocket_flow/features/import_export/domain/import_batch.dart';
import 'package:pocket_flow/features/import_export/presentation/import_export_providers.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Multi-step CSV import screen (`/import`) with preview, duplicate detection,
/// and undoable import batches, matching `Import.dc.html` in Khata style.
class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key});

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  int _step = 1;
  String _selectedSourceId = 'monefy';
  String? _pickedFileName;
  String _csvText = '';
  ImportPreview? _preview;
  Set<int> _duplicates = const <int>{};
  bool _skipDuplicates = true;
  String? _error;
  bool _committing = false;

  static const _sources =
      <(String id, String name, String initials, String tone)>[
        ('ivy_wallet', 'Ivy Wallet', 'IW', 'indigo'),
        ('monefy', 'Monefy', 'Mo', 'mint'),
        ('spendee', 'Spendee', 'Sp', 'pink'),
        ('bkash_csv', 'bKash statement', 'bK', 'pink'),
        ('bank_csv', 'Bank statement', 'BS', 'blue'),
        ('generic_csv', 'Any CSV file', 'CSV', 'amber'),
      ];

  String _selectedDisplayName() {
    for (final s in _sources) {
      if (s.$1 == _selectedSourceId) return s.$2;
    }
    return 'CSV';
  }

  ImportAdapter _resolveAdapter() {
    final base = ref.read(baseCurrencyProvider);
    return switch (_selectedSourceId) {
      'ivy_wallet' => IvyWalletImportAdapter(defaultCurrency: base),
      'monefy' => MonefyImportAdapter(defaultCurrency: base),
      _ => GenericCsvImportAdapter(defaultCurrency: base),
    };
  }

  Future<void> _pickCsvFile() async {
    final picked = await ref
        .read(filePortabilityProvider)
        .pickTextFile(extensions: const ['csv']);
    if (picked == null || !mounted) return;
    setState(() {
      _pickedFileName = picked.name;
      _csvText = picked.content;
      _error = null;
    });
  }

  Future<void> _buildPreview() async {
    final l10n = AppLocalizations.of(context);
    final text = _csvText.trim();
    if (text.isEmpty) {
      setState(() => _error = l10n.importNoRows);
      return;
    }

    final adapter = _resolveAdapter();
    final preview = adapter.preview(
      ImportSource(
        fileName: _pickedFileName ?? '$_selectedSourceId.csv',
        text: text,
      ),
    );
    if (preview.rows.isEmpty) {
      setState(() => _error = l10n.importNoRows);
      return;
    }

    final existing = await ref
        .read(transactionRepositoryProvider)
        .watchRange(DateTime(2000), DateTime(2100))
        .first;
    final dups = findDuplicateImportIndices(preview.rows, existing);
    if (!mounted) return;
    setState(() {
      _error = null;
      _preview = preview;
      _duplicates = dups;
      _step = 2;
    });
  }

  Future<void> _commitImport() async {
    if (_committing || _preview == null) return;
    setState(() => _committing = true);
    try {
      final now = ref.read(clockProvider).now();
      final newId = ref.read(newIdProvider);
      final base = ref.read(baseCurrencyProvider);
      final existingAccounts =
          ref.read(accountsProvider).value ?? const <Account>[];
      final accountByName = <String, Account>{
        for (final a in existingAccounts) a.name.toLowerCase(): a,
      };
      final newAccounts = <Account>[];

      String resolveAccountId(String? name) {
        final key = (name ?? '').trim().toLowerCase();
        if (key.isNotEmpty && accountByName.containsKey(key)) {
          return accountByName[key]!.id;
        }
        if (key.isNotEmpty) {
          final created = Account(
            id: newId(),
            name: name!.trim(),
            type: AccountType.bank,
            currencyCode: base.code,
          );
          accountByName[key] = created;
          newAccounts.add(created);
          return created.id;
        }
        if (existingAccounts.isNotEmpty) return existingAccounts.first.id;
        final fallback = Account(
          id: newId(),
          name: 'Imported',
          type: AccountType.cash,
          currencyCode: base.code,
        );
        accountByName['imported'] = fallback;
        newAccounts.add(fallback);
        return fallback.id;
      }

      final batchId = newId();
      final txs = <Transaction>[];
      for (var i = 0; i < _preview!.rows.length; i++) {
        if (_skipDuplicates && _duplicates.contains(i)) continue;
        final row = _preview!.rows[i];
        final accountId = resolveAccountId(row.accountName);
        final toAccountId = row.kind == TransactionKind.transfer
            ? resolveAccountId(row.toAccountName)
            : null;
        txs.add(
          Transaction(
            id: newId(),
            kind: row.kind,
            amountMinor: row.amount.minor,
            currencyCode: row.amount.currency.code,
            accountId: accountId,
            toAccountId: toAccountId,
            title: row.title,
            note: row.note,
            occurredAt: row.occurredAt,
            createdAt: now,
            source: TransactionSource.import,
            importBatchId: batchId,
          ),
        );
      }

      final batch = ImportBatch(
        id: batchId,
        sourceApp: _selectedDisplayName(),
        fileName: '$_selectedSourceId.csv',
        createdAt: now,
        rowCount: txs.length,
      );

      await ref
          .read(importBatchRepositoryProvider)
          .commitBatch(
            batch: batch,
            newAccounts: newAccounts,
            transactions: txs,
          );
      if (!mounted) return;
      setState(() {
        _step = 3;
        _csvText = '';
        _pickedFileName = null;
        _preview = null;
      });
    } finally {
      if (mounted) setState(() => _committing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final fmt = ref.watch(amountFormatProvider);
    final batches =
        ref.watch(importBatchesProvider).value ?? const <ImportBatch>[];
    final locale = Localizations.localeOf(context).toString();

    final toImportCount = _preview == null
        ? 0
        : _preview!.rows.length - (_skipDuplicates ? _duplicates.length : 0);

    return Scaffold(
      backgroundColor: c.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                children: [
                  Semantics(
                    button: true,
                    label: _step == 1 ? l10n.closeAction : l10n.backAction,
                    excludeSemantics: true,
                    child: Pressable(
                      circle: true,
                      onTap: () {
                        if (_step > 1) {
                          setState(() => _step = 1);
                        } else {
                          context.pop();
                        }
                      },
                      child: Container(
                        width: kMinTapTarget,
                        height: kMinTapTarget,
                        decoration: BoxDecoration(
                          color: c.card,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: AppIconView(
                            _step == 1 ? AppIcon.close : AppIcon.back,
                            size: AppIconSize.control,
                            color: c.text,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    l10n.importStepProgress(_step),
                    style: context.type.meta.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                children: [
                  if (_step == 1) ...[
                    Text(
                      l10n.importHeading,
                      style: context.type.title.copyWith(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.importSubtitle,
                      style: context.type.meta.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: 14),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        const spacing = 10.0;
                        final width = (constraints.maxWidth - spacing * 2) / 3;
                        return Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          children: [
                            for (final (id, name, initials, toneKey)
                                in _sources)
                              SizedBox(
                                width: width,
                                child: _SourceTile(
                                  name: name,
                                  initials: initials,
                                  toneKey: toneKey,
                                  selected: _selectedSourceId == id,
                                  onTap: () =>
                                      setState(() => _selectedSourceId = id),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: c.card,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: c.income,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: AppIconView(
                                AppIcon.repeat,
                                size: 18,
                                color: c.onIncome,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n.importUndoPromise,
                              style: context.type.meta.copyWith(
                                color: c.text,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Pressable(
                      radius: AppRadius.card,
                      onTap: _pickCsvFile,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: c.card,
                          borderRadius: BorderRadius.circular(AppRadius.card),
                          border: Border.all(
                            color: _pickedFileName != null ? c.primary : c.line,
                          ),
                        ),
                        child: Row(
                          children: [
                            AppIconView(
                              AppIcon.arrowDown,
                              size: AppIconSize.control,
                              color: c.primaryText,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _pickedFileName ?? l10n.importPasteCsvLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.type.section.copyWith(
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            AppIconView(
                              AppIcon.chevronRight,
                              size: 16,
                              color: c.text2,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _error!,
                        style: context.type.meta.copyWith(color: c.expense),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Semantics(
                      button: true,
                      label: l10n.importContinueWith(_selectedDisplayName()),
                      excludeSemantics: true,
                      child: Pressable(
                        radius: 28,
                        effectColor: c.onPrimary,
                        onTap: _buildPreview,
                        child: Container(
                          height: 54,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: c.primary,
                            borderRadius: BorderRadius.circular(27),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            l10n.importContinueWith(_selectedDisplayName()),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.type.section.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: c.onPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ] else if (_step == 2 && _preview != null) ...[
                    Text(
                      l10n.importPreviewTitle,
                      style: context.type.title.copyWith(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.importFoundRows(
                        _preview!.rows.length,
                        _duplicates.length,
                      ),
                      style: context.type.meta.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (_duplicates.isNotEmpty)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.importSkipDuplicates,
                            style: context.type.section.copyWith(fontSize: 14),
                          ),
                          Switch(
                            value: _skipDuplicates,
                            onChanged: (v) =>
                                setState(() => _skipDuplicates = v),
                          ),
                        ],
                      ),
                    const SizedBox(height: 8),
                    for (var i = 0; i < _preview!.rows.length; i++)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          border: Border(bottom: BorderSide(color: c.line)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          _preview!.rows[i].title.isEmpty
                                              ? (_preview!
                                                        .rows[i]
                                                        .categoryName ??
                                                    l10n.noCategory)
                                              : _preview!.rows[i].title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: context.type.section.copyWith(
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                      if (_duplicates.contains(i)) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: c.upcoming,
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Text(
                                            l10n.importDuplicateBadge,
                                            style: context.type.tag.copyWith(
                                              color: c.text,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  Text(
                                    DateFormat.yMMMd(locale)
                                        .format(_preview!.rows[i].occurredAt),
                                    style: context.type.label,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              fmt.format(_preview!.rows[i].amount),
                              style: context.type.section.copyWith(
                                fontSize: 14,
                                color:
                                    _preview!.rows[i].kind ==
                                        TransactionKind.income
                                    ? c.incomeText
                                    : c.text,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 14),
                    Semantics(
                      button: true,
                      label: l10n.importCommitAction(toImportCount),
                      excludeSemantics: true,
                      child: Pressable(
                        radius: 28,
                        effectColor: c.onPrimary,
                        onTap: (toImportCount <= 0 || _committing)
                            ? null
                            : _commitImport,
                        child: Container(
                          height: 54,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: c.primary,
                            borderRadius: BorderRadius.circular(27),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            l10n.importCommitAction(toImportCount),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.type.section.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: c.onPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (batches.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text(
                      l10n.importHistoryTitle,
                      style: context.type.section.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 6),
                    for (final b in batches)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          border: Border(bottom: BorderSide(color: c.line)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${b.sourceApp} (${b.rowCount})',
                                    style: context.type.section.copyWith(
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(b.fileName, style: context.type.label),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () => ref
                                  .read(importBatchRepositoryProvider)
                                  .undoBatch(b.id),
                              child: Text(l10n.importUndoBatch),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SourceTile extends StatelessWidget {
  const _SourceTile({
    required this.name,
    required this.initials,
    required this.toneKey,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final String initials;
  final String toneKey;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tone = categoryTone(toneKey);
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      excludeSemantics: true,
      child: Pressable(
        radius: 22,
        onTap: onTap,
        child: Container(
          height: 96,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: selected ? c.ink : c.card,
            borderRadius: BorderRadius.circular(22),
            border: selected ? Border.all(color: c.primary, width: 2.5) : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: tone.tone,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  initials,
                  style: context.type.meta.copyWith(
                    color: tone.onTone,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: context.type.label.copyWith(
                  color: selected ? c.onInk : c.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
