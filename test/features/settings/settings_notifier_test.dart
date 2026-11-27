import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/features/settings/domain/app_settings.dart';
import 'package:pocket_flow/features/settings/domain/settings_store.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';

class _FakeSettingsStore implements SettingsStore {
  final loadCompleter = Completer<AppSettings>();
  AppSettings? lastSaved;
  Object? saveError;

  @override
  Future<AppSettings> load() => loadCompleter.future;

  @override
  Future<void> save(AppSettings settings) async {
    if (saveError != null) throw saveError!;
    lastSaved = settings;
  }
}

void main() {
  test('currentSettingsProvider returns defaults while load is pending', () {
    final store = _FakeSettingsStore();
    final container = ProviderContainer(
      overrides: [settingsStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);

    expect(container.read(settingsProvider).isLoading, isTrue);
    expect(container.read(currentSettingsProvider), const AppSettings());
  });

  test(
    'a change made before load completes is applied on top of the loaded value',
    () async {
      final store = _FakeSettingsStore();
      final container = ProviderContainer(
        overrides: [settingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);

      // Trigger the async build, then issue a change before load() resolves.
      container.read(settingsProvider);
      final pendingChange = container
          .read(settingsProvider.notifier)
          .change((s) => s.copyWith(hideAmounts: true));

      store.loadCompleter.complete(
        const AppSettings(theme: ThemePreference.dark, languageCode: 'bn'),
      );
      await pendingChange;

      const expected = AppSettings(
        theme: ThemePreference.dark,
        languageCode: 'bn',
        hideAmounts: true,
      );
      expect(container.read(currentSettingsProvider), expected);
      expect(store.lastSaved, expected);
    },
  );

  test(
    'a failing save keeps the in-memory value and counts one failure',
    () async {
      final store = _FakeSettingsStore()
        ..loadCompleter.complete(const AppSettings())
        ..saveError = StateError('disk full');
      final container = ProviderContainer(
        overrides: [settingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);

      await container.read(settingsProvider.future);
      expect(container.read(settingsSaveFailuresProvider), 0);

      await container
          .read(settingsProvider.notifier)
          .change((s) => s.copyWith(pureBlack: true));

      expect(
        container.read(currentSettingsProvider),
        const AppSettings(pureBlack: true),
      );
      expect(container.read(settingsSaveFailuresProvider), 1);
      expect(store.lastSaved, isNull);
    },
  );
}
