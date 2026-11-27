import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/core/units.dart';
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
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Opens the add/edit sheet for a [JewelryItem] and persists changes.
Future<void> showJewelryFormSheet(
  BuildContext context,
  WidgetRef ref, {
  JewelryItem? existing,
}) async {
  final saved = await showAppSheet<JewelryItem>(
    context: context,
    builder: (_) => _JewelryFormSheet(
      existing: existing,
      currency: ref.read(baseCurrencyProvider),
      newId: ref.read(newIdProvider),
    ),
  );
  if (saved != null) {
    await ref.read(jewelryRepositoryProvider).upsert(saved);
  }
}

/// Opens a sheet to inspect and update 24K gold and silver per-gram rates.
Future<void> showGoldRatesSheet(BuildContext context, WidgetRef ref) {
  return showAppSheet<void>(
    context: context,
    builder: (_) => const _GoldRatesSheet(),
  );
}

/// Opens a pure-integer vori/ana/rati ↔ gram ↔ tola unit converter sheet.
Future<void> showUnitConverterSheet(BuildContext context) {
  return showAppSheet<void>(
    context: context,
    builder: (_) => const _UnitConverterSheet(),
  );
}

/// Jewelry list screen (`/jewelry`), matching `Jewelry.dc.html` in Khata style.
class JewelryScreen extends ConsumerStatefulWidget {
  const JewelryScreen({super.key});

  @override
  ConsumerState<JewelryScreen> createState() => _JewelryScreenState();
}

class _JewelryScreenState extends ConsumerState<JewelryScreen> {
  String _purityFilter = 'All';
  bool _showVori = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final fmt = ref.watch(amountFormatProvider);
    final bangla = fmt.bangla;
    final itemsAsync = ref.watch(jewelryItemsProvider);
    final items = itemsAsync.value ?? const <JewelryItem>[];
    final summary = ref.watch(jewelrySummaryProvider);

    final filtered = _purityFilter == 'All'
        ? items
        : items
              .where((i) => i.purity.trim().toUpperCase() == _purityFilter)
              .toList();

    final goldWeight = summary.goldWeight;
    final goldGramsStr = bangla
        ? toBanglaDigits(goldWeight.grams(decimals: 2))
        : goldWeight.grams(decimals: 2);
    final heroWeightText = _showVori
        ? goldWeight.toVori().format(bangla: bangla)
        : '$goldGramsStr ${l10n.jewelryUnitGram}';

    final purities = <String>['All', '22K', '21K', '18K'];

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
                    label: l10n.backAction,
                    excludeSemantics: true,
                    child: Pressable(
                      radius: 22,
                      onTap: () => context.pop(),
                      child: Container(
                        width: kMinTapTarget,
                        height: kMinTapTarget,
                        decoration: BoxDecoration(
                          color: c.card,
                          shape: BoxShape.circle,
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
                    child: Text(
                      l10n.jewelryTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.type.title.copyWith(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: l10n.jewelryGoldRate,
                    excludeSemantics: true,
                    child: Pressable(
                      radius: 18,
                      onTap: () => showGoldRatesSheet(context, ref),
                      child: Container(
                        height: kMinTapTarget,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: c.card,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          l10n.jewelryGoldRate,
                          style: context.type.label.copyWith(
                            color: c.text,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Semantics(
                    button: true,
                    label: l10n.jewelryAdd,
                    excludeSemantics: true,
                    child: Pressable(
                      circle: true,
                      effectColor: c.onPrimary,
                      onTap: () => showJewelryFormSheet(context, ref),
                      child: Container(
                        width: kMinTapTarget,
                        height: kMinTapTarget,
                        decoration: BoxDecoration(
                          color: c.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: AppIconView(
                            AppIcon.plus,
                            size: AppIconSize.control,
                            color: c.onPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
                children: [
                  _GoldSummaryBanner(
                    title: l10n.jewelryTotalGold,
                    weightText: heroWeightText,
                    subtitle: l10n.jewelryAcrossItems(
                      goldGramsStr,
                      summary.goldCount,
                    ),
                    marketLabel: l10n.jewelryMarketValue,
                    marketValue: fmt.format(summary.marketValue),
                    sellBackLabel: l10n.jewelryIfSoldToday,
                    sellBackValue: fmt.format(summary.sellBackValue),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final p in purities) ...[
                                Semantics(
                                  button: true,
                                  selected: _purityFilter == p,
                                  label: p == 'All' ? l10n.planAll : p,
                                  excludeSemantics: true,
                                  child: Pressable(
                                    radius: 18,
                                    onTap: () =>
                                        setState(() => _purityFilter = p),
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        minHeight: kMinTapTarget,
                                      ),
                                      child: Center(
                                        widthFactor: 1,
                                        child: Container(
                                          height: 36,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                          ),
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: _purityFilter == p
                                                ? c.ink
                                                : c.card,
                                            borderRadius: BorderRadius.circular(
                                              18,
                                            ),
                                          ),
                                          child: Text(
                                            p == 'All' ? l10n.planAll : p,
                                            style: context.type.meta.copyWith(
                                              fontWeight: _purityFilter == p
                                                  ? FontWeight.w800
                                                  : FontWeight.w700,
                                              color: _purityFilter == p
                                                  ? c.onInk
                                                  : c.text,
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
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: c.card,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _UnitPill(
                              label: l10n.jewelryUnitVori,
                              selected: _showVori,
                              onTap: () => setState(() => _showVori = true),
                            ),
                            _UnitPill(
                              label: l10n.jewelryUnitGram,
                              selected: !_showVori,
                              onTap: () => setState(() => _showVori = false),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (filtered.isEmpty && !itemsAsync.isLoading)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: c.card,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(l10n.jewelryEmpty, style: context.type.meta),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        const spacing = 10.0;
                        final cardWidth = (constraints.maxWidth - spacing) / 2;
                        return Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          children: [
                            for (final item in filtered)
                              SizedBox(
                                width: cardWidth,
                                child: _JewelryGridCard(
                                  item: item,
                                  showVori: _showVori,
                                  bangla: bangla,
                                  gramUnit: l10n.jewelryUnitGram,
                                  onTap: () =>
                                      context.push('/jewelry/${item.id}'),
                                ),
                              ),
                          ],
                        );
                      },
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

class _GoldSummaryBanner extends StatelessWidget {
  const _GoldSummaryBanner({
    required this.title,
    required this.weightText,
    required this.subtitle,
    required this.marketLabel,
    required this.marketValue,
    required this.sellBackLabel,
    required this.sellBackValue,
  });

  final String title;
  final String weightText;
  final String subtitle;
  final String marketLabel;
  final String marketValue;
  final String sellBackLabel;
  final String sellBackValue;

  @override
  Widget build(BuildContext context) {
    final style = AppGradients.goldCard;
    return Container(
      decoration: BoxDecoration(
        gradient: style.gradient,
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.type.meta.copyWith(
                    color: style.on,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  weightText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.type.amountL.copyWith(
                    fontSize: 30,
                    color: style.on,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: context.type.meta.copyWith(
                    color: style.on,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            color: style.on.withValues(alpha: 0.12),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        marketLabel,
                        style: context.type.tag.copyWith(
                          color: style.on,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        marketValue,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.type.section.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: style.on,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sellBackLabel,
                        style: context.type.tag.copyWith(
                          color: style.on,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        sellBackValue,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.type.section.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: style.on,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UnitPill extends StatelessWidget {
  const _UnitPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Pressable(
        radius: 15,
        onTap: onTap,
        child: Container(
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? c.paper : Colors.transparent,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Text(
            label,
            style: context.type.label.copyWith(
              color: selected ? c.text : c.text2,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _JewelryGridCard extends StatelessWidget {
  const _JewelryGridCard({
    required this.item,
    required this.showVori,
    required this.bangla,
    required this.gramUnit,
    required this.onTap,
  });

  final JewelryItem item;
  final bool showVori;
  final bool bangla;
  final String gramUnit;
  final VoidCallback onTap;

  String _ownerLabel(AppLocalizations l10n, String ownerId) =>
      switch (ownerId) {
        'self' => l10n.ownerSelf,
        'wife' => l10n.ownerWife,
        'mother' => l10n.ownerMother,
        _ => l10n.ownerHousehold,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final metalStyle = switch (item.metal) {
      Metal.gold => AppGradients.goldCard,
      Metal.silver => AppGradients.diamondCard,
      Metal.other => AppGradients.bronzeCard,
    };
    final grams = item.weight.grams(decimals: 2);
    final weightLabel = showVori
        ? item.weight.toVori().format(bangla: bangla)
        : '${bangla ? toBanglaDigits(grams) : grams} $gramUnit';

    return Semantics(
      button: true,
      label: '${item.name}, ${item.purity}, $weightLabel',
      excludeSemantics: true,
      child: Pressable(
        radius: 24,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 14),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 104,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: metalStyle.gradient,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Center(
                  child: AppIconView(
                    AppIcon.gem,
                    size: 40,
                    color: metalStyle.on,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Container(
                      height: 24,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        gradient: metalStyle.gradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        widthFactor: 1,
                        child: Text(
                          item.purity,
                          style: context.type.tag.copyWith(
                            color: metalStyle.on,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    Container(
                      height: 24,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: c.paper,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        widthFactor: 1,
                        child: Text(
                          _ownerLabel(l10n, item.ownerId),
                          style: context.type.tag.copyWith(
                            color: c.text,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.type.section.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  weightLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.type.meta.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: c.text2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoldRatesSheet extends ConsumerStatefulWidget {
  const _GoldRatesSheet();

  @override
  ConsumerState<_GoldRatesSheet> createState() => _GoldRatesSheetState();
}

class _GoldRatesSheetState extends ConsumerState<_GoldRatesSheet> {
  final _goldController = TextEditingController();
  final _silverController = TextEditingController();
  bool _initialized = false;
  String? _error;

  @override
  void dispose() {
    _goldController.dispose();
    _silverController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final base = ref.read(baseCurrencyProvider);
    final now = ref.read(clockProvider).now();
    final repo = ref.read(goldRateRepositoryProvider);

    Money? parse(TextEditingController c) {
      final raw = fromBanglaDigits(c.text).replaceAll(',', '').trim();
      if (raw.isEmpty) return Money.zero(base);
      try {
        return Money.parse(raw, base);
      } on FormatException {
        return null;
      }
    }

    final gold = parse(_goldController);
    final silver = parse(_silverController);
    if (gold == null ||
        silver == null ||
        gold.isNegative ||
        silver.isNegative) {
      setState(() => _error = l10n.errorInvalidAmount);
      return;
    }

    await repo.upsert(
      GoldRate(
        id: 'rate_gold',
        metal: Metal.gold,
        ratePerGramMinor: gold.minor,
        currencyCode: base.code,
        updatedAt: now,
      ),
    );
    await repo.upsert(
      GoldRate(
        id: 'rate_silver',
        metal: Metal.silver,
        ratePerGramMinor: silver.minor,
        currencyCode: base.code,
        updatedAt: now,
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final base = ref.watch(baseCurrencyProvider);
    final fmt = ref.watch(amountFormatProvider);
    final rates = ref.watch(goldRatesProvider).value ?? const <GoldRate>[];

    if (!_initialized && rates.isNotEmpty) {
      _initialized = true;
      for (final r in rates) {
        final plain = AmountFormat(symbol: false).format(r.ratePerGram);
        if (r.metal == Metal.gold) {
          _goldController.text = plain;
        } else if (r.metal == Metal.silver) {
          _silverController.text = plain;
        }
      }
    }

    int? parsedMinor(TextEditingController ctrl) {
      final raw = fromBanglaDigits(ctrl.text).replaceAll(',', '').trim();
      if (raw.isEmpty) return null;
      try {
        return Money.parse(raw, base).minor;
      } on FormatException {
        return null;
      }
    }

    final goldMinor = parsedMinor(_goldController);
    final goldVori = goldMinor == null
        ? null
        : GoldRate(
            id: 'preview',
            metal: Metal.gold,
            ratePerGramMinor: goldMinor,
            currencyCode: base.code,
            updatedAt: ref.watch(clockProvider).now(),
          ).ratePerVori;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.jewelryUpdateRates,
            style: context.type.title.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _goldController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText:
                  '${l10n.jewelryMetalGold} — ${l10n.jewelryRatePerGram}',
              prefixText: '${base.symbol} ',
              helperText: goldVori == null
                  ? null
                  : l10n.jewelryRatePerVori(fmt.format(goldVori)),
            ),
            onChanged: (_) => setState(() => _error = null),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _silverController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText:
                  '${l10n.jewelryMetalSilver} — ${l10n.jewelryRatePerGram}',
              prefixText: '${base.symbol} ',
            ),
            onChanged: (_) => setState(() => _error = null),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: context.type.meta.copyWith(color: c.expense)),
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
              FilledButton(onPressed: _save, child: Text(l10n.save)),
            ],
          ),
        ],
      ),
    );
  }
}

class _UnitConverterSheet extends StatefulWidget {
  const _UnitConverterSheet();

  @override
  State<_UnitConverterSheet> createState() => _UnitConverterSheetState();
}

class _UnitConverterSheetState extends State<_UnitConverterSheet> {
  final _gramsCtrl = TextEditingController(text: '11.664');
  Weight _weight = const Weight.milligrams(Weight.mgPerVori);

  @override
  void dispose() {
    _gramsCtrl.dispose();
    super.dispose();
  }

  void _onGramsChanged(String text) {
    final normalized = fromBanglaDigits(text).trim();
    if (normalized.isEmpty) {
      setState(() => _weight = const Weight.zero());
      return;
    }
    try {
      setState(() => _weight = Weight.parseGrams(normalized));
    } on FormatException {
      // Keep the last valid weight while typing.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final parts = _weight.toVori();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.jewelryUnitConverter,
            style: context.type.title.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _gramsCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l10n.jewelryWeightGrams,
              suffixText: l10n.jewelryUnitGram,
            ),
            onChanged: _onGramsChanged,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _UnitBox(
                  label: l10n.jewelryUnitVori,
                  value: parts.format(),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _UnitBox(
                  label: l10n.jewelryUnitTola,
                  value: formatTola(_weight),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _PartChip(label: l10n.jewelryVoriLabel, val: '${parts.vori}'),
                _PartChip(label: l10n.jewelryAnaLabel, val: '${parts.ana}'),
                _PartChip(label: l10n.jewelryRatiLabel, val: '${parts.rati}'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UnitBox extends StatelessWidget {
  const _UnitBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.type.tag),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.type.section.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _PartChip extends StatelessWidget {
  const _PartChip({required this.label, required this.val});

  final String label;
  final String val;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: context.type.tag),
        const SizedBox(height: 2),
        Text(
          val,
          style: context.type.section.copyWith(fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _JewelryFormSheet extends StatefulWidget {
  const _JewelryFormSheet({
    required this.existing,
    required this.currency,
    required this.newId,
  });

  final JewelryItem? existing;
  final Currency currency;
  final String Function() newId;

  @override
  State<_JewelryFormSheet> createState() => _JewelryFormSheetState();
}

class _JewelryFormSheetState extends State<_JewelryFormSheet> {
  final _nameCtrl = TextEditingController();
  final _voriCtrl = TextEditingController();
  final _anaCtrl = TextEditingController();
  final _ratiCtrl = TextEditingController();
  final _gramsCtrl = TextEditingController();
  final _stoneCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _makingCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  Metal _metal = Metal.gold;
  String _purity = '22K';
  String _ownerId = 'household';
  bool _useGrams = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _nameCtrl.text = e.name;
      _metal = e.metal;
      _purity = e.purity;
      _ownerId = e.ownerId;
      _locationCtrl.text = e.location ?? '';
      _notesCtrl.text = e.notes;
      final parts = e.weight.toVori();
      if (parts.vori > 0) _voriCtrl.text = '${parts.vori}';
      if (parts.ana > 0) _anaCtrl.text = '${parts.ana}';
      if (parts.rati > 0) _ratiCtrl.text = '${parts.rati}';
      _gramsCtrl.text = e.weight.grams(decimals: 3);
      if (e.stoneWeightMg > 0) {
        _stoneCtrl.text = Weight.milligrams(e.stoneWeightMg).grams(decimals: 3);
      }
      if (e.purchasePriceMinor != null) {
        _priceCtrl.text = AmountFormat(symbol: false)
            .format(Money(e.purchasePriceMinor!, widget.currency));
      }
      if (e.makingChargeMinor != null) {
        _makingCtrl.text = AmountFormat(symbol: false)
            .format(Money(e.makingChargeMinor!, widget.currency));
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _voriCtrl.dispose();
    _anaCtrl.dispose();
    _ratiCtrl.dispose();
    _gramsCtrl.dispose();
    _stoneCtrl.dispose();
    _locationCtrl.dispose();
    _priceCtrl.dispose();
    _makingCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  int? _parseOptionalMoney(TextEditingController ctrl) {
    final raw = fromBanglaDigits(ctrl.text).replaceAll(',', '').trim();
    if (raw.isEmpty) return null;
    try {
      return Money.parse(raw, widget.currency).minor;
    } on FormatException {
      return -1;
    }
  }

  void _submit() {
    final l10n = AppLocalizations.of(context);
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => _error = l10n.jewelryErrorName);
      return;
    }

    int mg = 0;
    if (_useGrams) {
      final rawG = fromBanglaDigits(_gramsCtrl.text).trim();
      if (rawG.isEmpty) {
        setState(() => _error = l10n.jewelryErrorWeight);
        return;
      }
      try {
        mg = Weight.parseGrams(rawG).mg;
      } on FormatException {
        setState(() => _error = l10n.jewelryErrorWeight);
        return;
      }
    } else {
      final v = int.tryParse(fromBanglaDigits(_voriCtrl.text).trim()) ?? 0;
      final a = int.tryParse(fromBanglaDigits(_anaCtrl.text).trim()) ?? 0;
      final r = int.tryParse(fromBanglaDigits(_ratiCtrl.text).trim()) ?? 0;
      if (v < 0 || a < 0 || r < 0) {
        setState(() => _error = l10n.jewelryErrorWeight);
        return;
      }
      mg = Weight.fromVori(vori: v, ana: a, rati: r).mg;
    }

    if (mg <= 0) {
      setState(() => _error = l10n.jewelryErrorWeight);
      return;
    }

    var stoneMg = 0;
    final rawStone = fromBanglaDigits(_stoneCtrl.text).trim();
    if (rawStone.isNotEmpty) {
      try {
        stoneMg = Weight.parseGrams(rawStone).mg;
      } on FormatException {
        setState(() => _error = l10n.jewelryErrorWeight);
        return;
      }
    }
    if (stoneMg < 0 || stoneMg >= mg) {
      setState(() => _error = l10n.jewelryErrorWeight);
      return;
    }

    final priceMinor = _parseOptionalMoney(_priceCtrl);
    final makingMinor = _parseOptionalMoney(_makingCtrl);
    if (priceMinor == -1 || makingMinor == -1) {
      setState(() => _error = l10n.errorInvalidAmount);
      return;
    }

    final location = _locationCtrl.text.trim();
    final item = JewelryItem(
      id: widget.existing?.id ?? widget.newId(),
      name: name,
      metal: _metal,
      purity: _purity,
      weightMg: mg,
      stoneWeightMg: stoneMg,
      makingChargeMinor: makingMinor,
      purchasePriceMinor: priceMinor,
      purchasedAt: widget.existing?.purchasedAt,
      ownerId: _ownerId,
      location: location.isEmpty ? null : location,
      photos: widget.existing?.photos ?? const <String>[],
      notes: _notesCtrl.text.trim(),
    );
    Navigator.of(context).pop(item);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final owners = <(String, String)>[
      ('household', l10n.ownerHousehold),
      ('self', l10n.ownerSelf),
      ('wife', l10n.ownerWife),
      ('mother', l10n.ownerMother),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.existing == null ? l10n.jewelryAdd : l10n.jewelryEdit,
            style: context.type.title.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _nameCtrl,
            autofocus: widget.existing == null,
            decoration: InputDecoration(labelText: l10n.jewelryNameLabel),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ChoiceChip(
                label: Text(l10n.jewelryMetalGold),
                selected: _metal == Metal.gold,
                onSelected: (_) => setState(() => _metal = Metal.gold),
              ),
              ChoiceChip(
                label: Text(l10n.jewelryMetalSilver),
                selected: _metal == Metal.silver,
                onSelected: (_) => setState(() => _metal = Metal.silver),
              ),
              ChoiceChip(
                label: Text(l10n.jewelryMetalOther),
                selected: _metal == Metal.other,
                onSelected: (_) => setState(() => _metal = Metal.other),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final p in ['24K', '22K', '21K', '18K', 'Traditional'])
                ChoiceChip(
                  label: Text(p),
                  selected: _purity == p,
                  onSelected: (_) => setState(() => _purity = p),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ChoiceChip(
                label: Text(l10n.jewelryWeightModeVori),
                selected: !_useGrams,
                onSelected: (_) => setState(() => _useGrams = false),
              ),
              ChoiceChip(
                label: Text(l10n.jewelryWeightModeGram),
                selected: _useGrams,
                onSelected: (_) => setState(() => _useGrams = true),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_useGrams)
            TextField(
              controller: _gramsCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.jewelryWeightGrams,
                suffixText: l10n.jewelryUnitGram,
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _voriCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.jewelryVoriLabel,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _anaCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.jewelryAnaLabel,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _ratiCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.jewelryRatiLabel,
                    ),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (id, label) in owners)
                ChoiceChip(
                  label: Text(label),
                  selected: _ownerId == id,
                  onSelected: (_) => setState(() => _ownerId = id),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _priceCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.jewelryPurchasePrice,
                    prefixText: '${widget.currency.symbol} ',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _makingCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.jewelryMakingCharge,
                    prefixText: '${widget.currency.symbol} ',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _locationCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.jewelryLocationLabel,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _stoneCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.jewelryStoneWeight,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _notesCtrl,
            decoration: InputDecoration(labelText: l10n.jewelryNotesLabel),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: context.type.meta.copyWith(color: c.expense)),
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
    );
  }
}
