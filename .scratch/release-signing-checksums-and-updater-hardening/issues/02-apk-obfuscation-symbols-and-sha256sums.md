# 02: APK obfuscation, split debug symbols, and SHA256SUMS.txt generation in CI

**What to build:** The release workflow builds Android release APKs with Dart obfuscation and split debug symbols (archiving symbol files as a workflow artifact), computes SHA-256 digests across all built APK variants into `SHA256SUMS.txt`, and attaches `SHA256SUMS.txt` to the published GitHub Release.

**Blocked by:** None (can start immediately)

**Status:** ready-for-agent

- [ ] Both universal and split-per-ABI Android release builds in the release workflow use Dart obfuscation and split debug info.
- [ ] Generated debug symbol files are uploaded as a CI workflow artifact rather than bundled into the APKs.
- [ ] The release workflow computes SHA-256 checksums for all built release APKs into `SHA256SUMS.txt` using standard `<hex-digest>  <filename>` format.
- [ ] `SHA256SUMS.txt` is attached to the GitHub Release alongside the APK assets.
