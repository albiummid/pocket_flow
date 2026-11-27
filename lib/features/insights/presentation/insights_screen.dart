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
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/insights/presentation/insights_providers.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Monthly insights screen (`/insights`), matching `Insights.dc.html`.
class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final fmt = ref.watch(amountFormatProvider);
    final bangla = fmt.bangla;
    final base = ref.watch(baseCurrencyProvider);
    final now = ref.watch(clockProvider).now();
    final locale = Localizations.localeOf(context).toString();
    final report = ref.watch(monthlyInsightsProvider);

    final monthName = DateFormat.MMMM(locale).format(now);
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final dows = [
      for (var i = 0; i < 7; i++)
        DateFormat.E(locale)
            .format(DateTime(2026, 11, 1 + i))
            .characters
            .take(2)
            .toString(),
    ];

    Color shadeFor(int level) => switch (level) {
      1 => c.primary.withValues(alpha: 0.25),
      2 => c.primary.withValues(alpha: 0.48),
      3 => c.primary.withValues(alpha: 0.74),
      4 => c.primary,
      _ => c.card,
    };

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
                    child: Text(
                      l10n.insightsTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.type.title.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    monthName,
                    style: context.type.meta.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 84,
                          height: 84,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CustomPaint(
                                size: const Size(84, 84),
                                painter: _ScoreRingPainter(
                                  progress: report.healthScore / 100.0,
                                  trackColor: c.raised,
                                  fillColor: c.primaryText,
                                ),
                              ),
                              Text(
                                bangla
                                    ? toBanglaDigits('${report.healthScore}')
                                    : '${report.healthScore}',
                                style: context.type.title.copyWith(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.insightsHealthScore,
                                style: context.type.section,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.insightsHealthSummary,
                                style: context.type.label.copyWith(
                                  height: 1.4,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          l10n.insightsSpendingByDay,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.type.section.copyWith(fontSize: 15),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          l10n.insightsDarkerMore,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.type.label,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 7,
                    mainAxisSpacing: 4,
                    crossAxisSpacing: 4,
                    childAspectRatio: 1.25,
                    children: [
                      for (final w in dows)
                        Center(
                          child: Text(
                            w,
                            style: context.type.label.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      for (var d = 1; d <= 35; d++)
                        if (d > daysInMonth)
                          const SizedBox.shrink()
                        else
                          Container(
                            decoration: BoxDecoration(
                              color: d > now.day
                                  ? Colors.transparent
                                  : shadeFor(report.dailyLevel[d] ?? 0),
                              borderRadius: BorderRadius.circular(8),
                              border: d == now.day
                                  ? Border.all(color: c.text, width: 2)
                                  : (d > now.day
                                        ? Border.all(color: c.line)
                                        : null),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              bangla ? toBanglaDigits('$d') : '$d',
                              style: context.type.tag.copyWith(
                                fontWeight: FontWeight.w700,
                                color:
                                    d <= now.day &&
                                        (report.dailyLevel[d] ?? 0) >= 3
                                    ? c.onPrimary
                                    : (d <= now.day &&
                                              (report.dailyLevel[d] ?? 0) >= 1
                                          ? c.text
                                          : c.text2),
                              ),
                            ),
                          ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.insightsWhereItWent,
                    style: context.type.section.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  if (report.topCategories.isEmpty)
                    Text(l10n.insightsNoSpend, style: context.type.meta)
                  else
                    for (final item in report.topCategories)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 92,
                              child: Text(
                                item.name(bangla: bangla),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.type.meta.copyWith(
                                  color: c.text,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Container(
                                height: 12,
                                decoration: BoxDecoration(
                                  color: c.card,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: FractionallySizedBox(
                                  alignment: AlignmentDirectional.centerStart,
                                  widthFactor: item.ratioOfTop.clamp(0.05, 1.0),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: categoryTone(item.colorKey).tone,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 78,
                              child: Text(
                                fmt.format(Money(item.spentMinor, base)),
                                textAlign: TextAlign.right,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.type.meta.copyWith(
                                  color: c.text,
                                  fontWeight: FontWeight.w700,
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
        ),
      ),
    );
  }
}

class _ScoreRingPainter extends CustomPainter {
  const _ScoreRingPainter({
    required this.progress,
    required this.trackColor,
    required this.fillColor,
  });

  final double progress;
  final Color trackColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - 9) / 2;
    final track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9;
    final fill = Paint()
      ..color = fillColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, track);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      fill,
    );
  }

  @override
  bool shouldRepaint(_ScoreRingPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      trackColor != oldDelegate.trackColor ||
      fillColor != oldDelegate.fillColor;
}
