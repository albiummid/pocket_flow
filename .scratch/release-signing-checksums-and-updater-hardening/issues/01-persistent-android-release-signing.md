# 01: Persistent Android release signing in Gradle and CI

**What to build:** Android release builds sign with a persistent release keystore when local signing properties are provided (falling back to debug signing only when absent locally), keystore and credential files are excluded from version control, and the release workflow decodes the keystore from repository secrets so every official release APK shares the same signing certificate for in-place updates.

**Blocked by:** None (can start immediately)

**Status:** ready-for-agent

- [ ] Android release builds load signing configuration from local signing properties when present and fall back to debug signing only when absent.
- [ ] Keystore files and signing property files are ignored by Git so credentials cannot be committed accidentally.
- [ ] The GitHub Actions release workflow decodes the base64-encoded keystore and writes the signing properties from repository secrets before building APKs.
- [ ] Generated release APKs are signed with the configured release key rather than an ephemeral CI debug key.
