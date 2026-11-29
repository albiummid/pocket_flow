import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/clock.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/category_palette.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/app_sheet.dart';
import 'package:pocket_flow/design/widgets/circle_icon_button.dart';
import 'package:pocket_flow/design/widgets/pill_chip.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/design/widgets/tinted_tile.dart';
import 'package:pocket_flow/features/categories/domain/category.dart';
import 'package:pocket_flow/features/categories/presentation/category_providers.dart';
import 'package:pocket_flow/features/notifications/presentation/notification_providers.dart';
import 'package:pocket_flow/features/plan/domain/planned_payment.dart';
import 'package:pocket_flow/features/plan/presentation/due_popup.dart';
import 'package:pocket_flow/features/plan/presentation/plan_providers.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/speed_entry/domain/buying_list_item.dart';
import 'package:pocket_flow/features/speed_entry/presentation/speed_entry_providers.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

enum _PlanFilter { all, expense, income, overdue, upcoming }

/// Plan tab (v2): header, 10-day two-tone picker strip, filter chips row,
/// tap-to-pay checklist items, and Budgets summary link.
class PlanScreen extends ConsumerStatefulWidget {
  const PlanScreen({super.key, this.onOpenMenu});

  final VoidCallback? onOpenMenu;

  @override
  ConsumerState<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends ConsumerState<PlanScreen> {
  int? _selectedDayOffset;
  bool _searchOpen = false;
  final _searchCtrl = TextEditingController();
  String _query = '';
  _PlanFilter _filter = _PlanFilter.all;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _clearFilters() {
    setState(() {
      _selectedDayOffset = null;
      _filter = _PlanFilter.all;
      _query = '';
      _searchOpen = false;
      _searchCtrl.clear();
    });
  }

  Future<void> _showFilterSheet() async {
    final l10n = AppLocalizations.of(context);
    final options = [
      (_PlanFilter.all, l10n.planAll),
      (_PlanFilter.expense, l10n.kindExpense),
      (_PlanFilter.income, l10n.kindIncome),
      (_PlanFilter.overdue, l10n.planTagOverdue),
      (_PlanFilter.upcoming, l10n.plannedComingUp),
    ];
    final picked = await showAppSheet<_PlanFilter>(
      context: context,
      builder: (ctx) => IvySheetBody(
        title: l10n.planFilter,
        closeLabel: l10n.closeAction,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (f, label) in options)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.s8),
                child: Pressable(
                  radius: AppRadius.card,
                  onTap: () => Navigator.of(ctx).pop(f),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: _filter == f
                          ? ctx.colors.accentSoft
                          : ctx.colors.card,
                      borderRadius: BorderRadius.circular(AppRadius.card),
                      border: Border.all(
                        color: _filter == f
                            ? ctx.colors.primary
                            : ctx.colors.line,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            label,
                            style: ctx.type.section.copyWith(fontSize: 15),
                          ),
                        ),
                        if (_filter == f)
                          AppIconView(
                            AppIcon.check,
                            size: AppIconSize.control,
                            color: ctx.colors.primaryText,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    if (picked != null && mounted) {
      setState(() => _filter = picked);
    }
  }

  Future<void> _showHintsSheet() {
    final l10n = AppLocalizations.of(context);
    return showAppSheet<void>(
      context: context,
      builder: (ctx) => IvySheetBody(
        title: l10n.planHelp,
        closeLabel: l10n.closeAction,
        ctaLabel: l10n.closeAction,
        onCta: () => Navigator.of(ctx).pop(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '• ${l10n.plannedPaymentsTitle}: tap any item to review and pay it, or check the circle to mark it done.',
              style: ctx.type.body,
            ),
            const SizedBox(height: AppSpace.s8),
            Text(
              '• ${l10n.safeToSpendToday}: upcoming bills before your next income are reserved automatically.',
              style: ctx.type.body,
            ),
            const SizedBox(height: AppSpace.s8),
            Text(
              '• Tap any day pill above to filter by date, or tap ${l10n.planAll} to see every item.',
              style: ctx.type.body,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final now = ref.watch(clockProvider).now();
    final payments =
        ref.watch(plannedPaymentsProvider).value ?? const <PlannedPayment>[];
    final buyingList =
        ref.watch(buyingListItemsProvider).value ?? const <BuyingListItem>[];
    final budgetProgress = ref.watch(budgetProgressProvider).value;
    final categories = {
      for (final k in ref.watch(categoriesProvider).value ?? const <Category>[])
        k.id: k,
    };
    final base = ref.watch(baseCurrencyProvider);
    final fmt = ref.watch(amountFormatProvider);
    final locale = Localizations.localeOf(context).toString();
    final bangla = fmt.bangla;
    String digits(String s) => bangla ? toBanglaDigits(s) : s;

    // 10 days starting from yesterday (-1 .. +8), matching Plan.dc.html.
    final days = [
      for (var offset = -1; offset < 9; offset++)
        DateTime(now.year, now.month, now.day + offset),
    ];

    final filteredPayments = [
      for (final payment in payments)
        if (payment.status != PlannedStatus.skipped &&
            (_selectedDayOffset == null ||
                payment.dueDate.startOfDay ==
                    days[_selectedDayOffset! + 1].startOfDay) &&
            (_query.isEmpty ||
                payment.title.toLowerCase().contains(_query.toLowerCase()) ||
                (categories[payment.categoryId]
                        ?.name(bangla: bangla)
                        .toLowerCase()
                        .contains(_query.toLowerCase()) ??
                    false)) &&
            switch (_filter) {
              _PlanFilter.all => true,
              _PlanFilter.expense => payment.kind == TransactionKind.expense,
              _PlanFilter.income => payment.kind == TransactionKind.income,
              _PlanFilter.overdue => payment.isOverdue(now),
              _PlanFilter.upcoming =>
                payment.status == PlannedStatus.pending &&
                    !payment.isOverdue(now),
            })
          payment,
    ];

    final onTrackCount = budgetProgress?.onTrackCount ?? 0;
    final overCount = budgetProgress?.overCount ?? 0;
    final hasAlerts = ref.watch(notificationsFeedProvider).isNotEmpty;

    return Scaffold(
      backgroundColor: c.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 20, 14),
              child: SizedBox(
                height: 48,
                child: Row(
                  children: [
                    _HeaderIconButton(
                      icon: AppIcon.back,
                      size: AppIconSize.control,
                      color: c.text,
                      label: l10n.backAction,
                      onTap: () => context.pop(),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        l10n.tabPlan,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.type.title.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    _HeaderIconButton(
                      icon: AppIcon.search,
                      size: AppIconSize.nav,
                      color: c.text,
                      label: l10n.planSearch,
                      onTap: () => setState(() {
                        _searchOpen = !_searchOpen;
                        if (!_searchOpen) {
                          _query = '';
                          _searchCtrl.clear();
                        }
                      }),
                    ),
                    _HeaderIconButton(
                      icon: AppIcon.plannedCal,
                      size: AppIconSize.nav,
                      color: c.text,
                      label: l10n.planMonthView,
                      onTap: () => context.push('/planned'),
                    ),
                    _HeaderIconButton(
                      icon: AppIcon.help,
                      size: AppIconSize.nav,
                      color: c.text,
                      label: l10n.planHelp,
                      onTap: _showHintsSheet,
                    ),
                    const SizedBox(width: AppSpace.s8),
                    CircleIconButton(
                      icon: AppIcon.bell,
                      label: l10n.notificationsLabel,
                      showDot: hasAlerts,
                      onTap: () => context.push('/notifications'),
                    ),
                    const SizedBox(width: AppSpace.s8),
                    CircleIconButton(
                      icon: AppIcon.chevronDown,
                      label: l10n.openMenu,
                      onTap: widget.onOpenMenu ?? () {},
                    ),
                  ],
                ),
              ),
            ),
            if (_searchOpen)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: TextField(
                  controller: _searchCtrl,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: l10n.planSearch,
                    prefixIcon: Icon(AppIcon.search.data, size: 18),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: Icon(AppIcon.close.data, size: 18),
                            onPressed: () => setState(() {
                              _searchCtrl.clear();
                              _query = '';
                            }),
                          )
                        : null,
                  ),
                  onChanged: (v) => setState(() => _query = v.trim()),
                ),
              ),
            SizedBox(
              height: 53,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                itemCount: days.length,
                itemBuilder: (_, idx) {
                  final offset = idx - 1;
                  final date = days[idx];
                  final selected = offset == _selectedDayOffset;
                  final dow = DateFormat.E(locale).format(date);
                  final dayNum = digits('${date.day}');
                  return _DayPill(
                    dow: dow,
                    dayNum: dayNum,
                    selected: selected,
                    ariaLabel: DateFormat.MMMEd(locale).format(date),
                    onTap: () => setState(
                      () => _selectedDayOffset = selected ? null : offset,
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
              child: LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: box.maxWidth),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            PillChip(
                              label: l10n.planAll,
                              style: PillChipStyle.tinted,
                              selected:
                                  _selectedDayOffset == null &&
                                  _filter == _PlanFilter.all &&
                                  _query.isEmpty,
                              onPressed: _clearFilters,
                            ),
                            const SizedBox(width: 6),
                            PillChip(
                              label: l10n.planNewList,
                              icon: AppIcon.listAdd.data,
                              onPressed: () => context.push('/buying-list'),
                            ),
                          ],
                        ),
                        const SizedBox(width: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            PillIconButton(
                              icon: AppIcon.sliders.data,
                              label: l10n.planFilter,
                              onPressed: _showFilterSheet,
                            ),
                            PillIconButton(
                              icon: AppIcon.help.data,
                              label: l10n.planHints,
                              onPressed: _showHintsSheet,
                            ),
                            PillIconButton(
                              icon: AppIcon.close.data,
                              label: l10n.planClear,
                              onPressed: _clearFilters,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 120),
                children: [
                  for (final payment in filteredPayments)
                    _PlanPaymentRow(
                      payment: payment,
                      category: categories[payment.categoryId],
                      now: now,
                      locale: locale,
                      base: base,
                      fmt: fmt,
                      onTapItem: () => showDuePopup(context, payment),
                      onToggleDone: () async {
                        if (payment.status == PlannedStatus.pending) {
                          await ref.read(payPlannedPaymentProvider)(payment);
                        } else if (payment.status == PlannedStatus.paid) {
                          await ref
                              .read(plannedPaymentRepositoryProvider)
                              .upsert(
                                payment.copyWith(
                                  status: PlannedStatus.pending,
                                  paidAt: null,
                                ),
                              );
                        }
                      },
                    ),
                  if (buyingList.isNotEmpty)
                    _BuyingListPlanRow(
                      items: buyingList,
                      base: base,
                      fmt: fmt,
                      onTap: () => context.push('/buying-list'),
                    ),
                  const SizedBox(height: 12),
                  Pressable(
                    radius: AppRadius.chip,
                    onTap: () => context.push('/budgets'),
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: c.well,
                        borderRadius: BorderRadius.circular(AppRadius.chip),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text.rich(
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              TextSpan(
                                style: context.type.section.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                                children: [
                                  TextSpan(
                                    text: l10n.planBudgetsPrefix(onTrackCount),
                                  ),
                                  TextSpan(
                                    text: l10n.planBudgetsOver(overCount),
                                    style: TextStyle(
                                      color: overCount > 0
                                          ? c.expense
                                          : c.text2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          AppIconView(
                            AppIcon.chevronRight,
                            size: 16,
                            color: c.text2,
                          ),
                        ],
                      ),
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

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.size,
    required this.color,
    required this.label,
    required this.onTap,
  });

  final AppIcon icon;
  final double size;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Pressable(
        circle: true,
        onTap: onTap,
        child: SizedBox(
          width: kMinTapTarget,
          height: 48,
          child: Center(
            child: AppIconView(icon, size: size, color: color),
          ),
        ),
      ),
    );
  }
}

class _DayPill extends StatelessWidget {
  const _DayPill({
    required this.dow,
    required this.dayNum,
    required this.selected,
    required this.ariaLabel,
    required this.onTap,
  });

  final String dow;
  final String dayNum;
  final bool selected;
  final String ariaLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final topBg = selected ? c.primary : c.dayPillTop;
    final bottomBg = selected ? c.dayPillSelectedBottom : c.dayPillBottom;
    final fgDay = selected ? c.onPrimary : c.text2;
    final fgNum = selected ? c.onPrimary : c.text;

    return Semantics(
      button: true,
      selected: selected,
      label: ariaLabel,
      excludeSemantics: true,
      child: Pressable(
        radius: AppRadius.dayPill,
        onTap: onTap,
        child: SizedBox(
          width: 47,
          height: 53,
          child: Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.dayPill),
              child: Container(
                width: 42,
                height: 53,
                color: topBg,
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      height: 19,
                      child: Center(
                        child: Text(
                          dow,
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          style: context.type.label.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: fgDay,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 34,
                      child: Container(
                        decoration: BoxDecoration(
                          color: bottomBg,
                          borderRadius: BorderRadius.circular(
                            AppRadius.dayPill,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            dayNum,
                            style: context.type.section.copyWith(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: fgNum,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (selected)
                      Positioned(
                        left: 15,
                        bottom: 3,
                        child: Container(
                          width: 12,
                          height: 3,
                          decoration: BoxDecoration(
                            color: c.dayPillHandle,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlanPaymentRow extends StatelessWidget {
  const _PlanPaymentRow({
    required this.payment,
    required this.category,
    required this.now,
    required this.locale,
    required this.base,
    required this.fmt,
    required this.onTapItem,
    required this.onToggleDone,
  });

  final PlannedPayment payment;
  final Category? category;
  final DateTime now;
  final String locale;
  final Currency base;
  final AmountFormat fmt;
  final VoidCallback onTapItem;
  final VoidCallback onToggleDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final done = payment.status == PlannedStatus.paid;
    final overdue = payment.isOverdue(now);
    final tileTone = categoryTone(category?.colorKey ?? 'violet');
    final icon = category != null
        ? categoryAppIcon(category!.iconKey)
        : AppIcon.bolt;

    final tagBg = overdue
        ? c.expense.withValues(alpha: 0.15)
        : tileTone.tone.withValues(alpha: 0.15);
    final tagFg = overdue ? c.expense : tileTone.fg(c.brightness);
    final tagLabel = overdue ? l10n.planTagOverdue : l10n.planTagBill;

    final isToday = payment.dueDate.startOfDay == now.startOfDay;
    final metaIcon = (overdue || isToday) ? AppIcon.clockHand : AppIcon.repeat;
    final rawMeta = overdue
        ? DateFormat('d MMM', locale).format(payment.dueDate)
        : (isToday
              ? DateFormat('h:mm a', locale).format(payment.dueDate)
              : DateFormat('E d MMM', locale).format(payment.dueDate));
    final metaText = fmt.bangla ? toBanglaDigits(rawMeta) : rawMeta;

    return Container(
      padding: const EdgeInsets.fromLTRB(4, 11, 0, 11),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.line)),
      ),
      child: Row(
        children: [
          TintedTile(
            icon: icon.data,
            tone: tileTone.tone,
            onTone: tileTone.onTone,
            fg: tileTone.fg(c.brightness),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Pressable(
              radius: 8,
              onTap: onTapItem,
              child: Opacity(
                opacity: done ? 0.5 : 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      payment.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.type.body.copyWith(
                        decoration: done ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 5,
                      runSpacing: 4,
                      children: [
                        _MiniChip(bg: tagBg, fg: tagFg, label: tagLabel),
                        _MiniChip(
                          bg: c.well,
                          fg: c.text2,
                          icon: metaIcon,
                          label: metaText,
                        ),
                        _MiniChip(
                          bg: c.well,
                          fg: overdue && !done ? c.expense : c.text,
                          bold: true,
                          label: fmt.format(payment.amount),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Semantics(
            button: true,
            toggled: done,
            label: 'Toggle ${payment.title}',
            child: Pressable(
              circle: true,
              onTap: onToggleDone,
              child: SizedBox(
                width: kMinTapTarget,
                height: kMinTapTarget,
                child: Center(
                  child: Container(
                    width: 25,
                    height: 25,
                    decoration: BoxDecoration(
                      color: done ? c.primary : c.well,
                      shape: BoxShape.circle,
                      border: done
                          ? null
                          : Border.all(
                              color: overdue ? c.expense : c.edge,
                              width: 2,
                            ),
                    ),
                    child: done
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
        ],
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({
    required this.bg,
    required this.fg,
    required this.label,
    this.icon,
    this.bold = false,
  });

  final Color bg;
  final Color fg;
  final String label;
  final AppIcon? icon;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 17,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            AppIconView(icon!, size: 11, color: fg),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: context.type.tag.copyWith(
              color: fg,
              fontWeight: bold ? FontWeight.w600 : FontWeight.w500,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _BuyingListPlanRow extends StatelessWidget {
  const _BuyingListPlanRow({
    required this.items,
    required this.base,
    required this.fmt,
    required this.onTap,
  });

  final List<BuyingListItem> items;
  final Currency base;
  final AmountFormat fmt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final doneCount = items.where((i) => i.done).length;
    final totalMinor = items.fold<int>(0, (sum, i) => sum + i.lineMinor);
    final tileTone = categoryTone('mint');
    final countText = fmt.bangla
        ? '${toBanglaDigits('$doneCount')}/${toBanglaDigits('${items.length}')}'
        : '$doneCount/${items.length}';

    return Container(
      padding: const EdgeInsets.fromLTRB(4, 11, 0, 11),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.line)),
      ),
      child: Row(
        children: [
          TintedTile(
            icon: AppIcon.cart.data,
            tone: tileTone.tone,
            onTone: tileTone.onTone,
            fg: tileTone.fg(c.brightness),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Pressable(
              radius: 8,
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          l10n.buyingListTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.type.body,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        countText,
                        style: context.type.body.copyWith(
                          fontSize: 15,
                          color: c.text2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 5,
                    runSpacing: 4,
                    children: [
                      _MiniChip(
                        bg: tileTone.tone.withValues(alpha: 0.15),
                        fg: tileTone.fg(c.brightness),
                        label: l10n.planTagList,
                      ),
                      _MiniChip(
                        bg: c.well,
                        fg: c.text2,
                        icon: AppIcon.repeat,
                        label: l10n.buyingListSubtitle,
                      ),
                      _MiniChip(
                        bg: c.well,
                        fg: c.text,
                        bold: true,
                        label: fmt.format(Money(totalMinor, base)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),
          Semantics(
            button: true,
            label: l10n.buyingListTitle,
            excludeSemantics: true,
            child: Pressable(
              circle: true,
              onTap: onTap,
              child: SizedBox(
                width: kMinTapTarget,
                height: kMinTapTarget,
                child: Center(
                  child: AppIconView(
                    AppIcon.chevronRight,
                    size: AppIconSize.control,
                    color: c.text2,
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
