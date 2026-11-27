import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/clock.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/core/result.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/app_sheet.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/accounts/domain/account_balances.dart';
import 'package:pocket_flow/features/accounts/presentation/account_providers.dart';
import 'package:pocket_flow/features/plan/domain/planned_payment.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Opens the "Payment due" popup (`DuePopup.dc.html`) over the current screen.
Future<void> showDuePopup(BuildContext context, PlannedPayment payment) {
  return showDialog<void>(
    context: context,
    barrierColor: context.colors.scrim,
    builder: (_) => DuePopup(payment: payment),
  );
}

/// Bottom-aligned confirmation card for paying, adjusting, snoozing, or
/// skipping a due [PlannedPayment].
class DuePopup extends ConsumerStatefulWidget {
  const DuePopup({super.key, required this.payment, this.onClose});

  final PlannedPayment payment;
  final VoidCallback? onClose;

  @override
  ConsumerState<DuePopup> createState() => _DuePopupState();
}

class _DuePopupState extends ConsumerState<DuePopup> {
  late int _amountMinor = widget.payment.amountMinor;
  late String _accountId = widget.payment.accountId;
  late final TextEditingController _amountController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: _plainAmount(_amountMinor, widget.payment.currency),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  String _plainAmount(int minor, Currency c) {
    if (c.minorDigits == 0) return '$minor';
    final whole = minor ~/ c.factor;
    final frac = minor % c.factor;
    if (frac == 0) return '$whole';
    return '$whole.${frac.toString().padLeft(c.minorDigits, '0')}';
  }

  void _stepAmount(int deltaMajor) {
    final c = widget.payment.currency;
    final step = deltaMajor * c.factor;
    final minMinor = c.factor;
    final next = (_amountMinor + step).clamp(minMinor, 1000000000);
    setState(() {
      _amountMinor = next;
      _amountController.text = _plainAmount(next, c);
    });
  }

  int? _parsedAmountMinor() {
    final c = widget.payment.currency;
    final raw = fromBanglaDigits(_amountController.text)
        .replaceAll(c.symbol, '')
        .replaceAll(',', '')
        .trim();
    if (raw.isEmpty) return null;
    try {
      final parsed = Money.parse(raw, c);
      return parsed.isPositive ? parsed.minor : null;
    } on FormatException {
      return null;
    }
  }

  void _close() {
    if (widget.onClose != null) {
      widget.onClose!();
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _pickAccount(List<AccountWithBalance> accounts) async {
    final fmt = ref.read(amountFormatProvider);
    final chosen = await showAppSheet<String>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppLocalizations.of(ctx).payFrom,
              style: ctx.type.title.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            for (final item in accounts)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Pressable(
                  radius: 14,
                  onTap: () => Navigator.of(ctx).pop(item.account.id),
                  child: Container(
                    height: 52,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: item.account.id == _accountId
                          ? ctx.colors.accentSoft
                          : ctx.colors.card,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        AppIconView(
                          accountAppIcon(item.account),
                          size: AppIconSize.control,
                          color: ctx.colors.text,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            item.account.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ctx.type.section.copyWith(fontSize: 15),
                          ),
                        ),
                        Text(
                          fmt.format(item.balance),
                          style: ctx.type.section.copyWith(
                            fontSize: 14,
                            color: ctx.colors.text2,
                          ),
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
    if (chosen != null && mounted) {
      setState(() => _accountId = chosen);
    }
  }

  Future<void> _pay() async {
    if (_saving) return;
    final minor = _parsedAmountMinor() ?? _amountMinor;
    setState(() => _saving = true);
    final result = await ref.read(payPlannedPaymentProvider)(
      widget.payment,
      accountId: _accountId,
      amountMinor: minor,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (result is Ok) {
      _close();
    }
  }

  Future<void> _snoozeTo(DateTime target) async {
    if (_saving) return;
    setState(() => _saving = true);
    await ref.read(payPlannedPaymentProvider).snooze(widget.payment, target);
    if (!mounted) return;
    setState(() => _saving = false);
    _close();
  }

  Future<void> _pickSnoozeDate() async {
    final now = ref.read(clockProvider).now();
    final date = await showDatePicker(
      context: context,
      initialDate: widget.payment.dueDate.isAfter(now)
          ? widget.payment.dueDate
          : now,
      firstDate: now.startOfDay,
      lastDate: DateTime(now.year + 5),
    );
    if (date == null || !mounted) return;
    await _snoozeTo(
      DateTime(
        date.year,
        date.month,
        date.day,
        widget.payment.dueDate.hour,
        widget.payment.dueDate.minute,
      ),
    );
  }

  Future<void> _skip() async {
    if (_saving) return;
    setState(() => _saving = true);
    await ref.read(payPlannedPaymentProvider).skip(widget.payment);
    if (!mounted) return;
    setState(() => _saving = false);
    _close();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final fmt = ref.watch(amountFormatProvider);
    final now = ref.watch(clockProvider).now();
    final locale = Localizations.localeOf(context).toString();
    final accounts =
        (ref.watch(balancesProvider).value ?? const <AccountWithBalance>[])
            .where((b) => b.account.type.isSpendable && !b.account.archived)
            .toList();

    AccountWithBalance? payWith;
    for (final b in accounts) {
      if (b.account.id == _accountId) {
        payWith = b;
        break;
      }
    }
    payWith ??= accounts.isNotEmpty ? accounts.first : null;
    if (payWith != null && payWith.account.id != _accountId) {
      _accountId = payWith.account.id;
    }

    final overdueDays = now.startOfDay
        .difference(widget.payment.dueDate.startOfDay)
        .inDays;
    final timeStr = DateFormat('h:mm a', locale).format(widget.payment.dueDate);
    final statusLabel = widget.payment.isOverdue(now)
        ? (fmt.bangla
              ? toBanglaDigits(l10n.plannedDaysLate(overdueDays))
              : l10n.plannedDaysLate(overdueDays))
        : l10n.dueNowWithTime(fmt.bangla ? toBanglaDigits(timeStr) : timeStr);

    final tonightTen = DateTime(now.year, now.month, now.day, 22);
    final effectiveTonight = tonightTen.isAfter(now)
        ? tonightTen
        : DateTime(now.year, now.month, now.day + 1, 22);
    final tomorrow = DateTime(
      now.year,
      now.month,
      now.day + 1,
      widget.payment.dueDate.hour,
      widget.payment.dueDate.minute,
    );

    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            12,
            12,
            12,
            12 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Semantics(
            label: l10n.duePopupDialogLabel,
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            child: Material(
              color: c.paper,
              borderRadius: BorderRadius.circular(24),
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: c.expense,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: AppIconView(
                              AppIcon.bell,
                              size: 22,
                              color: c.onExpense,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                statusLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.type.label.copyWith(
                                  color: c.expense,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                widget.payment.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: context.type.section.copyWith(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        border: Border.symmetric(
                          horizontal: BorderSide(color: c.line),
                        ),
                      ),
                      child: Row(
                        children: [
                          Semantics(
                            button: true,
                            label: l10n.dueLess,
                            excludeSemantics: true,
                            child: Pressable(
                              radius: 12,
                              onTap: () => _stepAmount(-100),
                              child: Container(
                                width: 44,
                                height: 44,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: c.card,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '−',
                                  style: context.type.title.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  l10n.dueAmountTapHint,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.type.label.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                TextField(
                                  controller: _amountController,
                                  textAlign: TextAlign.center,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  onChanged: (_) {
                                    final parsed = _parsedAmountMinor();
                                    if (parsed != null) _amountMinor = parsed;
                                  },
                                  style: context.type.amountL.copyWith(
                                    fontSize: 32,
                                  ),
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                    prefixText:
                                        '${widget.payment.currency.symbol} ',
                                    prefixStyle: context.type.amountL.copyWith(
                                      fontSize: 28,
                                      color: c.text2,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Semantics(
                            button: true,
                            label: l10n.dueMore,
                            excludeSemantics: true,
                            child: Pressable(
                              radius: 12,
                              onTap: () => _stepAmount(100),
                              child: Container(
                                width: 44,
                                height: 44,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: c.card,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '+',
                                  style: context.type.title.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (payWith != null) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(
                            l10n.payFrom,
                            style: context.type.label.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: Semantics(
                                button: true,
                                label:
                                    '${l10n.payFrom} ${payWith.account.name}',
                                excludeSemantics: true,
                                child: Pressable(
                                  radius: 10,
                                  onTap: accounts.length > 1
                                      ? () => _pickAccount(accounts)
                                      : null,
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      minHeight: kMinTapTarget,
                                    ),
                                    child: Center(
                                      widthFactor: 1,
                                      child: Container(
                                        height: 36,
                                        padding: const EdgeInsets.only(
                                          left: 12,
                                          right: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          color: c.card,
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Flexible(
                                              child: Text(
                                                '${payWith.account.name}, ${fmt.format(payWith.balance)}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: context.type.label
                                                    .copyWith(
                                                      fontSize: 13,
                                                      color: c.text,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            AppIconView(
                                              AppIcon.chevronDown,
                                              size: 16,
                                              color: c.text,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 14),
                    Semantics(
                      button: true,
                      label: l10n.paidRecordIt,
                      excludeSemantics: true,
                      child: Pressable(
                        radius: 14,
                        effectColor: c.onPrimary,
                        onTap: _saving ? null : _pay,
                        child: Container(
                          height: 54,
                          decoration: BoxDecoration(
                            color: c.primary,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AppIconView(
                                AppIcon.check,
                                size: AppIconSize.control,
                                color: c.onPrimary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                l10n.paidRecordIt,
                                style: context.type.section.copyWith(
                                  color: c.onPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      l10n.remindMeLater,
                      style: context.type.label.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _SnoozeButton(
                            label: l10n.dueInOneHour,
                            onTap: () =>
                                _snoozeTo(now.add(const Duration(hours: 1))),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _SnoozeButton(
                            label: l10n.dueTonightTen,
                            onTap: () => _snoozeTo(effectiveTonight),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _SnoozeButton(
                            label: l10n.dueTomorrow,
                            onTap: () => _snoozeTo(tomorrow),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _SnoozeButton(
                            label: l10n.duePickDate,
                            onTap: _pickSnoozeDate,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 44,
                      child: TextButton(
                        onPressed: _saving ? null : _skip,
                        child: Text(
                          l10n.skipThisMonth,
                          style: context.type.label.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: c.text2,
                          ),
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

class _SnoozeButton extends StatelessWidget {
  const _SnoozeButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Pressable(
        radius: 12,
        onTap: onTap,
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: c.paper,
            border: Border.all(color: c.line),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: context.type.label.copyWith(
              color: c.text,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
