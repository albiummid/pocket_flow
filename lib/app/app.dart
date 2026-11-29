import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/router.dart';
import 'package:pocket_flow/design/theme.dart';
import 'package:pocket_flow/features/settings/domain/app_settings.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/update/domain/update_decision.dart';
import 'package:pocket_flow/features/update/domain/version_manifest.dart';
import 'package:pocket_flow/features/update/presentation/update_providers.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Lets the app show a message from outside the widget tree (for example a
/// failed settings save).
final _messengerKey = GlobalKey<ScaffoldMessengerState>();

class PocketFlowApp extends ConsumerStatefulWidget {
  const PocketFlowApp({super.key});

  @override
  ConsumerState<PocketFlowApp> createState() => _PocketFlowAppState();
}

class _PocketFlowAppState extends ConsumerState<PocketFlowApp> {
  bool _checkedUpdate = false;

  Future<void> _maybeShowUpdate(
    VersionManifest manifest,
    GoRouter router,
  ) async {
    final current = await ref.read(installedAppVersionProvider.future);
    if (!mounted) return;
    final decision = decideUpdate(current: current, manifest: manifest);
    if (decision.state == UpdateState.upToDate) return;
    final navContext = router.routerDelegate.navigatorKey.currentContext;
    if (navContext == null || !navContext.mounted) return;
    await showUpdateSheet(navContext, manifest: manifest, decision: decision);
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    ref.watch(installedAppVersionProvider);
    ref.listen(latestReleaseProvider, (_, next) {
      if (_checkedUpdate) return;
      final manifest = next.value;
      if (manifest == null) return;
      _checkedUpdate = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _maybeShowUpdate(manifest, router).ignore();
      });
    });

    ref.listen(settingsSaveFailuresProvider, (_, _) {
      final ctx = _messengerKey.currentContext;
      final messenger = _messengerKey.currentState;
      if (ctx == null || messenger == null) return;
      messenger.showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(ctx).settingsSaveFailed)),
      );
    });
    final s = ref.watch(currentSettingsProvider);
    final platform = s.uiStyle == UiStyle.cupertino
        ? TargetPlatform.iOS
        : TargetPlatform.android;
    final accent = s.accentArgb == null ? null : Color(s.accentArgb!);
    return MaterialApp.router(
      scaffoldMessengerKey: _messengerKey,
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      routerConfig: router,
      theme: buildAppTheme(
        brightness: Brightness.light,
        accent: accent,
        platform: platform,
      ),
      darkTheme: buildAppTheme(
        brightness: Brightness.dark,
        pureBlack: s.pureBlack,
        accent: accent,
        platform: platform,
      ),
      themeMode: switch (s.theme) {
        ThemePreference.auto => ThemeMode.system,
        ThemePreference.light => ThemeMode.light,
        ThemePreference.dark => ThemeMode.dark,
      },
      locale: Locale(s.languageCode),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
