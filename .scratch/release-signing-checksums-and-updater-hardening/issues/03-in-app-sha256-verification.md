# 03: In-app SHA-256 verification before launching the Android installer

**What to build:** When `SHA256SUMS.txt` is attached to a GitHub Release, the in-app updater fetches and parses the expected SHA-256 digest for the selected APK variant, hashes the downloaded APK bytes, and rejects tampered or corrupted downloads (deleting the temporary file and surfacing an error for browser fallback) before invoking the Android package installer.

**Blocked by:** 02: APK obfuscation, split debug symbols, and SHA256SUMS.txt generation in CI

**Status:** ready-for-agent

- [ ] The release parser and manifest carry the optional `SHA256SUMS.txt` asset URL (or per-asset SHA-256 digest) alongside the selected APK URL.
- [ ] Before opening the Android installer, the release fetcher hashes the downloaded APK file and compares it against the expected SHA-256 digest when available.
- [ ] On a digest mismatch, the downloaded temporary APK is deleted and an error is thrown so the update sheet does not launch the installer and can fall back to the release page.
- [ ] Releases without `SHA256SUMS.txt` continue to install normally for backward compatibility.
- [ ] Unit tests at the release fetcher / mock-HTTP seam verify both matching-digest success and mismatched-digest rejection.
