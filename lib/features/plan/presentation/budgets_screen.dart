import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/category_palette.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/app_sheet.dart';
import 'package:pocket_flow/design/widgets/category_grid_sheet.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/categories/domain/category.dart';
import 'package:pocket_flow/features/categories/presentation/category_providers.dart';
import 'package:pocket_flow/features/plan/domain/budget.dart';
import 'package:pocket_flow/features/plan/domain/goal.dart';
import 'package:pocket_flow/features/plan/presentation/plan_providers.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Budgets and goals screen (`/budgets`) matching `Budgets.dc.html`.
class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  Future<void> _openAddBudgetSheet(BuildContext context, {Budget? existing}) {
    return showAppSheet<void>(
      context: context,
      builder: (_) => _BudgetFormSheet(existing: existing),
    );
  }

  Future<void> _openAddGoalSheet(BuildContext context) {
    return showAppSheet<void>(
      context: context,
      builder: (_) => const _AddGoalSheet(),
    );
  }

  Future<void> _openGoalDetailSheet(BuildContext context, Goal goal) {
    return showAppSheet<void>(
      context: context,
      builder: (_) => _GoalContributeSheet(goal: goal),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final fmt = ref.watch(amountFormatProvider);
    final base = ref.watch(baseCurrencyProvider);
    final now = ref.watch(clockProvider).now();
    final locale = Localizations.localeOf(context).toString();
    final bangla = fmt.bangla;

    final progressAsync = ref.watch(budgetProgressProvider);
    final goalsAsync = ref.watch(goalsProvider);
    final categories = {
      for (final k in ref.watch(categoriesProvider).value ?? const <Category>[])
        k.id: k,
    };

    final monthName = DateFormat.MMMM(locale).format(now);
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final daysLeft = (daysInMonth - now.day).clamp(1, 31);

    return Scaffold(
      backgroundColor: c.paper,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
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
                      width: 44,
                      height: 44,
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
                    l10n.menuBudgets,
                    style: context.type.title.copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c.paper,
                    border: Border.all(color: c.edge),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    monthName,
                    style: context.type.section.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            progressAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Text('$e'),
              data: (summary) {
                final remainingMinor =
                    summary.totalLimit.minor - summary.totalSpent.minor;
                final dailyMinor = remainingMinor > 0
                    ? remainingMinor ~/ daysLeft
                    : 0;
                final paceText = remainingMinor >= 0
                    ? l10n.budgetPace(
                        daysLeft,
                        fmt.format(Money(dailyMinor, base)),
                      )
                    : l10n.budgetOverPace(
                        daysLeft,
                        fmt.format(Money(-remainingMinor, base)),
                      );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: c.ink,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.spentThisMonth,
                            style: context.type.label.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: c.onInk.withValues(alpha: 0.8),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Flexible(
                                child: Text(
                                  fmt.format(summary.totalSpent),
                                  style: context.type.amountL.copyWith(
                                    fontSize: 30,
                                    color: c.onInk,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                l10n.budgetOfShort(
                                  fmt.format(summary.totalLimit),
                                ),
                                style: context.type.label.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: c.onInk.withValues(alpha: 0.8),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(5),
                            child: Stack(
                              children: [
                                Container(
                                  height: 10,
                                  width: double.infinity,
                                  color: c.onInk.withValues(alpha: 0.16),
                                ),
                                FractionallySizedBox(
                                  widthFactor: summary.ratio,
                                  child: Container(
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: summary.isOver
                                          ? c.expense
                                          : c.mint,
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            bangla ? toBanglaDigits(paceText) : paceText,
                            style: context.type.label.copyWith(
                              fontWeight: FontWeight.w600,
                              color: c.onInk.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (summary.items.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          l10n.budgetNoBudgetsYet,
                          style: context.type.meta,
                        ),
                      ),
                    for (final item in summary.items) ...[
                      _BudgetCard(
                        item: item,
                        category: categories[item.budget.categoryId],
                        bangla: bangla,
                        fmt: fmt,
                        onTap: () =>
                            _openAddBudgetSheet(context, existing: item.budget),
                      ),
                      const SizedBox(height: 14),
                    ],
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Semantics(
                        button: true,
                        label: l10n.budgetAddAction,
                        excludeSemantics: true,
                        child: Pressable(
                          radius: 20,
                          onTap: () => _openAddBudgetSheet(context),
                          child: Container(
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: c.card,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AppIconView(
                                  AppIcon.plus,
                                  size: AppIconSize.tile,
                                  color: c.text,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  l10n.budgetAddAction,
                                  style: context.type.label.copyWith(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: c.text,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.goalsAndReserved,
                    style: context.type.section.copyWith(fontSize: 17),
                  ),
                ),
                Semantics(
                  container: true,
                  button: true,
                  label: l10n.newGoal,
                  excludeSemantics: true,
                  child: Pressable(
                    circle: true,
                    effectColor: c.onPrimary,
                    onTap: () => _openAddGoalSheet(context),
                    child: SizedBox(
                      width: kMinTapTarget,
                      height: kMinTapTarget,
                      child: Center(
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: c.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: AppIconView(
                              AppIcon.plus,
                              size: 18,
                              color: c.onPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            goalsAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (e, _) => Text('$e'),
              data: (goals) {
                if (goals.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(l10n.noGoalsYet, style: context.type.meta),
                  );
                }
                return LayoutBuilder(
                  builder: (context, box) {
                    const gap = 8.0;
                    final cardWidth = (box.maxWidth - gap * 2) / 3;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final g in goals)
                          SizedBox(
                            width: cardWidth,
                            child: _GoalCard(
                              goal: g,
                              fmt: fmt,
                              onTap: () => _openGoalDetailSheet(context, g),
                            ),
                          ),
                      ],
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({
    required this.item,
    required this.category,
    required this.bangla,
    required this.fmt,
    required this.onTap,
  });

  final BudgetProgressItem item;
  final Category? category;
  final bool bangla;
  final AmountFormat fmt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final tone = categoryTone(category?.colorKey ?? 'indigo');
    final icon = categoryAppIcon(category?.iconKey ?? '');
    final name = category?.name(bangla: bangla) ?? item.budget.categoryId;

    final statusText = item.isOver
        ? l10n.budgetOverBy(fmt.format(-item.remaining))
        : l10n.budgetLeft(fmt.format(item.remaining));

    return Semantics(
      button: true,
      label: '$name, $statusText',
      excludeSemantics: true,
      child: Pressable(
        radius: 24,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: tone.tone,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: AppIconView(
                        icon,
                        size: AppIconSize.tile,
                        color: tone.onTone,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.type.section.copyWith(fontSize: 15),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    statusText,
                    style: context.type.section.copyWith(
                      fontSize: 14,
                      color: item.isOver ? c.expense : c.text,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: Stack(
                  children: [
                    Container(
                      height: 10,
                      width: double.infinity,
                      color: c.raised,
                    ),
                    FractionallySizedBox(
                      widthFactor: item.ratio,
                      child: Container(
                        height: 10,
                        decoration: BoxDecoration(
                          color: item.isOver ? c.expense : tone.tone,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.budgetOf(fmt.format(item.spent), fmt.format(item.limit)),
                style: context.type.label.copyWith(
                  fontWeight: FontWeight.w600,
                  color: c.text2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal, required this.fmt, required this.onTap});

  final Goal goal;
  final AmountFormat fmt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tone = categoryTone(goal.colorKey);
    final ratio = goalProgressRatio(goal);
    final percent = (ratio * 100).round();
    final aria = fmt.bangla
        ? toBanglaDigits(l10n.goalProgressAria(percent))
        : l10n.goalProgressAria(percent);

    return Semantics(
      button: true,
      label: '${goal.name}, ${fmt.format(goal.target)}, $aria',
      excludeSemantics: true,
      child: Pressable(
        radius: 22,
        effectColor: tone.onTone,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: tone.tone,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 40,
                height: 40,
                child: CustomPaint(
                  painter: _GoalRingPainter(
                    progress: ratio,
                    ringColor: tone.onTone,
                    trackColor: tone.onTone.withValues(alpha: 0.18),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                goal.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.type.label.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: tone.onTone,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                fmt.format(goal.target),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.label.copyWith(
                  fontWeight: FontWeight.w700,
                  color: tone.onTone,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoalRingPainter extends CustomPainter {
  const _GoalRingPainter({
    required this.progress,
    required this.ringColor,
    required this.trackColor,
  });

  final double progress;
  final Color ringColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 5.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - stroke) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;
    final arcPaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(_GoalRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.ringColor != ringColor ||
      oldDelegate.trackColor != trackColor;
}

class _BudgetFormSheet extends ConsumerStatefulWidget {
  const _BudgetFormSheet({this.existing});

  final Budget? existing;

  @override
  ConsumerState<_BudgetFormSheet> createState() => _BudgetFormSheetState();
}

class _BudgetFormSheetState extends ConsumerState<_BudgetFormSheet> {
  late String? _categoryId = widget.existing?.categoryId;
  late final TextEditingController _limitController;
  String? _error;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final initial = existing == null
        ? ''
        : '${existing.limitMinor ~/ existing.currency.factor}';
    _limitController = TextEditingController(text: initial);
  }

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  Future<void> _pickCategory(bool bangla) async {
    final categories = (ref.read(categoriesProvider).value ?? [])
        .where((k) => k.kind == CategoryKind.expense)
        .toList();
    final picked = await showCategoryGridSheet(
      context,
      title: AppLocalizations.of(context).chooseCategory,
      items: [
        for (final k in categories)
          CategoryGridItem(
            id: k.id,
            label: k.name(bangla: bangla),
            icon: categoryAppIcon(k.iconKey),
            fill: categoryTone(k.colorKey).tone,
            onFill: categoryTone(k.colorKey).onTone,
          ),
      ],
      selectedId: _categoryId,
    );
    if (picked != null && mounted) {
      setState(() {
        _categoryId = picked;
        _error = null;
      });
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final base = ref.read(baseCurrencyProvider);
    final categoryId = _categoryId;
    if (categoryId == null) {
      setState(() => _error = l10n.errorChooseCategory);
      return;
    }
    final raw = fromBanglaDigits(_limitController.text)
        .replaceAll(',', '')
        .trim();
    Money? parsed;
    try {
      parsed = raw.isEmpty ? null : Money.parse(raw, base);
    } on FormatException {
      parsed = null;
    }
    if (parsed == null || !parsed.isPositive) {
      setState(() => _error = l10n.errorInvalidAmount);
      return;
    }

    final budget = Budget(
      id: widget.existing?.id ?? ref.read(newIdProvider)(),
      categoryId: categoryId,
      limitMinor: parsed.minor,
      currencyCode: base.code,
    );
    await ref.read(budgetRepositoryProvider).upsert(budget);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final existing = widget.existing;
    if (existing == null) return;
    await ref.read(budgetRepositoryProvider).delete(existing.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final base = ref.watch(baseCurrencyProvider);
    final bangla = ref.watch(amountFormatProvider).bangla;
    final categories = (ref.watch(categoriesProvider).value ?? [])
        .where((k) => k.kind == CategoryKind.expense)
        .toList();
    Category? selected;
    for (final k in categories) {
      if (k.id == _categoryId) selected = k;
    }
    selected ??= categories.isNotEmpty && widget.existing == null
        ? null
        : selected;
    final tone = selected == null ? null : categoryTone(selected.colorKey);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.existing == null
                ? l10n.budgetAddAction
                : l10n.budgetEditAction,
            style: context.type.title.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpace.s12),
          Semantics(
            button: true,
            label: selected?.name(bangla: bangla) ?? l10n.chooseCategory,
            excludeSemantics: true,
            child: Pressable(
              radius: 16,
              onTap: () => _pickCategory(bangla),
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: tone?.tone ?? c.card,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    AppIconView(
                      selected == null
                          ? AppIcon.grid
                          : categoryAppIcon(selected.iconKey),
                      size: AppIconSize.control,
                      color: tone?.onTone ?? c.text,
                    ),
                    const SizedBox(width: AppSpace.s8),
                    Expanded(
                      child: Text(
                        selected?.name(bangla: bangla) ?? l10n.chooseCategory,
                        style: context.type.section.copyWith(
                          fontSize: 15,
                          color: tone?.onTone ?? c.text,
                        ),
                      ),
                    ),
                    AppIconView(
                      AppIcon.chevronRight,
                      size: AppIconSize.tile,
                      color: tone?.onTone ?? c.text,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.s12),
          TextField(
            controller: _limitController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: context.type.amountM,
            decoration: InputDecoration(
              labelText: l10n.budgetMonthlyLimit,
              prefixText: '${base.symbol} ',
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpace.s12),
            Text(_error!, style: context.type.meta.copyWith(color: c.expense)),
          ],
          const SizedBox(height: AppSpace.s16),
          Row(
            children: [
              if (widget.existing != null) ...[
                TextButton(
                  onPressed: _delete,
                  child: Text(
                    l10n.deleteAction,
                    style: TextStyle(color: c.expense),
                  ),
                ),
                const SizedBox(width: AppSpace.s8),
              ],
              Expanded(
                child: FilledButton(onPressed: _save, child: Text(l10n.save)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddGoalSheet extends ConsumerStatefulWidget {
  const _AddGoalSheet();

  @override
  ConsumerState<_AddGoalSheet> createState() => _AddGoalSheetState();
}

class _AddGoalSheetState extends ConsumerState<_AddGoalSheet> {
  static const _colorKeys = [
    'indigo',
    'amber',
    'pink',
    'mint',
    'blue',
    'violet',
    'coral',
  ];

  final _name = TextEditingController();
  final _target = TextEditingController();
  final _saved = TextEditingController();
  String _colorKey = 'indigo';
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    _saved.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final base = ref.read(baseCurrencyProvider);
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = l10n.errorMissingName);
      return;
    }

    Money? parse(String text) {
      final raw = fromBanglaDigits(text).replaceAll(',', '').trim();
      if (raw.isEmpty) return Money.zero(base);
      try {
        return Money.parse(raw, base);
      } on FormatException {
        return null;
      }
    }

    final targetRaw = fromBanglaDigits(_target.text).replaceAll(',', '').trim();
    final targetMoney = targetRaw.isEmpty ? null : parse(_target.text);
    if (targetMoney == null || !targetMoney.isPositive) {
      setState(() => _error = l10n.errorInvalidAmount);
      return;
    }

    final savedMoney = parse(_saved.text);
    if (savedMoney == null || savedMoney.isNegative) {
      setState(() => _error = l10n.errorInvalidAmount);
      return;
    }

    final goal = Goal(
      id: ref.read(newIdProvider)(),
      name: name,
      targetMinor: targetMoney.minor,
      savedMinor: savedMoney.minor,
      currencyCode: base.code,
      colorKey: _colorKey,
    );
    await ref.read(goalRepositoryProvider).upsert(goal);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final base = ref.watch(baseCurrencyProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.newGoal,
            style: context.type.title.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpace.s12),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: l10n.goalNameLabel),
          ),
          const SizedBox(height: AppSpace.s12),
          TextField(
            controller: _target,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: context.type.amountM,
            decoration: InputDecoration(
              labelText: l10n.goalTargetLabel,
              prefixText: '${base.symbol} ',
            ),
          ),
          const SizedBox(height: AppSpace.s12),
          TextField(
            controller: _saved,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: context.type.amountM,
            decoration: InputDecoration(
              labelText: l10n.goalSavedLabel,
              prefixText: '${base.symbol} ',
            ),
          ),
          const SizedBox(height: AppSpace.s12),
          Text(l10n.goalColorLabel, style: context.type.label),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            children: [
              for (final key in _colorKeys)
                GestureDetector(
                  onTap: () => setState(() => _colorKey = key),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: categoryTone(key).tone,
                      shape: BoxShape.circle,
                      border: key == _colorKey
                          ? Border.all(color: c.text, width: 3)
                          : null,
                    ),
                  ),
                ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpace.s12),
            Text(_error!, style: context.type.meta.copyWith(color: c.expense)),
          ],
          const SizedBox(height: AppSpace.s16),
          FilledButton(onPressed: _save, child: Text(l10n.save)),
        ],
      ),
    );
  }
}

class _GoalContributeSheet extends ConsumerStatefulWidget {
  const _GoalContributeSheet({required this.goal});

  final Goal goal;

  @override
  ConsumerState<_GoalContributeSheet> createState() =>
      _GoalContributeSheetState();
}

class _GoalContributeSheetState extends ConsumerState<_GoalContributeSheet> {
  final _amount = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _addContribution() async {
    final l10n = AppLocalizations.of(context);
    final currency = widget.goal.currency;
    final raw = fromBanglaDigits(_amount.text).replaceAll(',', '').trim();
    Money? parsed;
    try {
      parsed = raw.isEmpty ? null : Money.parse(raw, currency);
    } on FormatException {
      parsed = null;
    }
    if (parsed == null || !parsed.isPositive) {
      setState(() => _error = l10n.errorInvalidAmount);
      return;
    }
    final updated = widget.goal.copyWith(
      savedMinor: widget.goal.savedMinor + parsed.minor,
    );
    await ref.read(goalRepositoryProvider).upsert(updated);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    await ref.read(goalRepositoryProvider).delete(widget.goal.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final fmt = ref.watch(amountFormatProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.goal.name,
            style: context.type.title.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.budgetOf(
              fmt.format(widget.goal.saved),
              fmt.format(widget.goal.target),
            ),
            style: context.type.meta,
          ),
          const SizedBox(height: AppSpace.s12),
          TextField(
            controller: _amount,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: context.type.amountM,
            decoration: InputDecoration(
              labelText: l10n.goalContributionAmount,
              prefixText: '${widget.goal.currency.symbol} ',
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpace.s12),
            Text(_error!, style: context.type.meta.copyWith(color: c.expense)),
          ],
          const SizedBox(height: AppSpace.s16),
          Row(
            children: [
              TextButton(
                onPressed: _delete,
                child: Text(
                  l10n.deleteAction,
                  style: TextStyle(color: c.expense),
                ),
              ),
              const SizedBox(width: AppSpace.s8),
              Expanded(
                child: FilledButton(
                  onPressed: _addContribution,
                  child: Text(l10n.goalAddContribution),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
