# 04: Automated changelogs (git-cliff) and release documentation

**What to build:** Add `git-cliff` configuration for conventional-commit changelog generation and update the project's release guide with instructions for provisioning Android signing secrets, verifying `SHA256SUMS.txt` checksums, and generating structured changelogs.

**Blocked by:** 01: Persistent Android release signing in Gradle and CI, 02: APK obfuscation, split debug symbols, and SHA256SUMS.txt generation in CI

**Status:** ready-for-agent

- [ ] A `git-cliff` configuration groups conventional commits cleanly for release notes and changelog generation.
- [ ] The release guide documents the required GitHub Actions secrets for Android signing and how local `key.properties` works.
- [ ] The release guide documents `SHA256SUMS.txt` generation/verification, split-ABI vs. universal updater behavior, and `git-cliff` usage.
