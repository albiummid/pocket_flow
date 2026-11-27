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
import 'package:pocket_flow/design/widgets/amount_text.dart';
import 'package:pocket_flow/design/widgets/app_sheet.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/design/widgets/segmented_switch.dart';
import 'package:pocket_flow/features/loans/domain/loan.dart';
import 'package:pocket_flow/features/loans/presentation/loan_providers.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Loans / lending screen (`/loans`) matching `Lending.dc.html`.
class LoansScreen extends ConsumerWidget {
  const LoansScreen({super.key});

  static const _toneKeys = ['blue', 'amber', 'violet', 'mint', 'pink'];

  CategoryTone _cardTone(Loan loan, int index) {
    final key = _toneKeys[index % _toneKeys.length];
    return categoryTone(key);
  }

  Future<void> _openAddLoanSheet(BuildContext context, WidgetRef ref) {
    return showAppSheet<void>(
      context: context,
      builder: (_) => const _AddLoanSheet(),
    );
  }

  Future<void> _openRecordPaymentDialog(
    BuildContext context,
    WidgetRef ref,
    Loan loan,
  ) async {
    final l10n = AppLocalizations.of(context);
    final actionLabel = loan.direction == LoanDirection.lent
        ? l10n.loanRecordPayment
        : l10n.loanPayBack;

    final amountMinor = await showAppDialog<int>(
      context: context,
      builder: (_) => _RecordPaymentDialog(
        title: '$actionLabel — ${loan.personName}',
        currency: loan.currency,
      ),
    );
    if (amountMinor == null) return;
    await ref.read(loanRepositoryProvider).recordPayment(loan.id, amountMinor);
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Loan loan,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppDialog<bool>(
      context: context,
      builder: (ctx) {
        final c = ctx.colors;
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.deleteLoanTitle,
                style: ctx.type.title.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpace.s8),
              Text(l10n.deleteLoanBody, style: ctx.type.meta),
              const SizedBox(height: AppSpace.s20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(false),
                    child: Text(l10n.cancelAction),
                  ),
                  const SizedBox(width: AppSpace.s8),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: c.expense,
                      foregroundColor: c.onExpense,
                    ),
                    onPressed: () => Navigator.of(ctx).pop(true),
                    child: Text(l10n.deleteAction),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
    if (confirmed == true) {
      await ref.read(loanRepositoryProvider).delete(loan.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final fmt = ref.watch(amountFormatProvider);
    final summary = ref.watch(loansSummaryProvider);
    final loansAsync = ref.watch(loansProvider);
    final now = ref.watch(clockProvider).now();
    final locale = Localizations.localeOf(context).toString();

    return Scaffold(
      backgroundColor: c.paper,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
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
                    l10n.loansLabel,
                    style: context.type.title.copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Semantics(
                  button: true,
                  label: l10n.newLoan,
                  excludeSemantics: true,
                  child: Pressable(
                    radius: 20,
                    effectColor: c.onPrimary,
                    onTap: () => _openAddLoanSheet(context, ref),
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: c.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        l10n.newLoan,
                        style: context.type.section.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: c.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    title: l10n.peopleOweYou,
                    amount: summary.lentRemaining,
                    countLabel: l10n.peopleCount(summary.lentCount),
                    background: c.mint,
                    foreground: c.onMint,
                    fmt: fmt,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SummaryCard(
                    title: l10n.youOwe,
                    amount: summary.borrowedRemaining,
                    countLabel: l10n.peopleCount(summary.borrowedCount),
                    background: c.ink,
                    foreground: c.onInk,
                    fmt: fmt,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            loansAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Text('$e'),
              data: (loans) {
                if (loans.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text(l10n.noLoansYet, style: context.type.meta),
                    ),
                  );
                }
                return Column(
                  children: [
                    for (var i = 0; i < loans.length; i++) ...[
                      _LoanCard(
                        loan: loans[i],
                        tone: _cardTone(loans[i], i),
                        now: now,
                        locale: locale,
                        fmt: fmt,
                        onRecordPayment: () =>
                            _openRecordPaymentDialog(context, ref, loans[i]),
                        onDelete: () => _confirmDelete(context, ref, loans[i]),
                      ),
                      const SizedBox(height: 14),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.amount,
    required this.countLabel,
    required this.background,
    required this.foreground,
    required this.fmt,
  });

  final String title;
  final Money amount;
  final String countLabel;
  final Color background;
  final Color foreground;
  final AmountFormat fmt;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.type.section.copyWith(
              fontSize: 13,
              color: foreground,
            ),
          ),
          const SizedBox(height: 4),
          AmountText(
            money: amount,
            format: fmt,
            style: context.type.amountM.copyWith(color: foreground),
          ),
          const SizedBox(height: 4),
          Text(
            fmt.bangla ? toBanglaDigits(countLabel) : countLabel,
            style: context.type.label.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoanCard extends StatelessWidget {
  const _LoanCard({
    required this.loan,
    required this.tone,
    required this.now,
    required this.locale,
    required this.fmt,
    required this.onRecordPayment,
    required this.onDelete,
  });

  final Loan loan;
  final CategoryTone tone;
  final DateTime now;
  final String locale;
  final AmountFormat fmt;
  final VoidCallback onRecordPayment;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final initial = loan.personName.trim().isEmpty
        ? '?'
        : loan.personName.trim().substring(0, 1).toUpperCase();

    final today = now.startOfDay;
    final due = loan.dueDate?.startOfDay;
    final overdueDays = due != null && due.isBefore(today) && !loan.isSettled
        ? today.difference(due).inDays
        : 0;

    final String tagText;
    final Color tagBg;
    final Color tagFg;
    if (loan.isSettled) {
      tagText = l10n.loanSettled;
      tagBg = tone.onTone.withValues(alpha: 0.16);
      tagFg = tone.onTone;
    } else if (overdueDays > 0) {
      final raw = l10n.loanOverdueDays(overdueDays);
      tagText = fmt.bangla ? toBanglaDigits(raw) : raw;
      tagBg = c.expense;
      tagFg = c.onExpense;
    } else if (due != null) {
      final formatted = DateFormat('d MMM', locale).format(due);
      final raw = l10n.loanDueDate(formatted);
      tagText = fmt.bangla ? toBanglaDigits(raw) : raw;
      tagBg = tone.onTone.withValues(alpha: 0.16);
      tagFg = tone.onTone;
    } else if (loan.direction == LoanDirection.borrowed) {
      tagText = l10n.loanYouBorrowed;
      tagBg = tone.onTone.withValues(alpha: 0.18);
      tagFg = tone.onTone;
    } else {
      tagText = l10n.loanNoDueDate;
      tagBg = tone.onTone.withValues(alpha: 0.16);
      tagFg = tone.onTone;
    }

    final pctRatio = loan.principalMinor <= 0
        ? 0.0
        : (loan.paidMinor / loan.principalMinor).clamp(0.0, 1.0);

    final progressText = loan.isSettled
        ? l10n.loanSettled
        : (loan.paidMinor == 0
              ? l10n.loanNothingPaid
              : (loan.direction == LoanDirection.lent
                    ? l10n.loanPaidBackProgress(
                        fmt.format(loan.paid),
                        fmt.format(loan.principal),
                      )
                    : l10n.loanRepaidProgress(
                        fmt.format(loan.paid),
                        fmt.format(loan.principal),
                      )));

    final actionLabel = loan.direction == LoanDirection.lent
        ? l10n.loanRecordPayment
        : l10n.loanPayBack;

    final bg = loan.isSettled ? c.card : tone.tone;
    final fg = loan.isSettled ? c.text : tone.onTone;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: fg.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  initial,
                  style: context.type.section.copyWith(fontSize: 14, color: fg),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  loan.personName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.type.section.copyWith(color: fg),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                height: 26,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tagBg,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Text(
                  tagText,
                  style: context.type.label.copyWith(
                    color: tagFg,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: AmountText(
                  money: loan.remaining,
                  format: fmt,
                  style: context.type.amountM.copyWith(fontSize: 26, color: fg),
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  loan.direction == LoanDirection.lent
                      ? l10n.loanOwesYou
                      : l10n.loanYouOwe,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.type.label.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Stack(
              children: [
                Container(
                  height: 8,
                  width: double.infinity,
                  color: fg.withValues(alpha: 0.18),
                ),
                FractionallySizedBox(
                  widthFactor: pctRatio,
                  child: Container(height: 8, color: fg),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  progressText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.type.label.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (!loan.isSettled)
                Semantics(
                  button: true,
                  label: actionLabel,
                  excludeSemantics: true,
                  child: Pressable(
                    radius: 17,
                    effectColor: fg,
                    onTap: onRecordPayment,
                    child: Container(
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: fg.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        actionLabel,
                        style: context.type.label.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(width: 4),
              Semantics(
                button: true,
                label: l10n.deleteAction,
                excludeSemantics: true,
                child: Pressable(
                  circle: true,
                  effectColor: fg,
                  onTap: onDelete,
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Center(
                      child: AppIconView(
                        AppIcon.trash,
                        size: AppIconSize.tile,
                        color: fg,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddLoanSheet extends ConsumerStatefulWidget {
  const _AddLoanSheet();

  @override
  ConsumerState<_AddLoanSheet> createState() => _AddLoanSheetState();
}

class _AddLoanSheetState extends ConsumerState<_AddLoanSheet> {
  final _person = TextEditingController();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  LoanDirection _direction = LoanDirection.lent;
  DateTime? _dueDate;
  String? _error;

  @override
  void dispose() {
    _person.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final now = ref.read(clockProvider).now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null && mounted) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final base = ref.read(baseCurrencyProvider);
    final name = _person.text.trim();
    if (name.isEmpty) {
      setState(() => _error = l10n.errorMissingName);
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

    final loan = Loan(
      id: ref.read(newIdProvider)(),
      personName: name,
      direction: _direction,
      principalMinor: parsed.minor,
      currencyCode: base.code,
      dueDate: _dueDate,
      note: _note.text.trim(),
      createdAt: ref.read(clockProvider).now(),
    );
    await ref.read(loanRepositoryProvider).upsert(loan);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final base = ref.watch(baseCurrencyProvider);
    final locale = Localizations.localeOf(context).toString();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.newLoan,
            style: context.type.title.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpace.s12),
          SegmentedSwitch(
            labels: [l10n.loanDirectionLent, l10n.loanDirectionBorrowed],
            selected: _direction == LoanDirection.lent ? 0 : 1,
            onChanged: (i) => setState(
              () => _direction = i == 0
                  ? LoanDirection.lent
                  : LoanDirection.borrowed,
            ),
          ),
          const SizedBox(height: AppSpace.s12),
          TextField(
            controller: _person,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l10n.loanPersonName),
          ),
          const SizedBox(height: AppSpace.s12),
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: context.type.amountM,
            decoration: InputDecoration(
              labelText: l10n.fieldAmount,
              prefixText: '${base.symbol} ',
            ),
          ),
          const SizedBox(height: AppSpace.s12),
          Row(
            children: [
              Expanded(
                child: Pressable(
                  radius: 12,
                  onTap: _pickDueDate,
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        AppIconView(AppIcon.calendar, size: 16, color: c.text),
                        const SizedBox(width: AppSpace.s8),
                        Expanded(
                          child: Text(
                            _dueDate == null
                                ? l10n.loanDueDateOptional
                                : l10n.loanDueDate(
                                    DateFormat(
                                      'd MMM y',
                                      locale,
                                    ).format(_dueDate!),
                                  ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.type.meta.copyWith(color: c.text),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (_dueDate != null) ...[
                const SizedBox(width: AppSpace.s8),
                Pressable(
                  circle: true,
                  onTap: () => setState(() => _dueDate = null),
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Center(
                      child: AppIconView(
                        AppIcon.close,
                        size: 18,
                        color: c.text,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpace.s12),
          TextField(
            controller: _note,
            decoration: InputDecoration(labelText: l10n.loanNoteOptional),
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

class _RecordPaymentDialog extends StatefulWidget {
  const _RecordPaymentDialog({required this.title, required this.currency});

  final String title;
  final Currency currency;

  @override
  State<_RecordPaymentDialog> createState() => _RecordPaymentDialogState();
}

class _RecordPaymentDialogState extends State<_RecordPaymentDialog> {
  final _controller = TextEditingController();
  bool _showError = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.title,
            style: context.type.title.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpace.s12),
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: context.type.amountM,
            decoration: InputDecoration(
              labelText: l10n.loanPaymentAmount,
              prefixText: '${widget.currency.symbol} ',
            ),
          ),
          if (_showError) ...[
            const SizedBox(height: AppSpace.s8),
            Text(
              l10n.errorInvalidAmount,
              style: context.type.meta.copyWith(color: c.expense),
            ),
          ],
          const SizedBox(height: AppSpace.s20),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.cancelAction),
              ),
              const SizedBox(width: AppSpace.s8),
              FilledButton(
                onPressed: () {
                  final raw = fromBanglaDigits(_controller.text)
                      .replaceAll(',', '')
                      .trim();
                  Money? parsed;
                  try {
                    parsed = raw.isEmpty
                        ? null
                        : Money.parse(raw, widget.currency);
                  } on FormatException {
                    parsed = null;
                  }
                  if (parsed == null || !parsed.isPositive) {
                    setState(() => _showError = true);
                    return;
                  }
                  Navigator.of(context).pop(parsed.minor);
                },
                child: Text(l10n.save),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
