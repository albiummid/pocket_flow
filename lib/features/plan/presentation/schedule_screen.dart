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
import 'package:pocket_flow/design/widgets/account_chip.dart';
import 'package:pocket_flow/design/widgets/category_grid_sheet.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/design/widgets/segmented_switch.dart';
import 'package:pocket_flow/features/accounts/presentation/account_providers.dart';
import 'package:pocket_flow/features/categories/domain/category.dart';
import 'package:pocket_flow/features/categories/presentation/category_providers.dart';
import 'package:pocket_flow/features/plan/domain/planned_payment.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Schedule a payment screen (`/schedule`) matching `Schedule.dc.html`.
class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  final _title = TextEditingController();
  final _amount = TextEditingController();
  TransactionKind _kind = TransactionKind.expense;
  String? _accountId;
  String? _categoryId;
  DateTime? _dueDate;
  RepeatRule _repeat = RepeatRule.monthly;
  final Set<int> _remindOffsets = {0, 1};
  bool _autoRecord = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  DateTime _effectiveDueDate(DateTime now) =>
      _dueDate ?? DateTime(now.year, now.month, now.day + 1, 20);

  Future<void> _pickDate(DateTime current) async {
    final now = ref.read(clockProvider).now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _dueDate = DateTime(
        picked.year,
        picked.month,
        picked.day,
        current.hour,
        current.minute,
      );
    });
  }

  Future<void> _pickTime(DateTime current) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _dueDate = DateTime(
        current.year,
        current.month,
        current.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  Future<void> _pickCategory(bool bangla) async {
    final catKind = _kind == TransactionKind.income
        ? CategoryKind.income
        : CategoryKind.expense;
    final categories = (ref.read(categoriesProvider).value ?? [])
        .where((k) => k.kind == catKind)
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
      setState(() => _categoryId = picked);
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final base = ref.read(baseCurrencyProvider);
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = l10n.errorMissingPaymentTitle);
      return;
    }

    final raw = fromBanglaDigits(_amount.text).replaceAll(',', '').trim();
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

    final accounts = (ref.read(accountsProvider).value ?? [])
        .where((a) => !a.archived)
        .toList();
    final accountId =
        _accountId ?? (accounts.isNotEmpty ? accounts.first.id : null);
    if (accountId == null) {
      setState(() => _error = l10n.noAccountsYet);
      return;
    }

    final now = ref.read(clockProvider).now();
    final payment = PlannedPayment(
      id: ref.read(newIdProvider)(),
      title: title,
      kind: _kind,
      amountMinor: parsed.minor,
      currencyCode: base.code,
      accountId: accountId,
      categoryId: _categoryId,
      dueDate: _effectiveDueDate(now),
      repeat: _repeat,
      autoRecord: _autoRecord,
      status: PlannedStatus.pending,
    );
    await ref.read(plannedPaymentRepositoryProvider).upsert(payment);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final base = ref.watch(baseCurrencyProvider);
    final fmt = ref.watch(amountFormatProvider);
    final bangla = fmt.bangla;
    final now = ref.watch(clockProvider).now();
    final locale = Localizations.localeOf(context).toString();
    final due = _effectiveDueDate(now);

    final accounts = (ref.watch(accountsProvider).value ?? [])
        .where((a) => !a.archived && a.type.isSpendable)
        .toList();
    final selectedAccountId =
        _accountId ?? (accounts.isNotEmpty ? accounts.first.id : null);

    final catKind = _kind == TransactionKind.income
        ? CategoryKind.income
        : CategoryKind.expense;
    final categories = (ref.watch(categoriesProvider).value ?? [])
        .where((k) => k.kind == catKind)
        .toList();
    Category? selectedCat;
    for (final k in categories) {
      if (k.id == _categoryId) selectedCat = k;
    }
    final catTone = selectedCat == null
        ? null
        : categoryTone(selectedCat.colorKey);

    final dateLabel = DateFormat('EEE, d MMM', locale).format(due);
    final timeLabel = DateFormat('h:mm a', locale).format(due);

    final nextThree = <String>[];
    if (_repeat != RepeatRule.once) {
      var cursor = due;
      for (var i = 0; i < 3; i++) {
        nextThree.add(DateFormat('d MMM', locale).format(cursor));
        cursor = nextDueDate(cursor, _repeat);
      }
    }
    final nextThreeText = l10n.scheduleNextThree(nextThree.join(', '));

    final remindChips = [
      (0, l10n.remindAtDueTime),
      (1, l10n.remindOneDayBefore),
      (2, l10n.remindOneHourBefore),
    ];

    final submitLabel = _repeat == RepeatRule.monthly
        ? l10n.scheduleSubmitMonthly
        : l10n.scheduleSubmit;

    return Scaffold(
      backgroundColor: c.paper,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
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
                            width: 44,
                            height: 44,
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
                        child: Text(
                          l10n.scheduleTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.type.title.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SegmentedSwitch(
                    labels: [l10n.kindExpense, l10n.kindIncome],
                    selected: _kind == TransactionKind.expense ? 0 : 1,
                    onChanged: (i) => setState(() {
                      _kind = i == 0
                          ? TransactionKind.expense
                          : TransactionKind.income;
                      _categoryId = null;
                    }),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: _title,
                          textCapitalization: TextCapitalization.sentences,
                          style: context.type.section,
                          decoration: InputDecoration(
                            labelText: l10n.fieldTitle,
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _amount,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: context.type.amountM,
                          decoration: InputDecoration(
                            labelText: l10n.fieldAmount,
                            prefixText: '${base.symbol} ',
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Pressable(
                                radius: 12,
                                onTap: () => _pickCategory(bangla),
                                child: Container(
                                  height: 44,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: catTone?.tone ?? c.paper,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      AppIconView(
                                        selectedCat == null
                                            ? AppIcon.grid
                                            : categoryAppIcon(
                                                selectedCat.iconKey,
                                              ),
                                        size: AppIconSize.tile,
                                        color: catTone?.onTone ?? c.text,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          selectedCat?.name(bangla: bangla) ??
                                              l10n.noCategory,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: context.type.label.copyWith(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: catTone?.onTone ?? c.text,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (accounts.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: AppSpace.s8,
                            runSpacing: AppSpace.s8,
                            children: [
                              for (final a in accounts)
                                AccountChip(
                                  label: a.name,
                                  icon: accountAppIcon(a),
                                  selected: selectedAccountId == a.id,
                                  onTap: () =>
                                      setState(() => _accountId = a.id),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _DarkPickerButton(
                          label: l10n.scheduleDateLabel,
                          value: bangla ? toBanglaDigits(dateLabel) : dateLabel,
                          onTap: () => _pickDate(due),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _DarkPickerButton(
                          label: l10n.scheduleTimeLabel,
                          value: bangla ? toBanglaDigits(timeLabel) : timeLabel,
                          onTap: () => _pickTime(due),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.scheduleRepeatLabel,
                    style: context.type.label.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        for (final rule in RepeatRule.values)
                          Expanded(
                            child: Semantics(
                              button: true,
                              selected: _repeat == rule,
                              label: _repeatLabel(l10n, rule),
                              excludeSemantics: true,
                              child: Pressable(
                                radius: 9,
                                onTap: () => setState(() => _repeat = rule),
                                child: Container(
                                  height: 40,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: _repeat == rule ? c.paper : null,
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: Text(
                                    _repeatLabel(l10n, rule),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.type.label.copyWith(
                                      fontSize: 13,
                                      fontWeight: _repeat == rule
                                          ? FontWeight.w700
                                          : FontWeight.w600,
                                      color: _repeat == rule ? c.text : c.text2,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (nextThree.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      bangla ? toBanglaDigits(nextThreeText) : nextThreeText,
                      style: context.type.label.copyWith(
                        fontWeight: FontWeight.w600,
                        color: c.text2,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Text(
                    l10n.scheduleRemindMe,
                    style: context.type.label.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final (id, label) in remindChips)
                        Semantics(
                          button: true,
                          toggled: _remindOffsets.contains(id),
                          label: label,
                          excludeSemantics: true,
                          child: Pressable(
                            radius: 10,
                            onTap: () => setState(() {
                              if (_remindOffsets.contains(id)) {
                                _remindOffsets.remove(id);
                              } else {
                                _remindOffsets.add(id);
                              }
                            }),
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
                                    color: _remindOffsets.contains(id)
                                        ? c.primary
                                        : c.card,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    label,
                                    style: context.type.label.copyWith(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: _remindOffsets.contains(id)
                                          ? c.onPrimary
                                          : c.text,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.scheduleWhenDue,
                    style: context.type.label.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _DueModeCard(
                    title: l10n.scheduleAskConfirm,
                    subtitle: l10n.scheduleAskConfirmSub,
                    selected: !_autoRecord,
                    onTap: () => setState(() => _autoRecord = false),
                  ),
                  const SizedBox(height: 8),
                  _DueModeCard(
                    title: l10n.scheduleAutoRecord,
                    subtitle: l10n.scheduleAutoRecordSub,
                    selected: _autoRecord,
                    onTap: () => setState(() => _autoRecord = true),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: context.type.meta.copyWith(color: c.expense),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
              child: Semantics(
                button: true,
                label: submitLabel,
                excludeSemantics: true,
                child: Pressable(
                  radius: 14,
                  effectColor: c.onPrimary,
                  onTap: _save,
                  child: Container(
                    height: 54,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      submitLabel,
                      style: context.type.section.copyWith(color: c.onPrimary),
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

  String _repeatLabel(AppLocalizations l10n, RepeatRule r) => switch (r) {
    RepeatRule.once => l10n.repeatOnce,
    RepeatRule.daily => l10n.repeatDaily,
    RepeatRule.weekly => l10n.repeatWeekly,
    RepeatRule.monthly => l10n.repeatMonthly,
  };
}

class _DarkPickerButton extends StatelessWidget {
  const _DarkPickerButton({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: '$label: $value',
      excludeSemantics: true,
      child: Pressable(
        radius: 14,
        effectColor: c.onInk,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: c.ink,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: context.type.label.copyWith(
                  fontWeight: FontWeight.w700,
                  color: c.onInk.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.section.copyWith(color: c.onInk),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DueModeCard extends StatelessWidget {
  const _DueModeCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: title,
      excludeSemantics: true,
      child: Pressable(
        radius: 14,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected ? c.primary : c.line,
              width: selected ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 20,
                height: 20,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? c.primaryText : c.text2,
                    width: 2,
                  ),
                ),
                child: selected
                    ? Center(
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: c.primaryText,
                            shape: BoxShape.circle,
                          ),
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.type.section.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: context.type.label.copyWith(
                        fontWeight: FontWeight.w600,
                        color: c.text2,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
