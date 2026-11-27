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
