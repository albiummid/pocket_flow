import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/app_sheet.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/speed_entry/domain/buying_list_item.dart';
import 'package:pocket_flow/features/speed_entry/presentation/note_save_sheet.dart';
import 'package:pocket_flow/features/speed_entry/presentation/speed_entry_providers.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Buying-list checklist screen (`/buying-list`), matching `BuyingList.dc.html`.
class BuyingListScreen extends ConsumerWidget {
  const BuyingListScreen({super.key});

  Future<void> _showAddItemDialog(
    BuildContext context,
    WidgetRef ref,
    Currency currency,
  ) async {
    final item = await showAppDialog<BuyingListItem>(
      context: context,
      builder: (_) => _AddBuyingItemDialog(
        currency: currency,
        newId: ref.read(newIdProvider),
      ),
    );
    if (item != null) {
      await ref.read(buyingListRepositoryProvider).upsert(item);
    }
  }

  Future<void> _saveCart(
    BuildContext context,
    WidgetRef ref,
    List<BuyingListItem> doneItems,
    Money cartTotal,
    Currency currency,
  ) async {
    final l10n = AppLocalizations.of(context);
    final saved = await showNoteSaveSheet(
      context,
      title: l10n.buyingListTitle,
      items: [
        for (final item in doneItems)
          NoteSaveLineItem(
            label: item.qty > 1 ? '${item.name} × ${item.qty}' : item.name,
            amountMinor: item.lineMinor,
          ),
      ],
      totalMinor: cartTotal.minor,
      currency: currency,
      source: TransactionSource.buyingList,
      categoryId: 'cat_groceries',
    );
    if (saved == true) {
      await ref.read(buyingListRepositoryProvider).clearDone();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final base = ref.watch(baseCurrencyProvider);
    final fmt = ref.watch(amountFormatProvider);
    final itemsAsync = ref.watch(buyingListItemsProvider);

    final items = itemsAsync.value ?? const <BuyingListItem>[];
    var doneCount = 0;
    var cartMinor = 0;
    var plannedMinor = 0;
    final doneItems = <BuyingListItem>[];
    for (final it in items) {
      final line = it.lineMinor;
      plannedMinor += line;
      if (it.done) {
        doneCount++;
        cartMinor += line;
        doneItems.add(it);
      }
    }
    final cartTotal = Money(cartMinor, base);
    final plannedTotal = Money(plannedMinor, base);
    final cartLabel = fmt.format(cartTotal);
    final plannedLabel = fmt.format(plannedTotal);
    final canCheckout = doneItems.isNotEmpty && cartTotal.isPositive;

    return Scaffold(
      backgroundColor: c.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Semantics(
                        button: true,
                        label: l10n.backAction,
                        excludeSemantics: true,
                        child: Pressable(
                          radius: 12,
                          onTap: () => context.pop(),
                          child: Container(
                            width: kMinTapTarget,
                            height: kMinTapTarget,
                            decoration: BoxDecoration(
                              color: c.card,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: AppIconView(
                                AppIcon.back,
                                size: AppIconSize.control,
                                color: c.text,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _BuyingModeSwitch(
                          noteLabel: l10n.notepadTabNote,
                          buyingListLabel: l10n.notepadTabBuyingList,
                          onSelectNote: () =>
                              context.pushReplacement('/notepad'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.buyingListSubtitle,
                              style: context.type.label.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.buyingListTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.type.title.copyWith(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          fmt.bangla
                              ? toBanglaDigits(
                                  l10n.buyingListProgress(
                                    doneCount,
                                    items.length,
                                  ),
                                )
                              : l10n.buyingListProgress(
                                  doneCount,
                                  items.length,
                                ),
                          style: context.type.meta.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: c.line)),
                ),
                child: ListView(
                  children: [
                    if (items.isEmpty && !itemsAsync.isLoading)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
                        child: Text(
                          l10n.buyingListEmpty,
                          style: context.type.meta,
                        ),
                      ),
                    for (final item in items)
                      _BuyingListRow(
                        item: item,
                        fmt: fmt,
                        onToggle: () => ref
                            .read(buyingListRepositoryProvider)
                            .upsert(item.copyWith(done: !item.done)),
                        onDecrement: () => ref
                            .read(buyingListRepositoryProvider)
                            .upsert(
                              item.copyWith(
                                qty: item.qty > 1 ? item.qty - 1 : 1,
                              ),
                            ),
                        onIncrement: () => ref
                            .read(buyingListRepositoryProvider)
                            .upsert(item.copyWith(qty: item.qty + 1)),
                      ),
                    Semantics(
                      button: true,
                      label: l10n.buyingListAddItem,
                      excludeSemantics: true,
                      child: Pressable(
                        radius: 0,
                        onTap: () => _showAddItemDialog(context, ref, base),
                        child: Container(
                          height: 50,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            border: Border(bottom: BorderSide(color: c.line)),
                          ),
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            l10n.buyingListAddItem,
                            style: context.type.section.copyWith(
                              fontSize: 14,
                              color: c.primaryText,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              color: c.card,
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                18 + MediaQuery.paddingOf(context).bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Flexible(
                              child: Text(
                                l10n.buyingListInCart,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.type.meta.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              cartLabel,
                              style: context.type.amountM.copyWith(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          l10n.buyingListPlanned(plannedLabel),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: context.type.meta.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Semantics(
                    button: true,
                    enabled: canCheckout,
                    label: l10n.buyingListDoneSaving(cartLabel),
                    excludeSemantics: true,
                    child: Pressable(
                      radius: 14,
                      effectColor: c.onPrimary,
                      onTap: canCheckout
                          ? () => _saveCart(
                              context,
                              ref,
                              doneItems,
                              cartTotal,
                              base,
                            )
                          : null,
                      child: Opacity(
                        opacity: canCheckout ? 1 : 0.5,
                        child: Container(
                          height: 52,
                          decoration: BoxDecoration(
                            color: c.primary,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            l10n.buyingListDoneSaving(cartLabel),
                            style: context.type.section.copyWith(
                              fontSize: 15,
                              color: c.onPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.buyingListUntickedHint,
                    textAlign: TextAlign.center,
                    style: context.type.label.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BuyingModeSwitch extends StatelessWidget {
  const _BuyingModeSwitch({
    required this.noteLabel,
    required this.buyingListLabel,
    required this.onSelectNote,
  });

  final String noteLabel;
  final String buyingListLabel;
  final VoidCallback onSelectNote;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              selected: false,
              label: noteLabel,
              excludeSemantics: true,
              child: Pressable(
                radius: 9,
                onTap: onSelectNote,
                child: Container(
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    noteLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.type.meta.copyWith(
                      fontWeight: FontWeight.w600,
                      color: c.text2,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 3),
          Expanded(
            child: Semantics(
              button: true,
              selected: true,
              label: buyingListLabel,
              excludeSemantics: true,
              child: Container(
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.paper,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  buyingListLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.type.meta.copyWith(
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BuyingListRow extends StatelessWidget {
  const _BuyingListRow({
    required this.item,
    required this.fmt,
    required this.onToggle,
    required this.onDecrement,
    required this.onIncrement,
  });

  final BuyingListItem item;
  final AmountFormat fmt;
  final VoidCallback onToggle;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final qtyStr = fmt.bangla ? toBanglaDigits('${item.qty}') : '${item.qty}';
    final unitSuffix = item.unit.isNotEmpty ? ', ${item.unit}' : '';
    final subLabel = '$qtyStr × ${fmt.format(item.unitPrice)}$unitSuffix';

    return Container(
      constraints: const BoxConstraints(minHeight: 54),
      padding: const EdgeInsets.fromLTRB(12, 6, 16, 6),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.line)),
      ),
      child: Row(
        children: [
          Semantics(
            button: true,
            toggled: item.done,
            label: item.name,
            excludeSemantics: true,
            child: Pressable(
              radius: 10,
              onTap: onToggle,
              child: SizedBox(
                width: kMinTapTarget,
                height: kMinTapTarget,
                child: Center(
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: item.done ? c.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(7),
                      border: item.done
                          ? null
                          : Border.all(color: c.text2, width: 2),
                    ),
                    child: item.done
                        ? Center(
                            child: AppIconView(
                              AppIcon.check,
                              size: 14,
                              color: c.onPrimary,
                            ),
                          )
                        : null,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Opacity(
              opacity: item.done ? 0.55 : 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.type.section.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      decoration: item.done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  Text(
                    subLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.type.label.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          Container(
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  button: true,
                  label: '${l10n.buyingListDecreaseQty} ${item.name}',
                  excludeSemantics: true,
                  child: Pressable(
                    radius: 8,
                    onTap: onDecrement,
                    child: SizedBox(
                      width: 32,
                      height: 36,
                      child: Center(
                        child: Text(
                          '−',
                          style: context.type.section.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 18),
                  child: Text(
                    qtyStr,
                    textAlign: TextAlign.center,
                    style: context.type.meta.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                ),
                Semantics(
                  button: true,
                  label: '${l10n.buyingListIncreaseQty} ${item.name}',
                  excludeSemantics: true,
                  child: Pressable(
                    radius: 8,
                    onTap: onIncrement,
                    child: SizedBox(
                      width: 32,
                      height: 36,
                      child: Center(
                        child: Text(
                          '+',
                          style: context.type.section.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 64,
            child: Opacity(
              opacity: item.done ? 0.55 : 1,
              child: Text(
                fmt.format(item.lineTotal),
                textAlign: TextAlign.right,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.meta.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: c.text,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddBuyingItemDialog extends StatefulWidget {
  const _AddBuyingItemDialog({required this.currency, required this.newId});

  final Currency currency;
  final String Function() newId;

  @override
  State<_AddBuyingItemDialog> createState() => _AddBuyingItemDialogState();
}

class _AddBuyingItemDialogState extends State<_AddBuyingItemDialog> {
  final _name = TextEditingController();
  final _unitPrice = TextEditingController();
  final _unit = TextEditingController();
  final _qty = TextEditingController(text: '1');
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _unitPrice.dispose();
    _unit.dispose();
    _qty.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = AppLocalizations.of(context);
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = l10n.buyingListErrorName);
      return;
    }
    final rawPrice = fromBanglaDigits(_unitPrice.text)
        .replaceAll(',', '')
        .trim();
    Money? parsedPrice;
    if (rawPrice.isNotEmpty) {
      try {
        parsedPrice = Money.parse(rawPrice, widget.currency);
      } on FormatException {
        parsedPrice = null;
      }
    }
    if (parsedPrice == null || !parsedPrice.isPositive) {
      setState(() => _error = l10n.errorInvalidAmount);
      return;
    }

    final rawQty = fromBanglaDigits(_qty.text).trim();
    final qty = int.tryParse(rawQty);
    final effectiveQty = (qty != null && qty > 0) ? qty : 1;

    Navigator.of(context).pop(
      BuyingListItem(
        id: widget.newId(),
        name: name,
        unit: _unit.text.trim(),
        unitPriceMinor: parsedPrice.minor,
        qty: effectiveQty,
        currencyCode: widget.currency.code,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.buyingListAddItemTitle, style: context.type.title),
            const SizedBox(height: 12),
            TextField(
              controller: _name,
              autofocus: true,
              decoration: InputDecoration(labelText: l10n.buyingListItemName),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _unitPrice,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.buyingListUnitPrice,
                prefixText: '${widget.currency.symbol} ',
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _unit,
                    decoration: InputDecoration(labelText: l10n.buyingListUnit),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 90,
                  child: TextField(
                    controller: _qty,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: l10n.buyingListQty),
                  ),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: context.type.meta.copyWith(color: c.expense),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.cancelAction),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _submit, child: Text(l10n.save)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
