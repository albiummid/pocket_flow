import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/gradients.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/app_sheet.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/jewelry/domain/gold_rate.dart';
import 'package:pocket_flow/features/jewelry/domain/jewelry_item.dart';
import 'package:pocket_flow/features/jewelry/domain/jewelry_valuation.dart';
import 'package:pocket_flow/features/jewelry/presentation/jewelry_providers.dart';
import 'package:pocket_flow/features/jewelry/presentation/jewelry_screen.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Detailed view of a single [JewelryItem] (`/jewelry/:id`), matching
/// `JewelryDetail.dc.html` in Khata style.
class JewelryDetailScreen extends ConsumerWidget {
  const JewelryDetailScreen({super.key, required this.itemId});

  final String itemId;

  String _ownerLabel(AppLocalizations l10n, String ownerId) =>
      switch (ownerId) {
        'self' => l10n.ownerSelf,
        'wife' => l10n.ownerWife,
        'mother' => l10n.ownerMother,
        _ => l10n.ownerHousehold,
      };

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    JewelryItem item,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppDialog<bool>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.jewelryDeleteTitle, style: ctx.type.title),
            const SizedBox(height: 8),
            Text(l10n.jewelryDeleteBody, style: ctx.type.meta),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: Text(l10n.cancelAction),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: Text(l10n.deleteAction),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (confirmed == true) {
      await ref.read(jewelryRepositoryProvider).delete(item.id);
      if (context.mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final fmt = ref.watch(amountFormatProvider);
    final bangla = fmt.bangla;
    final base = ref.watch(baseCurrencyProvider);
    final items =
        ref.watch(jewelryItemsProvider).value ?? const <JewelryItem>[];
    final rates = ref.watch(goldRatesProvider).value ?? const <GoldRate>[];

    JewelryItem? item;
    for (final it in items) {
      if (it.id == itemId) {
        item = it;
        break;
      }
    }
    if (item == null) {
      return Scaffold(
        backgroundColor: c.paper,
        body: SafeArea(
          child: Center(
            child: Text(l10n.jewelryEmpty, style: context.type.meta),
          ),
        ),
      );
    }

    final metalStyle = switch (item.metal) {
      Metal.gold => AppGradients.goldCard,
      Metal.silver => AppGradients.diamondCard,
      Metal.other => AppGradients.bronzeCard,
    };

    int? activeRate;
    for (final r in rates) {
      if (r.metal == item.metal && r.currencyCode == base.code) {
        activeRate = r.ratePerGramMinor;
        break;
      }
    }
    final worthToday = activeRate == null
        ? null
        : item.value(ratePerGramMinor: activeRate, currency: base);
    final sellBack = worthToday == null
        ? null
        : Money((worthToday.minor * 85 + 50) ~/ 100, base);

    final voriStr = item.weight.toVori().format(bangla: bangla);
    final gramsRaw = item.weight.grams(decimals: 2);
    final gramStr =
        '${bangla ? toBanglaDigits(gramsRaw) : gramsRaw} ${l10n.jewelryUnitGram}';
    final tolaStr = formatTola(item.weight, bangla: bangla);

    final detailRows = <(String, String)>[
      if (item.purchasePriceMinor != null)
        (
          l10n.jewelryPricePaid,
          fmt.format(Money(item.purchasePriceMinor!, base)),
        ),
      if (item.makingChargeMinor != null)
        (
          l10n.jewelryMakingChargeRow,
          fmt.format(Money(item.makingChargeMinor!, base)),
        ),
      if (worthToday != null) (l10n.jewelryWorthToday, fmt.format(worthToday)),
      if (sellBack != null) (l10n.jewelryIfSoldToday, fmt.format(sellBack)),
      if (item.location != null && item.location!.isNotEmpty)
        (l10n.jewelryLocationRow, item.location!),
      if (item.notes.isNotEmpty) (l10n.jewelryNoteRow, item.notes),
    ];

    return Scaffold(
      backgroundColor: c.paper,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 36),
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: metalStyle.gradient,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(32),
              ),
            ),
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.paddingOf(context).top + 14,
              20,
              20,
            ),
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
                        circle: true,
                        onTap: () => context.pop(),
                        child: Container(
                          width: kMinTapTarget,
                          height: kMinTapTarget,
                          decoration: BoxDecoration(
                            color: c.paper.withValues(alpha: 0.45),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: AppIconView(
                              AppIcon.back,
                              size: AppIconSize.control,
                              color: metalStyle.on,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    Semantics(
                      button: true,
                      label: l10n.jewelryEdit,
                      excludeSemantics: true,
                      child: Pressable(
                        radius: 20,
                        onTap: () =>
                            showJewelryFormSheet(context, ref, existing: item),
                        child: Container(
                          height: kMinTapTarget,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: metalStyle.on, width: 2),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            l10n.jewelryEdit,
                            style: context.type.meta.copyWith(
                              color: metalStyle.on,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Semantics(
                      button: true,
                      label: l10n.deleteAction,
                      excludeSemantics: true,
                      child: Pressable(
                        circle: true,
                        onTap: () => _confirmDelete(context, ref, item!),
                        child: Container(
                          width: kMinTapTarget,
                          height: kMinTapTarget,
                          decoration: BoxDecoration(
                            color: metalStyle.on,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: AppIconView(
                              AppIcon.trash,
                              size: 18,
                              color: metalStyle.from,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  height: 150,
                  decoration: BoxDecoration(
                    color: c.paper.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Center(
                    child: AppIconView(
                      AppIcon.gem,
                      size: 64,
                      color: metalStyle.on,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    Container(
                      height: 28,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: metalStyle.on,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        widthFactor: 1,
                        child: Text(
                          item.purity,
                          style: context.type.label.copyWith(
                            color: metalStyle.from,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    Container(
                      height: 28,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: c.paper.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        widthFactor: 1,
                        child: Text(
                          _ownerLabel(l10n, item.ownerId),
                          style: context.type.label.copyWith(
                            color: metalStyle.on,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    if (item.notes.isNotEmpty)
                      Container(
                        height: 28,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: c.paper.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          widthFactor: 1,
                          child: Text(
                            item.notes,
                            style: context.type.label.copyWith(
                              color: metalStyle.on,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  item.name,
                  style: context.type.title.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: metalStyle.on,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.jewelryBelongsTo(_ownerLabel(l10n, item.ownerId)),
                  style: context.type.meta.copyWith(
                    color: metalStyle.on,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _DetailUnitCard(
                        label: l10n.jewelryUnitVori,
                        value: voriStr,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _DetailUnitCard(
                        label: l10n.jewelryWeightGrams,
                        value: gramStr,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _DetailUnitCard(
                        label: l10n.jewelryUnitTola,
                        value: tolaStr,
                      ),
                    ),
                  ],
                ),
                if (detailRows.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < detailRows.length; i++)
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              border: i < detailRows.length - 1
                                  ? Border(bottom: BorderSide(color: c.line))
                                  : null,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  detailRows[i].$1,
                                  style: context.type.meta.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Flexible(
                                  child: Text(
                                    detailRows[i].$2,
                                    textAlign: TextAlign.end,
                                    style: context.type.meta.copyWith(
                                      color: c.text,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        button: true,
                        label: l10n.jewelryUnitConverter,
                        excludeSemantics: true,
                        child: Pressable(
                          radius: 24,
                          onTap: () => showUnitConverterSheet(context),
                          child: Container(
                            height: 48,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: c.card,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              l10n.jewelryUnitConverter,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.type.section.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Semantics(
                        button: true,
                        label: l10n.jewelryUpdateRates,
                        excludeSemantics: true,
                        child: Pressable(
                          radius: 24,
                          effectColor: c.onPrimary,
                          onTap: () => showGoldRatesSheet(context, ref),
                          child: Container(
                            height: 48,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: c.primary,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              l10n.jewelryUpdateRates,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.type.section.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: c.onPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailUnitCard extends StatelessWidget {
  const _DetailUnitCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: context.type.tag.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.type.section.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
