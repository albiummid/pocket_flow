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

## 4. Automated GitHub Release

Pushing a `v*` tag triggers `.github/workflows/release.yaml`, which:
1. Runs `flutter pub get`, `flutter gen-l10n`, `build_runner` diff check, `dart format`, `flutter analyze`, `tool/check_architecture.dart`, and `flutter test`.
2. Decodes the Android release keystore from repository secrets (when configured) into `android/app/upload-keystore.jks` and `android/key.properties`.
3. Builds the universal APK and per-ABI split APKs with `--obfuscate --split-debug-info=build/symbols/android` (archiving symbols as a workflow artifact):
   - `pocket_flow-<tag>-release.apk` (universal)
   - `pocket_flow-<tag>-arm64-v8a-release.apk`
   - `pocket_flow-<tag>-armeabi-v7a-release.apk`
   - `pocket_flow-<tag>-x86_64-release.apk`
4. Generates `SHA256SUMS.txt` across all four APKs.
5. Publishes a GitHub Release for the tag with all four APKs and `SHA256SUMS.txt` attached.

---

## 5. In-app updates & release notes markers

Installed apps check `releases/latest` via `GitHubReleaseService` (`lib/features/update/data/github_release_service.dart`):
- **Split-ABI vs. universal matching:** Reads the installed `versionCode` (`buildNumber`) to detect split-ABI installs (`1xxx` = `armeabi-v7a`, `2xxx` = `arm64-v8a`, `3xxx` = `x86_64`) and downloads the matching split APK, or the universal APK when `< 1000`.
- **SHA-256 verification:** When `SHA256SUMS.txt` is attached to the release, the downloaded APK is verified against its expected SHA-256 digest before launching the Android installer.

In the GitHub Release body (or an attached `version.json` asset), you can optionally include:
- `minSupported: X.Y.Z` — require at least version `X.Y.Z`
- `[force]` — force users to update to the new release

---

## 6. Android Signing & Changelogs

### Persistent Release Keystore
`android/app/build.gradle.kts` loads signing credentials from `android/key.properties` when present (falling back to debug keys only when absent for local testing).

To configure persistent CI signing, add these GitHub repository secrets:
- `ANDROID_KEYSTORE_BASE64` — base64-encoded `.jks` keystore (`base64 -w 0 upload-keystore.jks`)
- `ANDROID_KEYSTORE_PASSWORD` — keystore store password
- `ANDROID_KEY_ALIAS` — key alias
- `ANDROID_KEY_PASSWORD` — key password

Keep `android/key.properties`, `*.jks`, and `*.keystore` out of Git (already listed in `.gitignore`).

### Verifying Release Checksums
```sh
sha256sum -c SHA256SUMS.txt
```

### Automated Changelogs (`git-cliff`)
`cliff.toml` is configured for conventional commits:
```sh
git cliff -o CHANGELOG.md
```
