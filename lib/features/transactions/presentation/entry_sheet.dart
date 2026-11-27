import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/core/calculator.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/account_chip.dart';
import 'package:pocket_flow/design/widgets/app_sheet.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/accounts/presentation/account_providers.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/transactions/domain/amount_entry.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// What the keypad sheet hands back when the user taps Enter.
final class EntryResult {
  const EntryResult({
    required this.kind,
    required this.amountPlain,
    required this.accountId,
  });

  final TransactionKind kind;

  /// A plain decimal such as `1240.5`, ready for `Money.parse`.
  final String amountPlain;
  final String? accountId;
}

/// Shows the keypad sheet (the v2 "Entry" and "Calculator" artboards).
/// Returns null when the user closes it.
Future<EntryResult?> showEntrySheet(
  BuildContext context, {
  required TransactionKind kind,
  String initialAmount = '',
  String? accountId,
  ValueNotifier<double>? progress,
}) {
  return showAppSheet<EntryResult>(
    context: context,
    builder: (_) => EntrySheet(
      initialKind: kind,
      initialAmount: initialAmount,
      initialAccountId: accountId,
      progress: progress,
    ),
  );
}

class EntrySheet extends ConsumerStatefulWidget {
  const EntrySheet({
    super.key,
    required this.initialKind,
    this.initialAmount = '',
    this.initialAccountId,
    this.progress,
  });

  final TransactionKind initialKind;
  final String initialAmount;
  final String? initialAccountId;

  /// Receives 0..1 as the sheet slides in and out, so the screen behind can
  /// fade its blur in step with the sheet.
  final ValueNotifier<double>? progress;

  @override
  ConsumerState<EntrySheet> createState() => _EntrySheetState();
}

class _EntrySheetState extends ConsumerState<EntrySheet> {
  late TransactionKind _kind = widget.initialKind;
  late AmountEntry _amount = AmountEntry(widget.initialAmount);
  late String? _accountId = widget.initialAccountId;
  bool _calc = false;
  String _expr = '';
  bool _showError = false;
  Animation<double>? _routeAnimation;

  void _reportProgress() {
    widget.progress?.value = _routeAnimation?.value ?? 1;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_routeAnimation == null) {
      _routeAnimation = ModalRoute.of(context)?.animation
        ?..addListener(_reportProgress);
      _reportProgress();
    }
  }

  @override
  void dispose() {
    _routeAnimation?.removeListener(_reportProgress);
    super.dispose();
  }

  Color _kindColor(TransactionKind k) {
    final c = context.colors;
    return switch (k) {
      TransactionKind.expense => c.expense,
      TransactionKind.income => c.incomeText,
      TransactionKind.transfer => c.primaryText,
    };
  }

  void _enter() {
    final plain = _amount.plain;
    if (plain == null) {
      setState(() => _showError = true);
      return;
    }
    Navigator.of(
      context,
    ).pop(EntryResult(kind: _kind, amountPlain: plain, accountId: _accountId));
  }

  @override
  Widget build(BuildContext context) {
    final accounts = (ref.watch(accountsProvider).value ?? [])
        .where((a) => !a.archived)
        .toList();
    _accountId ??= accounts.isEmpty ? null : accounts.first.id;
    return SingleChildScrollView(
      child: _calc ? _buildCalc(context) : _buildKeypad(context, accounts),
    );
  }

  AmountFormat _alwaysMinor() {
    final fmt = ref.watch(amountFormatProvider);
    return AmountFormat(
      style: fmt.style,
      minor: MinorDisplay.always,
      bangla: fmt.bangla,
    );
  }

  Widget _buildKeypad(BuildContext context, List<Account> accounts) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final base = ref.watch(baseCurrencyProvider);
    final label = _alwaysMinor().format(
      Money.parse(_amount.plain ?? '0', base),
    );
    final kinds = [
      (TransactionKind.expense, l10n.kindExpense),
      (TransactionKind.income, l10n.kindIncome),
      (TransactionKind.transfer, l10n.kindTransfer),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: AppSpace.s20),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              for (final (k, text) in kinds)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: k == _kind,
                    label: text,
                    excludeSemantics: true,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _kind = k),
                      child: Container(
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: k == _kind ? c.paper : null,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          text,
                          style: context.type.section.copyWith(
                            fontSize: 14,
                            color: k == _kind ? _kindColor(k) : c.text2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.s16),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s20),
            children: [
              for (final a in accounts) ...[
                AccountChip(
                  label: a.name,
                  icon: accountAppIcon(a),
                  selected: _accountId == a.id,
                  outlined: true,
                  onTap: () => setState(() => _accountId = a.id),
                ),
                const SizedBox(width: AppSpace.s8),
              ],
              AccountChip(
                label: l10n.addAccount,
                icon: AppIcon.plus,
                selected: false,
                outlined: true,
                onTap: () => context.push('/accounts/new'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.s16),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: label,
                style: context.type.amountL.copyWith(fontSize: 44),
              ),
              TextSpan(
                text: ' ${base.code}',
                style: context.type.meta.copyWith(fontSize: 22),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
        if (_showError)
          Padding(
            padding: const EdgeInsets.only(top: AppSpace.s4),
            child: Text(
              l10n.errorInvalidAmount,
              style: context.type.meta.copyWith(color: c.expense),
            ),
          ),
        const SizedBox(height: AppSpace.s16),
        _Pad(
          columns: 3,
          size: 72,
          fontSize: 26,
          gapX: 28,
          gapY: 14,
          keys: const [
            '7',
            '8',
            '9',
            '4',
            '5',
            '6',
            '1',
            '2',
            '3',
            '.',
            '0',
            '⌫',
          ],
          label: (k) => switch (k) {
            '⌫' => l10n.entryDelete,
            '.' => l10n.entryDecimalPoint,
            _ => k,
          },
          color: (k) => k == '⌫' ? c.expense : c.text,
          onKey: (k) => setState(() {
            _amount = _amount.press(k);
            _showError = false;
          }),
        ),
        const SizedBox(height: AppSpace.s12),
        _ActionBar(
          leading: _RoundIconButton(
            icon: AppIcon.close,
            label: l10n.closeAction,
            onTap: () => Navigator.of(context).pop(),
          ),
          middle: _RoundIconButton(
            icon: AppIcon.calculator,
            label: l10n.entryOpenCalculator,
            onTap: () => setState(() {
              _calc = true;
              _expr = _amount.plain ?? '';
            }),
          ),
          primaryLabel: l10n.entryEnter,
          onPrimary: _enter,
        ),
      ],
    );
  }

  Widget _buildCalc(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final base = ref.watch(baseCurrencyProvider);
    final fmt = _alwaysMinor();
    final hundredths = Calculator.evaluateHundredths(_expr);
    String money(int h) => fmt.format(Money(h * base.factor ~/ 100, base));
    final resultLabel = hundredths == null
        ? (_expr.isEmpty ? '' : l10n.calcCheckSum)
        : '= ${money(hundredths)}';
    const ops = {'÷', '×', '−', '+', '='};
    void press(String k) {
      setState(() {
        switch (k) {
          case 'C':
            _expr = '';
          case '⌫':
            _expr = _expr.isEmpty ? '' : _expr.substring(0, _expr.length - 1);
          case '=':
            if (hundredths != null) {
              _expr = Calculator.hundredthsToPlain(hundredths);
            }
          default:
            _expr += k;
        }
      });
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.calcTitle, style: context.type.section),
              Text(
                resultLabel,
                style: context.type.section.copyWith(
                  fontSize: 15,
                  color: hundredths == null && _expr.isNotEmpty
                      ? c.expense
                      : c.text2,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          child: Text(
            _expr.isEmpty ? '0' : _expr,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.type.amountL.copyWith(fontSize: 36),
          ),
        ),
        _Pad(
          columns: 4,
          size: 66,
          fontSize: 24,
          gapX: 20,
          gapY: 12,
          keys: const [
            'C',
            '(',
            ')',
            '÷',
            '7',
            '8',
            '9',
            '×',
            '4',
            '5',
            '6',
            '−',
            '1',
            '2',
            '3',
            '+',
            '.',
            '0',
            '⌫',
            '=',
          ],
          label: (k) => switch (k) {
            'C' => l10n.calcClear,
            '(' => l10n.calcOpenBracket,
            ')' => l10n.calcCloseBracket,
            '÷' => l10n.calcDivide,
            '×' => l10n.calcMultiply,
            '−' => l10n.calcMinus,
            '+' => l10n.calcPlus,
            '=' => l10n.calcEquals,
            '⌫' => l10n.entryDelete,
            '.' => l10n.entryDecimalPoint,
            _ => k,
          },
          color: (k) => (k == 'C' || k == '⌫')
              ? c.expense
              : (ops.contains(k) ? c.primaryText : c.text),
          fill: (k) => k == '=' ? c.card : c.paper,
          onKey: press,
        ),
        const SizedBox(height: AppSpace.s12),
        _ActionBar(
          leading: _RoundIconButton(
            icon: AppIcon.back,
            label: l10n.calcBack,
            onTap: () => setState(() => _calc = false),
          ),
          primaryLabel: hundredths == null
              ? l10n.calcSet
              : l10n.calcSetAmount(money(hundredths)),
          onPrimary: hundredths == null
              ? null
              : () => setState(() {
                  _amount = AmountEntry(
                    Calculator.hundredthsToPlain(hundredths),
                  );
                  _calc = false;
                  _showError = false;
                }),
        ),
      ],
    );
  }
}

class _Pad extends StatelessWidget {
  const _Pad({
    required this.columns,
    required this.size,
    required this.fontSize,
    required this.gapX,
    required this.gapY,
    required this.keys,
    required this.label,
    required this.color,
    required this.onKey,
    this.fill,
  });

  final int columns;
  final double size;
  final double fontSize;
  final double gapX;
  final double gapY;
  final List<String> keys;
  final String Function(String key) label;
  final Color Function(String key) color;
  final Color Function(String key)? fill;
  final ValueChanged<String> onKey;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final rows = (keys.length / columns).ceil();
    Widget key(String k) => Semantics(
      button: true,
      label: label(k),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onKey(k),
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fill?.call(k) ?? c.paper,
            shape: BoxShape.circle,
            border: Border.all(color: c.line, width: 1.5),
          ),
          child: Text(
            k,
            style: context.type.section.copyWith(
              fontSize: fontSize,
              color: color(k),
            ),
          ),
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var r = 0; r < rows; r++) ...[
          if (r > 0) SizedBox(height: gapY),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < columns; i++) ...[
                if (i > 0) SizedBox(width: gapX),
                key(keys[r * columns + i]),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final AppIcon icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: c.paper,
            shape: BoxShape.circle,
            border: Border.all(color: c.line, width: 1.5),
          ),
          child: Center(
            child: AppIconView(icon, size: AppIconSize.control, color: c.text),
          ),
        ),
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.leading,
    this.middle,
    required this.primaryLabel,
    required this.onPrimary,
  });

  final Widget leading;
  final Widget? middle;
  final String primaryLabel;
  final VoidCallback? onPrimary;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = onPrimary != null;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: Row(
        children: [
          leading,
          const Spacer(),
          if (middle != null) ...[middle!, const SizedBox(width: 12)],
          Semantics(
            button: true,
            enabled: enabled,
            label: primaryLabel,
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onPrimary,
              child: Opacity(
                opacity: enabled ? 1 : 0.5,
                child: Container(
                  height: 52,
                  padding: const EdgeInsets.symmetric(horizontal: 26),
                  decoration: BoxDecoration(
                    color: c.primary,
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppIconView(
                        AppIcon.check,
                        size: AppIconSize.control,
                        color: c.onPrimary,
                        strokeWidth: 2.6,
                      ),
                      const SizedBox(width: AppSpace.s8),
                      Text(
                        primaryLabel,
                        style: context.type.section.copyWith(
                          color: c.onPrimary,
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
    );
  }
}
