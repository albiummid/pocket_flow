import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/design/tokens.dart';

/// One type scale. Below 20 px weights stay between 400 and 700; tags (11)
/// are the smallest text in the app.
@immutable
class AppType extends ThemeExtension<AppType> {
  const AppType({
    required this.title,
    required this.section,
    required this.body,
    required this.meta,
    required this.label,
    required this.tag,
    required this.amountL,
    required this.amountM,
  });

  factory AppType.from(AppColors c) {
    TextStyle s(
      double size,
      FontWeight w,
      Color color, {
      bool tabular = false,
    }) => TextStyle(
      fontFamily: 'Inter',
      fontFamilyFallback: const ['Noto Sans Bengali'],
      fontSize: size,
      fontWeight: w,
      color: color,
      height: 1.25,
      fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
    );
    return AppType(
      title: s(22, FontWeight.w600, c.text),
      section: s(16, FontWeight.w700, c.text),
      body: s(16, FontWeight.w400, c.text),
      meta: s(13, FontWeight.w500, c.text2),
      label: s(12, FontWeight.w600, c.text2),
      tag: s(11, FontWeight.w500, c.text2),
      amountL: s(36, FontWeight.w800, c.text, tabular: true),
      amountM: s(22, FontWeight.w800, c.text, tabular: true),
    );
  }

  final TextStyle title;
  final TextStyle section;
  final TextStyle body;
  final TextStyle meta;
  final TextStyle label;
  final TextStyle tag;
  final TextStyle amountL;
  final TextStyle amountM;

  @override
  AppType copyWith({
    TextStyle? title,
    TextStyle? section,
    TextStyle? body,
    TextStyle? meta,
    TextStyle? label,
    TextStyle? tag,
    TextStyle? amountL,
    TextStyle? amountM,
  }) => AppType(
    title: title ?? this.title,
    section: section ?? this.section,
    body: body ?? this.body,
    meta: meta ?? this.meta,
    label: label ?? this.label,
    tag: tag ?? this.tag,
    amountL: amountL ?? this.amountL,
    amountM: amountM ?? this.amountM,
  );

  @override
  AppType lerp(ThemeExtension<AppType>? other, double t) {
    if (other is! AppType) return this;
    TextStyle l(TextStyle a, TextStyle b) => TextStyle.lerp(a, b, t)!;
    return AppType(
      title: l(title, other.title),
      section: l(section, other.section),
      body: l(body, other.body),
      meta: l(meta, other.meta),
      label: l(label, other.label),
      tag: l(tag, other.tag),
      amountL: l(amountL, other.amountL),
      amountM: l(amountM, other.amountM),
    );
  }
}

extension AppTypeContext on BuildContext {
  AppType get type => Theme.of(this).extension<AppType>()!;
}
