---
id: "0002"
title: "Release Signing, SHA-256 Checksum Verification, Split-ABI Updater Parity, and Release Hardening"
status: open
labels:
  - ready-for-agent
created: "2026-11-30"
---

## Problem Statement

Users updating Pocket Flow in-place on Android face two installation blockers and a lack of release hardening:

1. **Signature Mismatch on In-Place Updates**: Android release builds are currently signed with an ephemeral debug key on each CI run, causing Android to reject in-place updates with a `Signature` mismatch error and forcing users to uninstall (risking data loss if they have not exported a backup).
2. **Split-ABI vs. Universal `versionCode` Downgrade**: Flutter's `--split-per-abi` builds prefix `versionCode` with `1000 * abiCode` (`1xxx`, `2xxx`, `3xxx`), whereas universal builds use the unprefixed `versionCode`. Downloading the universal APK onto a split-ABI install triggers Android's `Downgrade` block.
3. **Unverified APK Downloads**: The in-app updater downloads `.apk` assets from GitHub Releases and hands them directly to the system installer without verifying a cryptographic checksum.
4. **Unoptimized & Unstructured Releases**: Release APKs are built without Dart obfuscation or split debug symbols, and `CHANGELOG.md` / release notes are not automatically generated from conventional commits.

## Solution

Align Pocket Flow's Android release pipeline and in-app updater with Mornye's release-engineering practices:

1. **Persistent Android Release Signing**: Configure Android release builds to sign with a persistent release keystore supplied via local properties in development and GitHub Actions secrets in CI, while keeping keystore files and credential properties out of version control.
2. **ABI-Matched In-App Updates**: Infer whether the installed app is a split-ABI build (`armeabi-v7a`, `arm64-v8a`, `x86_64`) or universal build from its runtime build number (`versionCode`) and download the matching release APK variant, falling back to the universal APK only if the matching ABI asset is unavailable.
3. **SHA-256 Checksum Generation & Verification**: Generate a `SHA256SUMS.txt` manifest for all release APKs in the release workflow and attach it to the GitHub Release; verify the downloaded APK's SHA-256 digest against `SHA256SUMS.txt` in the in-app updater before launching the installer.
4. **APK Obfuscation, Split Debug Symbols & Automated Changelogs**: Build release APKs with Dart obfuscation and split debug info (archiving symbols as CI artifacts), and adopt `git-cliff` configuration for automated `CHANGELOG.md` generation from conventional commits.

## User Stories

1. As an Android user updating Pocket Flow in-place, I want every official release APK to share the same signing certificate, so that Android installs updates cleanly without a signature mismatch error or requiring an uninstall.
2. As an Android user on an `arm64-v8a` split-ABI build, I want the in-app updater to download the `arm64-v8a` APK, so that `versionCode` increments monotonically and Android does not flag the update as a downgrade.
3. As an Android user on an `armeabi-v7a` split-ABI build, I want the in-app updater to download the `armeabi-v7a` APK, so that I receive the smaller ABI-specific update without a downgrade error.
4. As an Android user on an `x86_64` split-ABI build, I want the in-app updater to download the `x86_64` APK, so that emulator or x86_64 device updates match my installed variant.
5. As an Android user on the universal (all-in-one) APK, I want the in-app updater to download the universal release APK, so that I stay on the universal distribution track.
6. As an Android user updating from an older or custom release that lacks a matching split-ABI asset, I want the updater to fall back to the universal APK, so that updates still resolve gracefully when only a universal asset is attached.
7. As a Pocket Flow user downloading an update in-app, I want the app to verify the downloaded APK's SHA-256 hash against the release's `SHA256SUMS.txt` before opening the Android installer, so that corrupted or tampered downloads are rejected.
8. As a Pocket Flow user, I want a clear error and browser fallback if an APK checksum verification fails, so that I am never prompted to install a corrupted package.
9. As a Pocket Flow developer, I want local release builds to support a `key.properties` file without risking credential leaks, so that keystore files and passwords are never committed to Git.
10. As a Pocket Flow maintainer, I want the GitHub Actions release workflow to decode the signing keystore from repository secrets, build obfuscated APKs with split debug symbols, generate `SHA256SUMS.txt`, and attach all assets to the GitHub Release, so that releases are reproducible and secure.
11. As a Pocket Flow maintainer, I want Dart debug symbols archived as a workflow artifact rather than bundled into the APK, so that APK download sizes stay small while crash stack traces remain symbolizable.
12. As a Pocket Flow maintainer, I want `git-cliff` configured for conventional commits, so that `CHANGELOG.md` and release notes stay structured and up to date with minimal manual effort.

## Implementation Decisions

- **Android Signing Configuration**: Update the Android Gradle build configuration to load a release signing config from a local properties file when present, falling back to the debug signing config only when the release properties file is absent (preserving local `flutter run --release` ergonomics). Ensure keystore files and signing property files are excluded in Git ignore rules.
- **CI Keystore & Symbol Handling**: Update the release workflow to decode a base64-encoded keystore and write the signing properties file from repository secrets before building APKs. Pass Dart obfuscation and split-debug-info flags to the Android release builds and upload the generated symbol directory as a workflow artifact.
- **Release Checksums**: In the release workflow, compute SHA-256 checksums for all built APK artifacts into a `SHA256SUMS.txt` file and include it in the published GitHub Release assets.
- **ABI-Aware Release Parsing**: Extend the release manifest model and GitHub release parser to carry an optional `sha256` / checksum map (or `SHA256SUMS.txt` URL) alongside `apkUrl`, and select the APK asset matching the caller's `preferredAbi` (`armeabi-v7a`, `arm64-v8a`, `x86_64`) derived from the installed `versionCode` (`buildNumber`), preferring universal release APKs when `preferredAbi` is absent.
- **In-App Checksum Verification**: Extend the release fetcher download flow so that when a `SHA256SUMS.txt` asset (or expected SHA-256 digest) is available for the selected APK filename, the downloaded temporary APK file is hashed and compared before invoking the system package installer. A digest mismatch deletes the temporary file and raises an error, allowing the update sheet's existing error/browser fallback to handle recovery.
- **Release Documentation & Changelog**: Add a `git-cliff` configuration and update the project's release documentation to cover setting up the Android keystore secrets, verifying checksums, and using `git-cliff` for changelogs.

## Testing Decisions

- **Highest Seam**: Test through the existing pure parser functions and the `ReleaseFetcher` / `GitHubReleaseService` boundary using an injected mock HTTP client, rather than testing internal private helpers or launching real Android installers.
- **External Behavior Covered**:
  - Mapping Android `buildNumber` values (`< 1000`, `1xxx`, `2xxx`, `3xxx`, invalid/empty) to the expected `preferredAbi`.
  - Selecting the matching split-ABI APK asset when `preferredAbi` is provided, falling back to the universal APK when missing, and selecting the universal APK when `preferredAbi` is null.
  - Parsing `SHA256SUMS.txt` content and verifying that `downloadAndInstallApk` succeeds (or reaches the installer boundary) when the downloaded APK bytes match the expected SHA-256 digest, and throws without launching the installer when the digest mismatches.
- **Prior Art**: Follow the existing unit test style in the update feature's test suite, using `flutter_test` groups and pure fixture payloads.

## Out of Scope

- Windows / macOS / Linux desktop builds and SignPath.io code signing (Pocket Flow currently targets mobile, with Android as the primary release channel).
- Rust FFI backend or audio/extension registry features from Mornye.
- Google Play Store / Play App Signing integration or background OS push notifications.

## Further Notes

- Users who currently have an older debug-signed `0.1.3` or `0.1.4` build installed will need to export a backup, uninstall once, and install the first persistently signed release APK; all subsequent updates from that release onward will upgrade in-place without signature or downgrade errors.
- Remember to update the release documentation (`docs/RELEASE.md`) with the required GitHub Actions secrets (`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`) so maintainers can provision the keystore cleanly.
