import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/speed_entry/domain/notepad_parser.dart';
import 'package:pocket_flow/features/speed_entry/presentation/note_save_sheet.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Quick-expense notepad screen (`/notepad`), matching `Notepad.dc.html`.
class NotepadScreen extends ConsumerStatefulWidget {
  const NotepadScreen({super.key});

  @override
  ConsumerState<NotepadScreen> createState() => _NotepadScreenState();
}

class _NotepadScreenState extends ConsumerState<NotepadScreen> {
  final _titleController = TextEditingController();
  final _textController = TextEditingController();
  bool _titleInitialized = false;

  static const double _lineHeight = 36.0;
  static const double _topPad = 6.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_titleInitialized) {
      _titleController.text = AppLocalizations.of(context).notepadDefaultTitle;
      _titleInitialized = true;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _textController.dispose();
    super.dispose();
  }

  Future<void> _openSaveSheet(NotepadResult result, Currency currency) async {
    final l10n = AppLocalizations.of(context);
    final title = _titleController.text.trim().isEmpty
        ? l10n.notepadDefaultTitle
        : _titleController.text.trim();
    final saved = await showNoteSaveSheet(
      context,
      title: title,
      items: [
        for (final item in result.items)
          NoteSaveLineItem(
            label: item.title.isEmpty ? title : item.title,
            amountMinor: item.amount.minor,
          ),
      ],
      totalMinor: result.total.minor,
      currency: currency,
      source: TransactionSource.notepad,
      note: result.note,
    );
    if (saved == true && mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final base = ref.watch(baseCurrencyProvider);
    final fmt = ref.watch(amountFormatProvider);
    final lineFmt = AmountFormat(
      style: fmt.style,
      minor: MinorDisplay.whenNeeded,
      bangla: fmt.bangla,
      symbol: false,
    );
    final now = ref.watch(clockProvider).now();
    final locale = Localizations.localeOf(context).toString();
    final dateStr = DateFormat('EEEE, d MMMM', locale).format(now);
    final dateLabel = fmt.bangla ? toBanglaDigits(dateStr) : dateStr;

    final parser = NotepadParser(currency: base);
    final result = parser.parse(_textController.text);
    final rawLines = _textController.text.split('\n');

    final lineLabels = <(String label, Color color)>[
      for (final line in rawLines)
        if (line.trim().isEmpty)
          ('', c.text2)
        else
          () {
            final parsedLine = parser.parse(line);
            if (parsedLine.items.isNotEmpty) {
              return (lineFmt.format(parsedLine.items.first.amount), c.text);
            }
            return (l10n.notepadNoPrice, c.expense);
          }(),
    ];

    final canSave = result.items.isNotEmpty && result.total.isPositive;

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
                        child: _ModeTabSwitch(
                          selectedIndex: 0,
                          noteLabel: l10n.notepadTabNote,
                          buyingListLabel: l10n.notepadTabBuyingList,
                          onSelectBuyingList: () =>
                              context.pushReplacement('/buying-list'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    dateLabel,
                    style: context.type.label.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  TextField(
                    controller: _titleController,
                    style: context.type.title.copyWith(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                      hintText: l10n.notepadTitleLabel,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: c.line)),
                ),
                child: LayoutBuilder(
                  builder: (context, box) {
                    final minH = box.maxHeight;
                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: minH),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _NotebookRuledPainter(
                                  lineColor: c.line,
                                  marginColor: c.expense.withValues(
                                    alpha: 0.45,
                                  ),
                                  lineHeight: _lineHeight,
                                  topOffset: _topPad,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                20,
                                _topPad,
                                112,
                                _topPad,
                              ),
                              child: TextField(
                                controller: _textController,
                                maxLines: null,
                                keyboardType: TextInputType.multiline,
                                style: context.type.body.copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  height: _lineHeight / 16,
                                ),
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.zero,
                                  hintText: l10n.notepadItemsLabel,
                                  hintStyle: context.type.body.copyWith(
                                    fontSize: 16,
                                    color: c.text2.withValues(alpha: 0.5),
                                    height: _lineHeight / 16,
                                  ),
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                            Positioned(
                              right: 16,
                              top: _topPad,
                              width: 76,
                              child: IgnorePointer(
                                child: ExcludeSemantics(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      for (final (label, color) in lineLabels)
                                        SizedBox(
                                          height: _lineHeight,
                                          child: Align(
                                            alignment: Alignment.centerRight,
                                            child: Text(
                                              label,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: context.type.section
                                                  .copyWith(
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w700,
                                                    color: color,
                                                  ),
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
                      ),
                    );
                  },
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: c.line)),
              ),
              child: Text(
                l10n.notepadHint,
                style: context.type.label.copyWith(fontWeight: FontWeight.w600),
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
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.notepadItemTotalCount(result.items.length),
                          style: context.type.label.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          fmt.format(result.total),
                          style: context.type.amountM.copyWith(
                            fontSize: 26,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Semantics(
                    button: true,
                    enabled: canSave,
                    label: l10n.notepadSaveAsExpense,
                    excludeSemantics: true,
                    child: Pressable(
                      radius: 14,
                      effectColor: c.onPrimary,
                      onTap: canSave
                          ? () => _openSaveSheet(result, base)
                          : null,
                      child: Opacity(
                        opacity: canSave ? 1 : 0.5,
                        child: Container(
                          height: 52,
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          decoration: BoxDecoration(
                            color: c.primary,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            l10n.notepadSaveAsExpense,
                            style: context.type.section.copyWith(
                              fontSize: 15,
                              color: c.onPrimary,
                            ),
                          ),
                        ),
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

class _ModeTabSwitch extends StatelessWidget {
  const _ModeTabSwitch({
    required this.selectedIndex,
    required this.noteLabel,
    required this.buyingListLabel,
    this.onSelectBuyingList,
  });

  final int selectedIndex;
  final String noteLabel;
  final String buyingListLabel;
  final VoidCallback? onSelectBuyingList;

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
              selected: selectedIndex == 0,
              label: noteLabel,
              excludeSemantics: true,
              child: Pressable(
                radius: 9,
                onTap: null,
                child: Container(
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selectedIndex == 0 ? c.paper : null,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    noteLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.type.meta.copyWith(
                      fontWeight: selectedIndex == 0
                          ? FontWeight.w700
                          : FontWeight.w600,
                      color: selectedIndex == 0 ? c.text : c.text2,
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
              selected: selectedIndex == 1,
              label: buyingListLabel,
              excludeSemantics: true,
              child: Pressable(
                radius: 9,
                onTap: selectedIndex == 1 ? null : onSelectBuyingList,
                child: Container(
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selectedIndex == 1 ? c.paper : null,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    buyingListLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.type.meta.copyWith(
                      fontWeight: selectedIndex == 1
                          ? FontWeight.w700
                          : FontWeight.w600,
                      color: selectedIndex == 1 ? c.text : c.text2,
                    ),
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

class _NotebookRuledPainter extends CustomPainter {
  const _NotebookRuledPainter({
    required this.lineColor,
    required this.marginColor,
    required this.lineHeight,
    required this.topOffset,
  });

  final Color lineColor;
  final Color marginColor;
  final double lineHeight;
  final double topOffset;

  @override
  void paint(Canvas canvas, Size size) {
    final hPaint = Paint()
      ..color = lineColor
      ..strokeWidth = 1;
    for (var y = topOffset + lineHeight; y <= size.height; y += lineHeight) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), hPaint);
    }

    final vPaint = Paint()
      ..color = marginColor
      ..strokeWidth = 1;
    final x1 = size.width - 100;
    final x2 = size.width - 96;
    if (x1 > 0) {
      canvas.drawLine(Offset(x1, 0), Offset(x1, size.height), vPaint);
    }
    if (x2 > 0) {
      canvas.drawLine(Offset(x2, 0), Offset(x2, size.height), vPaint);
    }
  }

  @override
  bool shouldRepaint(_NotebookRuledPainter oldDelegate) =>
      lineColor != oldDelegate.lineColor ||
      marginColor != oldDelegate.marginColor ||
      lineHeight != oldDelegate.lineHeight ||
      topOffset != oldDelegate.topOffset;
}
