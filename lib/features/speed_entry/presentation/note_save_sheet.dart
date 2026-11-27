import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/core/result.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/app_sheet.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/accounts/presentation/account_providers.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/transactions/domain/add_transaction.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// One line item displayed in the [NoteSaveSheet] breakdown preview.
final class NoteSaveLineItem {
  const NoteSaveLineItem({required this.label, required this.amountMinor});

  final String label;
  final int amountMinor;
}

/// Opens the confirmation bottom sheet (`NoteSave.dc.html`) to save a parsed
/// notepad or checked buying list as a single expense transaction.
///
/// Returns `true` when the transaction was saved.
Future<bool?> showNoteSaveSheet(
  BuildContext context, {
  required String title,
  required List<NoteSaveLineItem> items,
  required int totalMinor,
  required Currency currency,
  required TransactionSource source,
  String? note,
  String? categoryId,
}) {
  return showAppSheet<bool>(
    context: context,
    builder: (_) => NoteSaveSheet(
      title: title,
      items: items,
      totalMinor: totalMinor,
      currency: currency,
      source: source,
      note: note,
      categoryId: categoryId,
    ),
  );
}

class NoteSaveSheet extends ConsumerStatefulWidget {
  const NoteSaveSheet({
    super.key,
    required this.title,
    required this.items,
    required this.totalMinor,
    required this.currency,
    required this.source,
    this.note,
    this.categoryId,
  });

  final String title;
  final List<NoteSaveLineItem> items;
  final int totalMinor;
  final Currency currency;
  final TransactionSource source;
  final String? note;
  final String? categoryId;

  @override
  ConsumerState<NoteSaveSheet> createState() => _NoteSaveSheetState();
}

class _NoteSaveSheetState extends ConsumerState<NoteSaveSheet> {
  String? _accountId;
  bool _saving = false;
  String? _error;

  Future<void> _save(Account account) async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });

    final noteText =
        widget.note ??
        widget.items
            .map(
              (item) =>
                  '${item.label} - ${AmountFormat(symbol: false).format(Money(item.amountMinor, widget.currency))}',
            )
            .join('\n');

    final result = await ref.read(addTransactionProvider)(
      AddTransactionInput(
        kind: TransactionKind.expense,
        amount: Money(widget.totalMinor, widget.currency),
        accountId: account.id,
        categoryId: widget.categoryId,
        title: widget.title,
        note: noteText,
        source: widget.source,
      ),
    );

    if (!mounted) return;
    setState(() => _saving = false);

    switch (result) {
      case Ok():
        Navigator.of(context).pop(true);
      case Err(:final failure):
        setState(() {
          _error = switch (failure.code) {
            FailureCode.invalidAmount => l10n.errorInvalidAmount,
            FailureCode.currencyMismatch => l10n.errorCurrencyMismatch,
            _ => l10n.errorInvalidAmount,
          };
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final fmt = ref.watch(amountFormatProvider);
    final lineFmt = AmountFormat(
      style: fmt.style,
      minor: MinorDisplay.whenNeeded,
      bangla: fmt.bangla,
      symbol: false,
    );
    final accounts = (ref.watch(accountsProvider).value ?? const <Account>[])
        .where((a) => !a.archived && a.type.isSpendable)
        .toList();

    final matchingAccounts = accounts
        .where((a) => a.currencyCode == widget.currency.code)
        .toList();
    final available = matchingAccounts.isNotEmpty ? matchingAccounts : accounts;

    Account? selected;
    for (final a in available) {
      if (a.id == _accountId) {
        selected = a;
        break;
      }
    }
    selected ??= available.isNotEmpty ? available.first : null;

    final totalMoney = Money(widget.totalMinor, widget.currency);
    final totalLabel = fmt.format(totalMoney);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Semantics(
        label: l10n.noteSaveTitle,
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${widget.title}, ${l10n.itemCountLabel(widget.items.length)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.type.label.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        totalLabel,
                        style: context.type.amountL.copyWith(letterSpacing: -1),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  height: 32,
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: c.expense,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    l10n.kindExpense,
                    style: context.type.label.copyWith(
                      color: c.onExpense,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              l10n.noteSavePaidFrom,
              style: context.type.label.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            if (available.isEmpty)
              Text(l10n.noAccountsYet, style: context.type.meta)
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final a in available) ...[
                      Semantics(
                        button: true,
                        selected: selected?.id == a.id,
                        label: a.name,
                        excludeSemantics: true,
                        child: Pressable(
                          radius: 10,
                          onTap: () => setState(() => _accountId = a.id),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minHeight: kMinTapTarget,
                            ),
                            child: Center(
                              widthFactor: 1,
                              child: Container(
                                height: 36,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: selected?.id == a.id ? c.ink : c.card,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  a.name,
                                  style: context.type.meta.copyWith(
                                    color: selected?.id == a.id
                                        ? c.onInk
                                        : c.text,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: 14),
            Text(
              l10n.noteSaveDescription,
              style: context.type.label.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(12),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 200),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < widget.items.length; i++)
                        Container(
                          height: 28,
                          decoration: BoxDecoration(
                            border: i < widget.items.length - 1
                                ? Border(bottom: BorderSide(color: c.line))
                                : null,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  widget.items[i].label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.type.label.copyWith(
                                    color: c.text,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                lineFmt.format(
                                  Money(
                                    widget.items[i].amountMinor,
                                    widget.currency,
                                  ),
                                ),
                                style: context.type.label.copyWith(
                                  color: c.text,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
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
              label: selected == null
                  ? l10n.save
                  : l10n.noteSaveConfirm(totalLabel, selected.name),
              excludeSemantics: true,
              child: Pressable(
                radius: 14,
                effectColor: c.onPrimary,
                onTap: (selected == null || _saving)
                    ? null
                    : () => _save(selected!),
                child: Opacity(
                  opacity: (selected == null || _saving) ? 0.5 : 1,
                  child: Container(
                    height: 54,
                    decoration: BoxDecoration(
                      color: c.primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppIconView(
                          AppIcon.check,
                          size: AppIconSize.control,
                          color: c.onPrimary,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            selected == null
                                ? l10n.save
                                : l10n.noteSaveConfirm(
                                    totalLabel,
                                    selected.name,
                                  ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.type.section.copyWith(
                              color: c.onPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
