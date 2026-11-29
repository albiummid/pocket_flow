# 01: GitHub Releases updater (Mornye-style optional & force/blocked prompts)

**What to build:** Connect the app updater to GitHub Releases so Pocket Flow checks the latest release on startup and manually from Settings, determines whether an update is optional, forced, or blocked, and lets Android users download and install the `.apk` in-app with progress feedback (or open the release in a browser on iOS or when no `.apk` asset is attached), while always keeping backup export accessible on forced or blocked prompts.

**Blocked by:** None (can start immediately)

**Status:** ready-for-agent

- [ ] A configurable GitHub repository slug constant (`<owner>/<repo>`) queries `releases/latest` via an injectable HTTP client seam.
- [ ] Release parsing prefers an attached `version.json` asset matching `VersionManifest`, and falls back to `tag_name`, release body markers (`minSupported:` / `[force]`), release HTML URL, and the `.apk` asset download URL.
- [ ] App startup checks for updates asynchronously without blocking launch when up-to-date or optional, and presents a non-dismissible `UpdateSheet` when `force` or `blocked` is returned (with `Export backup` remaining usable).
- [ ] Settings includes a manual "Check for updates" action that surfaces `UpdateSheet` or an up-to-date confirmation.
- [ ] Tapping "Install update" downloads the `.apk` with visible progress and launches the Android package installer, falling back to opening the release URL in the browser on iOS or when no `.apk` asset exists.
- [ ] Unit and widget tests cover `version.json` parsing, tag/body fallback parsing, `decideUpdate` states (`upToDate`, `optional`, `force`, `blocked`), and sheet dismissal/backup behavior.
