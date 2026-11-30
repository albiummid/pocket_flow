# Release Guide

How to bump versions, build APKs, and publish a release for Pocket Flow (`albiummid.pocketflow.app`).

---

## 1. Add Flutter to `PATH` (once per terminal session)

**PowerShell:**
```powershell
$env:Path += ";C:\Users\albiummid\flutter\bin"
```

**Git Bash:**
```sh
export PATH="$PATH:/c/Users/albiummid/flutter/bin"
```

---

## 2. Ensure a clean working tree

`tool/release.dart` refuses to run with uncommitted changes (unless `--allow-dirty` is passed). Commit and push your work first:

```sh
git status
git add -A
git commit -m "your commit message"
git push origin HEAD
```

---

## 3. Bump version, tag, and push

Preview what will happen without modifying anything:

```sh
dart run tool/release.dart patch --dry-run
```

Run a release:

```sh
dart run tool/release.dart patch   # e.g. 0.1.0+1 -> 0.1.1+2 (tag v0.1.1)
dart run tool/release.dart minor   # e.g. 0.1.0+1 -> 0.2.0+2 (tag v0.2.0)
dart run tool/release.dart major   # e.g. 0.1.0+1 -> 1.0.0+2 (tag v1.0.0)
```

Optional flags:
- `--dry-run` — print the plan without editing files, committing, or pushing
- `--skip-checks` — skip format, analyze, architecture check, and tests
- `--no-push` — commit and tag locally without pushing to `origin`
- `--allow-dirty` — allow running with uncommitted changes

What `tool/release.dart` does:
1. Bumps `version: X.Y.Z+B` in `pubspec.yaml` (always incrementing `+B` for Android `versionCode`).
2. Runs `dart format --set-exit-if-changed lib test tool`, `flutter analyze`, `dart run tool/check_architecture.dart`, and `flutter test`.
3. Commits `pubspec.yaml` with `chore(release): vX.Y.Z+B`.
4. Creates git tag `vX.Y.Z` and runs `git push origin HEAD --tags`.

---

## 4. Automated GitHub Release & Release Notes

Before tagging a release, add human-readable highlights under `## [X.Y.Z]` (or `## [Unreleased]`) in `CHANGELOG.md` using `### Added`, `### Improved`, and `### Fixed` subsections.

Pushing a `v*` tag triggers `.github/workflows/release.yaml`, which:
1. Runs `flutter pub get`, `flutter gen-l10n`, `build_runner` diff check, `dart format`, `flutter analyze`, `tool/check_architecture.dart`, and `flutter test`.
2. Builds the universal APK and per-ABI split APKs and writes `SHA256SUMS.txt`:
   - `pocket_flow-vX.Y.Z-release.apk` (universal)
   - `pocket_flow-vX.Y.Z-arm64-v8a-release.apk`
   - `pocket_flow-vX.Y.Z-armeabi-v7a-release.apk`
   - `pocket_flow-vX.Y.Z-x86_64-release.apk`
   - `SHA256SUMS.txt`
3. Generates grouped conventional commits with `git-cliff` (`cliff.toml`), combines them with `CHANGELOG.md` via `tool/release_notes.dart` (`## What's New` + `<details>All changes</details>` + `### Downloads` & `### Installation`), and publishes the GitHub Release.

---

## 5. In-app updates & release notes markers

Installed apps check `releases/latest` via `GitHubReleaseService` (`lib/features/update/data/github_release_service.dart`) and prefer `pocket_flow-release.apk` when multiple APKs are attached.

In the GitHub Release body (or an attached `version.json` asset), you can optionally include:
- `minSupported: X.Y.Z` — require at least version `X.Y.Z`
- `[force]` — force users to update to the new release

> **Android signing note:** `android/app/build.gradle.kts` currently signs `release` builds with the `debug` key. Before distributing to users who will update in-place, configure a real release keystore in `android/app/build.gradle.kts` (and via GitHub Secrets in `.github/workflows/release.yaml`) so every release shares the same signature.
