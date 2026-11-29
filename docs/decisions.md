# Decisions

Calls made on items the brief marks **proposed** or **open**, and on gaps it doesn't cover. Newest last. One entry per decision.

Format:

```
## YYYY-MM-DD — <title>
Context: why a call was needed (brief § if any).
Decision: what we chose.
Revisit if: what would change it.
```

---

## 2026-11-26 — Package and platform targets
Context: brief names the product but not the package or platforms.
Decision: Dart package `pocket_flow` (app name Pocket Flow, replacing the earlier names Joma and waflow); Android and iOS targets. Android is the primary release channel (in-app update, SMS).
Revisit if: desktop or web is requested.

## 2026-11-26 — SQLCipher key storage
Context: §9 says "key in the platform keystore" without naming a package.
Decision: generate a random key on first launch and store it with `flutter_secure_storage` (Android Keystore / iOS Keychain).
Revisit if: app lock needs to derive the key from the user's PIN.

## 2026-11-27 — App name: Pocket Flow
Context: the code used `joma`, docs said `waflow`; the owner calls the app Pocket Flow.
Decision: product name Pocket Flow, Dart package `pocket_flow`, placeholder app id `dev.pocketflow.app` (change before publishing), database file `pocket_flow.db`, keystore entry `pocket_flow.db.key`, Bangla name পকেট ফ্লো. Old dev databases are not migrated (no released builds).
Revisit if: the store listing needs a different id or name.

## 2026-11-27 — Safe-to-spend counts today's spending once
Context: §6 proposed `(free - bills) / days`, then `- spentToday`. `free` is taken from current balances, which already exclude today's spending, so the proposed rule subtracted it twice.
Decision: `dailyBudget = (free + spentToday - billsBeforeNextIncome) / daysUntilNextIncome`; `remaining = max(0, dailyBudget - spentToday)`. Confirmed by the owner. Reserved money and bills are zero until goals and planned payments exist.
Revisit if: income can arrive mid-month on a known schedule (then replace the "1st of next month" placeholder).

## 2026-11-27 — 3-tab layout and nav label toggle
Context: the v2 canvas showed 4 tabs with a label only on the active pill; the owner wanted the merged 3-tab layout (`Plan`, `Home` in the middle, `Money` with `Money | Assets` segment) and inline labels visible on all tabs by default, with an option to show the label only on the selected tab.
Decision: `AppShell` keeps 3 tabs (`Plan`, `Home`, `Money`) and `MoneyHubScreen` hosts `MoneyScreen` and `AssetsScreen`. `CapsuleNav` renders inline icon + label on all tabs by default and switches to selected-only expanding pill when `AppSettings.navLabelSelectedOnly` is enabled from the menu sheet.
Revisit if: a 4th top-level tab is added later (which would make inline labels on all tabs too cramped).

## 2026-11-27 — Jewelry sell-back estimate and Zakat nisab defaults
Context: `Jewelry.dc.html` displays both Market value and If sold today; §6 notes Zakat nisab can be measured in gold (7.5 tola = 87.48 g) or silver (52.5 tola = 612.36 g) at 2.5%.
Decision: Jewelry sell-back value is estimated at 85% of pure metal market value (excluding making charges). Backup format bumped to version 2 with automatic v0/v1 migration covering all domain tables (including jewelry, gold rates, and import batches). Zakat defaults to the silver nisab threshold with a live toggle to gold nisab.
Revisit if: user-configurable buyback deduction percentages or per-account zakatable overrides are requested.

## 2026-11-29 — 2-tab navigation, Classic/Modern navbar modes, and Plan in top sheet
Context: Supersedes the 2026-11-27 3-tab layout decision. The owner wants an Ivy Wallet-style Classic navbar option alongside the Modern floating capsule (without the `_GlassRim` shine border), and wants the Plan tab moved into the anchored top menu sheet.
Decision: `AppShell` uses 2 bottom tabs (`Home`, `Money`) plus the `+` button, with a Settings toggle between `Modern` (floating `CapsuleNav` + right-side `+`) and `Classic` (Ivy-style full-width bar with `Home` left, centered `+`, `Money` right). `Plan` (`/plan`) becomes a pushed screen launched from the anchored top sheet.
Revisit if: a 3rd primary bottom tab is re-introduced.

## 2026-11-29 — Ivy-style unified bottom sheets and file-based backup/import
Context: Several Add flows (`/accounts/new`, `/schedule`, Add Category, Add Buying Item) were still full-screen routes or centered dialogs, and Backup/Import relied on clipboard and multi-line text fields.
Decision: Standardize Add/Create/Edit flows on a unified Ivy-style `showAppSheet` anatomy (rounded top corners, header with close/delete actions, inline controls, pinned full-width pill CTA). Replace text-field/clipboard import/export with native `file_picker` and `share_plus` / save-to-device flows.
Revisit if: a multi-step wizard requires a dedicated full-screen flow.

## 2026-11-29 — In-app Notifications center and GitHub Releases updater
Context: Notification bell icons across tabs were stubbed, `ScheduleScreen` reminder offsets were not persisted, and `lib/features/update/` had domain/UI scaffolding without a live release source.
Decision: Add `/notifications` aggregating due/overdue `PlannedPayment` items (with persisted `remindOffsets`), over/near-budget categories, pending SMS inbox items, and persisted `autoBackup` reminders. Wire `UpdateDecision` (`optional`, `force`, `blocked`) to GitHub Releases (`releases/latest` with `version.json` asset first, falling back to `tag_name`, body markers, and `.apk` asset with in-app Android download + installer and browser fallback).
Revisit if: OS background push notifications or an app-store-only distribution channel is adopted.
