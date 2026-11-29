import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';

/// Builds the app theme from tokens. [accent] comes from Customize.
ThemeData buildAppTheme({
  required Brightness brightness,
  bool pureBlack = false,
  Color? accent,
  TargetPlatform? platform,
}) {
  var colors = brightness == Brightness.dark
      ? (pureBlack ? AppColors.darkPureBlack : AppColors.dark)
      : AppColors.light;
  if (accent != null) colors = colors.withAccent(accent);
  final type = AppType.from(colors);

  final scheme = ColorScheme(
    brightness: brightness,
    primary: colors.primary,
    onPrimary: colors.onPrimary,
    secondary: colors.primary,
    onSecondary: colors.onPrimary,
    error: colors.expense,
    onError: colors.onPrimary,
    surface: colors.paper,
    onSurface: colors.text,
  );

  return ThemeData(
    useMaterial3: true,
    platform: platform,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: colors.paper,
    canvasColor: colors.paper,
    dividerColor: colors.line,
    fontFamily: 'Inter',
    fontFamilyFallback: const ['Noto Sans Bengali'],
    textTheme: TextTheme(
      titleLarge: type.title,
      titleMedium: type.section,
      bodyLarge: type.body,
      bodyMedium: type.body,
      bodySmall: type.meta,
      labelMedium: type.label,
      labelSmall: type.tag,
    ),
    splashFactory: NoSplash.splashFactory,
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: colors.primary,
      linearTrackColor: colors.well,
    ),
    extensions: [colors, type],
  );
}
