# 08: CI/CD GitHub Release pipeline with APK & version.json publishing

**What to build:** Add a GitHub Actions release workflow that triggers on `RELEASE="<semver>"` commits to `main` (with optional `MIN="<semver>"` / `FORCE="true"`), standard `v*` SemVer tags, or manual `workflow_dispatch`, verifies all CI checks, builds the Android release APK (supporting optional release keystore secrets with debug fallback), generates `version.json` matching `VersionManifest`, and publishes a GitHub Release with both the `.apk` and `version.json` attached.

**Blocked by:** None (can start immediately)

**Status:** ready-for-agent

- [ ] Release workflow triggers on `RELEASE="<version>"` commit messages on `main`, `v*` git tags, and manual `workflow_dispatch` inputs (`version`, `min_supported`, `force`, `notes`).
- [ ] All CI quality gates (`build_runner` diff check, `dart format`, `flutter analyze`, architecture check, and `flutter test`) pass before building the release artifact.
- [ ] Android release build supports keystore signing via GitHub Secrets (`ANDROID_KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`) and falls back cleanly when secrets are not yet configured.
- [ ] Workflow generates `version.json` (`latest`, `minSupported`, `blocked`, `notes`, `apkUrl`) and publishes a GitHub Release attaching both `pocket-flow-v<version>.apk` and `version.json`.
- [ ] When triggered via a `RELEASE="..."` commit on `main`, the workflow creates the corresponding `v<version>` tag automatically.
- [ ] `README.md` documents the release triggers (`RELEASE="<version>"` commit syntax with optional `MIN`/`FORCE`, `v*` tags, and `workflow_dispatch`), `version.json` format, and required GitHub Secrets for Android keystore signing.
