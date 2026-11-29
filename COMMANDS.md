# Commands

Every command used to build, check and run Pocket Flow. Run them from the project root.

## Setup (once)

Flutter 3.50 or newer (Dart 3.14). On this Windows machine Flutter lives in `C:\Users\albiummid\flutter\bin`, which is not on PATH.

```sh
# Git Bash, per session
export PATH="$PATH:/c/Users/albiummid/flutter/bin"
```

```powershell
# PowerShell, per session
$env:Path += ";C:\Users\albiummid\flutter\bin"
```

To make it permanent, add that folder to the user PATH in Windows settings.

```sh
flutter --version
flutter doctor            # toolchain, Android SDK, devices
flutter pub get           # install packages
```

## Generate code

Run after changing a freezed model, a drift table or an ARB file. Generated files are committed.

```sh
dart run build_runner build                          # freezed, json, drift
dart run build_runner build --delete-conflicting-outputs   # if it reports conflicts
dart run build_runner watch                          # rebuild on save
flutter gen-l10n                                     # localization (lib/l10n/gen)
```

## Check (run all of these before every commit)

```sh
dart format lib test tool                 # format (CI uses --set-exit-if-changed)
flutter analyze                           # lints, strict types
dart run tool/check_architecture.dart     # structure rules (see ARCHITECTURE.md)
flutter test                              # all tests
```

One-liner:

```sh
dart format lib test tool && flutter analyze && dart run tool/check_architecture.dart && flutter test
```

CI runs: `pub get`, `gen-l10n`, `build_runner` + `git diff --exit-code` on `*.g.dart` and `*.freezed.dart`, format check, analyze, architecture check, tests (`.github/workflows/ci.yaml`).

## Tests

```sh
flutter test                                          # everything
flutter test test/core/money_test.dart                # one file
flutter test --plain-name "currency check"            # by test name
flutter test test/widget                              # one folder
flutter test --coverage                               # writes coverage/lcov.info
flutter test --update-goldens                         # refresh golden images (once goldens exist)
```

Windows note: a test that leaves a database open locks its temp file and fails `tearDown`. Close databases in the test.

## Run the app

```sh
flutter devices                    # list emulators and phones
flutter emulators                  # list emulators
flutter emulators --launch <id>
flutter run                        # debug build; loads the design sample data
flutter run -d <device-id>
flutter run --release              # release build; starts empty, default categories only
```

While running: `r` hot reload, `R` hot restart, `q` quit.

## Build

```sh
flutter build apk --release           # build/app/outputs/flutter-apk/app-release.apk
flutter build appbundle --release     # Play Store bundle
flutter build ios --release           # macOS only
```

The release build is signed with the debug key until a real keystore is set up in `android/app/build.gradle.kts`.

## Release

```sh
dart run tool/release.dart patch        # bump patch + build, check, commit, tag, push
dart run tool/release.dart minor        # bump minor + build, check, commit, tag, push
dart run tool/release.dart major        # bump major + build, check, commit, tag, push
dart run tool/release.dart patch --dry-run
```

## Clean and reset

```sh
flutter clean && flutter pub get      # fix odd build or cache problems
flutter pub upgrade --major-versions  # upgrade packages (then re-run all checks)
flutter pub outdated                  # see what could be upgraded
```

## Git

```sh
git status
git add -A && git commit -m "message"
```

Commit only after the check commands above pass. Small, reviewable commits; say which screen or rule each one implements.

## Where things are

| What | Where |
|---|---|
| Product and design brief | `CLAUDE.md` |
| Structure rules | `ARCHITECTURE.md` |
| Build phases | `docs/PLAN.md` |
| Decisions log | `docs/decisions.md` |
| Design screens (HTML) | `reference/Finance Companion — Screens-project/v2/` |
| Architecture checker | `tool/check_architecture.dart`, rules in `tool/architecture_rules.dart` |
