# Pocket Flow

A personal finance companion built around the khata (ledger): fast entry, every kind of money source, jewelry in gram, vori, ana and rati, and planning for bills. Offline first, English and Bangla.

- Product and design brief: [`CLAUDE.md`](CLAUDE.md)
- Structure rules: [`ARCHITECTURE.md`](ARCHITECTURE.md)
- Every build, check and run command: [`docs/COMMANDS.md`](docs/COMMANDS.md)

## Run it

Needs Flutter 3.50 or newer (Dart 3.14).

```sh
flutter pub get
dart run build_runner build      # drift and freezed (generated files are committed too)
flutter gen-l10n                 # localization
flutter run                      # debug builds load the design's sample figures
```

Debug builds seed sample data (net worth figures from the design). Release builds start empty with default categories.

## Check it

```sh
dart format --set-exit-if-changed lib test tool
flutter analyze
dart run tool/check_architecture.dart
flutter test
```

## Notes

- **Database encryption.** The database is SQLCipher. The build is selected in `pubspec.yaml` under `hooks: user_defines: sqlite3: source: sqlcipher`, and the key lives in the platform keystore. The connection refuses to open if SQLCipher is not the loaded library. A test checks the file on disk is unreadable.
- **Fonts.** Inter and Noto Sans Bengali are not bundled yet. Put the files in `assets/fonts` and uncomment the `fonts:` block in `pubspec.yaml`.
- **App id.** `dev.pocketflow.app` is a placeholder; change it before publishing (`flutter create . --org your.org` does not rename an existing app, so edit the Android and iOS identifiers).
- **Material.** Flutter 3.50 moved Material into the `material_ui` package; code imports `package:material_ui/material_ui.dart`.
