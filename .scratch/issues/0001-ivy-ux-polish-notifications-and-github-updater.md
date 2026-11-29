---
id: "0001"
title: "Ivy-Style Sheets & Classic Navbar, Color Propagation, Notifications Center, Feature Polish, File Import/Export, and GitHub Releases Updater"
status: open
labels:
  - ready-for-agent
created: "2026-11-29"
---

## Problem Statement

Pocket Flow currently has several UX inconsistencies, incomplete surfaces, and rough edges across navigation, theming, speed entry, data portability, and app updates:

1. **No Notifications Screen**: Tapping the notification bell on Home, Money, or Plan only shows a `"Coming soon"` snackbar, leaving users without a central place to see due/overdue planned payments, budget warnings, pending SMS inbox items, or backup reminders.
2. **Incomplete Accent Color Customization**: Choosing an accent color in Customize does not update the active navbar pill, active navbar label, Plan day-strip selected pill, or gradient accents, leaving parts of the UI stuck in the default rose/crimson palette.
3. **Navbar Glass Shine Border**: In Cupertino style, both the floating capsule navbar and the `+` button render an unwanted 1px top-lit shine border over the glass surface.
4. **Stubbed Icons & Dead Controls**: Multiple controls on Plan (Search, Filter, Clear, Help, Hints, `All` chip, day-pill filtering), Add Transaction (non-tappable kind pill), Menu/Settings (non-tappable Currency row), Assets (hardcoded zero Diamond/Bronze placeholders, non-tappable Gold rate label and Savings rows), Schedule (unsaved reminder offset chips), Backup (local-only auto-backup toggles), and Customize (unused `ledgerLines` and `modernLayout` settings) are either stubbed to `"Coming soon"` or non-functional.
5. **Inconsistent Add Flows & Sheet Design**: Add Account, Schedule Payment, Add Category, and Add Buying List Item still open as full-screen routes or centered dialogs instead of bottom sheets, and sheets do not follow a cohesive Ivy Wallet-inspired design system.
6. **Top Sheet & Navigation Structure**: The top menu sheet slides down detached from the top edge rather than expanding with an anchor animation from the tapped header control. Meanwhile, the user wants Plan moved into the top sheet, leaving a focused 2-tab bottom bar (`Home` and `Money`) with a Settings toggle between **Modern** (floating capsule) and **Classic** (Ivy Wallet-style bar with centered `+`).
7. **Text-Field Import/Export**: Backup, restore, and CSV import/export rely on clipboard copying and multi-line paste text fields rather than native file picking and file export/sharing.
8. **Unwired App Updater**: The update domain logic and update sheet exist as scaffolding without a live release source, version check on launch, or in-app APK download/install flow modeled after Mornye's GitHub Releases updater.

## Solution

Deliver a cohesive UI/UX and feature-completeness pass across Pocket Flow:

1. **2-Tab Navigation & Classic/Modern Navbar Modes**: Move `Plan` into the anchored top sheet as a pushed screen, leaving `Home` and `Money` (`Money | Assets`) as the two primary bottom tabs. Add a Navbar Style setting switching between **Modern** (floating capsule + right `+` button, with the glass shine border removed) and **Classic** (Ivy-style full-width bottom bar with `Home` left, centered `+`, `Money` right).
2. **Ivy-Style Anchored Top Sheet & Unified Bottom Sheets**: Animate the top menu sheet from its header anchor button, and standardize all Add/Create/Edit flows (`Add Account`, `Schedule Planned Payment`, `Add Category`, `Add Buying Item`, plus existing pickers/forms) on a unified Ivy-style bottom sheet anatomy with rounded top corners, bold header with close/delete actions, inline controls, and a pinned full-width pill CTA.
3. **Full Accent Color Propagation**: Derive navbar active pill/label colors, Plan day-strip selected gradient colors, and accent-tinted gradients dynamically from the selected accent color while preserving 4.5:1 text contrast across light, dark, and pure-black themes.
4. **In-App Notifications Center**: Add a `/notifications` screen wired to all notification bell icons, aggregating due/overdue planned payments (including persisted reminder offsets), near/over-budget categories, pending SMS inbox transactions, and backup reminders.
5. **Zero `"Coming soon"` & Dead UI**: Wire Plan search, filter sheet, day-pill date filtering, `All`/`Clear` reset, and Help/Hints guide sheet; make the Add Transaction kind pill and Currency rows interactive; clean up Assets placeholders and wire Gold rate / Savings rows; wire `ledgerLines` for Khata ruled lines and remove unused `modernLayout`; persist reminder offsets and auto-backup settings.
6. **File-Based Import & Export**: Replace clipboard/text-field backup and CSV flows with native file picking (`.json` and `.csv`) and native file export/sharing.
7. **GitHub Releases Updater**: Connect the update checker to GitHub Releases (`releases/latest`, preferring a `version.json` asset and falling back to release tag, body metadata, and `.apk` asset), surfacing optional, force, and blocked update prompts with in-app Android `.apk` download/install and browser fallback.

## User Stories

1. As a Pocket Flow user, I want to tap the notification bell icon from Home, Money, or Plan and open a dedicated Notifications screen, so that I no longer hit a "Coming soon" message.
2. As a Pocket Flow user, I want the Notifications screen to show due and overdue planned payments, so that I can tap and pay or review bills before missing a due date.
3. As a Pocket Flow user, I want my chosen reminder offsets (at due time, 1 hour before, 1 day before) on planned payments to be saved and surfaced in Notifications, so that reminders are actually useful.
4. As a Pocket Flow user, I want the Notifications screen to alert me when a budget category is near or over its limit, so that I can adjust my spending early.
5. As a Pocket Flow user, I want the Notifications screen to show pending parsed SMS inbox transactions and overdue backup reminders, so that all actionable items live in one place.
6. As a Pocket Flow user, I want my chosen accent color in Customize to update the navbar active pill, navbar active label, Plan day-strip selected pill, and accent gradients, so that the entire app reflects my theme choice.
7. As a Pocket Flow user, I want readable contrast preserved automatically when I pick any accent color in light, dark, or pure-black mode, so that text and icons remain legible.
8. As a Cupertino-style user, I want the 1px glass shine border removed from both the floating navbar capsule and the `+` button, so that the bar looks clean without harsh edge highlights.
9. As a Pocket Flow user, I want to switch between a **Modern** navbar (floating capsule + right `+`) and a **Classic** navbar (Ivy Wallet-style bar with `Home` on the left, centered `+`, and `Money` on the right) in Settings, so that I can choose the navigation ergonomics I prefer.
10. As a Pocket Flow user, I want the **Plan** tab moved into the top menu sheet as an accessible destination, so that the bottom bar stays focused on `Home` and `Money`.
11. As a Pocket Flow user, I want the top menu sheet to expand from the header button with a smooth anchor animation, so that opening the menu feels responsive and spatially grounded like Ivy Wallet.
12. As a Pocket Flow user, I want all Add and Create flows (Add Account, Schedule Planned Payment, Add Category, Add Buying List Item) to open in bottom sheets instead of full-screen pages or centered dialogs, so that data entry feels fast and consistent.
13. As a Pocket Flow user, I want all bottom sheets to share an Ivy-style layout with rounded top corners, a clear header with close/delete controls, inline pickers, and a pinned full-width pill CTA at the bottom, so that every sheet feels part of one design system.
14. As a Pocket Flow user, I want to keep Buying List and Notepad as full screens while adding items to them via bottom sheets, so that viewing long lists/notes has full screen space while entry stays lightweight.
15. As a Pocket Flow user, I want to search planned payments by title or category on the Plan screen, so that I can quickly find a specific bill or recurring item.
16. As a Pocket Flow user, I want tapping a day pill in the Plan screen's 10-day strip to filter items for that date, and tapping `All` or `Clear` to reset filters, so that the day strip is genuinely interactive.
17. As a Pocket Flow user, I want the Plan screen's Filter button to let me filter by All, Expense, Income, Overdue, or Upcoming, so that I can focus on the payments that matter right now.
18. As a Pocket Flow user, I want the Plan screen's Help and Hints buttons to open a concise guide sheet explaining Planned Payments, Safe-to-spend impact, and tap-to-pay, so that every header and filter icon works.
19. As a Pocket Flow user, I want to tap the transaction kind pill (`Expense` / `Income` / `Transfer`) directly on the Add Transaction screen to switch types, so that I don't have to back out if I tapped the wrong entry action.
20. As a Pocket Flow user, I want to tap the Currency row in the top menu or Settings to pick my base currency from a bottom sheet, so that currency switching is actually accessible.
21. As a Pocket Flow user, I want the Assets screen to remove static zeroed-out Diamond and Bronze placeholder cards, make the Gold rate timestamp open the Gold Rates sheet, and make Savings rows open their account detail page, so that every element on Assets is real and interactive.
22. As a Pocket Flow user, I want the `Khata ruled lines` toggle in Customize to visibly draw subtle ledger lines in Today/ledger lists, and unused settings removed, so that no setting is a dead toggle.
23. As a Pocket Flow user, I want to export my JSON backup and CSV transaction export as real files via the system share sheet or save-to-device picker, so that I can store backups safely in Drive, Files, or local storage.
24. As a Pocket Flow user, I want to restore a JSON backup or import a CSV bank/MFS statement by picking a file from my device, so that I don't have to copy-paste large text blobs into a text field.
25. As a Pocket Flow user, I want my Auto-backup and backup frequency toggles to persist in settings and trigger a reminder in Notifications when a backup is due, so that I don't forget to back up my encrypted Khata.
26. As a Pocket Flow user, I want Pocket Flow to automatically check GitHub Releases for new versions on launch and manually from Settings, so that I stay on the latest release without an app store.
27. As a Pocket Flow user, I want optional updates to show a dismissible update sheet with release notes, and forced or blocked versions to require updating while still letting me export a backup first, so that critical fixes are adopted safely without locking me out of my data.
28. As an Android user, I want tapping "Install update" to download the `.apk` from GitHub Releases with visible progress and launch the Android package installer (with browser fallback if needed), so that updating feels seamless.

## Implementation Decisions

- **Shell & Navbar Architecture**:
  - Update the main shell router from 3 branches to 2 branches (`Home` and `Money`), and register `Plan` as a top-level pushed route opened from the top menu sheet.
  - Extend application settings with a navbar mode enum (`modern` | `classic`), defaulting to `modern`.
  - In `modern` mode, render the 2-tab floating capsule (`CapsuleNav`) + right-side `+` button, removing `_GlassRim` from both the capsule and `+` button.
  - In `classic` mode, render an Ivy Wallet-style full-width docked bottom bar with `Home` on the left, a centered circular/squircle `+` button, and `Money` on the right.
  - Expose the Navbar Style selector (`Modern` vs `Classic`) in Settings/Customize (and keep the existing selected-label-only option applicable to `Modern` mode).
- **Anchored Top Sheet & Ivy-Style Bottom Sheets**:
  - Enhance `showAppTopSheet` to accept an optional anchor rect/alignment so the top menu expands with a smooth scale/size + fade reveal anchored to the tapped header button.
  - Standardize `AppSheetFrame` / shared Ivy sheet header & footer helpers: rounded top corners, bold title row with close and optional delete icon buttons, scrollable body, and a pinned full-width pill CTA button at the bottom.
  - Convert `AddAccountScreen`, `ScheduleScreen` (Add/Edit Planned Payment), `_NewCategoryDialog`, and `_AddBuyingItemDialog` to bottom sheets using this shared anatomy. Keep `BuyingListScreen` and `NotepadScreen` as full screens whose item-creation actions invoke bottom sheets.
- **Accent Color Token Derivation**:
  - Update `AppColors.withAccent(Color accent)` to also derive `navActivePill`, `navActiveLabel`, and `dayPillSelectedBottom` from `accent` using contrast-checked blending/lightness adjustments for light, dark, and pure-black themes.
  - Refactor `AppGradients` and any remaining hardcoded rose/crimson accent widgets (such as menu/header/card gradients) to read from `AppColors` rather than static constants.
- **In-App Notifications Center**:
  - Add a `/notifications` route and screen, and wire all notification bell buttons (Home, Money, Plan) to navigate to it.
  - Implement a notification aggregation provider combining: (1) due/overdue `PlannedPayment` items (honoring persisted `remindOffsets`), (2) categories at or near budget limits, (3) pending SMS inbox items, and (4) backup reminders driven by persisted `autoBackup` and `backupFrequency` settings and `lastBackupAt`.
  - Persist `remindOffsets` on `PlannedPayment` (with schema/migration support if stored in Drift) and `autoBackup` / `backupFrequency` / `lastBackupAt` in `AppSettings`.
- **Feature Audit Fixes & Stub Removal**:
  - `PlanScreen`: wire live search toggle & query input, 10-day `_DayPill` date filtering, `All` chip and `Clear` button reset, `Filter` bottom sheet (`All`, `Expense`, `Income`, `Overdue`, `Upcoming`), and `Help`/`Hints` guide bottom sheet. Remove all `comingSoon` snackbar calls.
  - `AddTransactionScreen`: wrap the kind badge pill in `Pressable` to open the kind picker (Expense / Income / Transfer).
  - `MenuSheet` & `SettingsScreen`: wire the Currency row to a currency picker bottom sheet updating `baseCurrencyCode`.
  - `AssetsScreen`: remove static Diamond/Bronze zero placeholders, wire the Gold rate timestamp to `_GoldRatesSheet`, and wire Savings rows to `/accounts/:id`.
  - `CustomizeScreen`: wire `ledgerLines` to draw subtle Khata horizontal ruled lines in Today/ledger transaction lists, and remove the unused `modernLayout` selector.
- **File-Based Import & Export**:
  - Add `file_picker` and `share_plus` dependencies.
  - Replace clipboard-only JSON backup export and CSV dialog export with writing a temporary/named `.json` or `.csv` file and invoking native share / save-to-device.
  - Replace paste-only JSON restore and CSV import text fields with a file-picker flow that reads `.json` / `.csv` files directly into the existing `BackupRepository` / CSV import pipeline.
- **GitHub Releases Updater (Mornye-style)**:
  - Add `http`, `package_info_plus`, and `open_filex` (or equivalent APK install + `url_launcher` fallback) dependencies, plus Android `REQUEST_INSTALL_PACKAGES` / FileProvider configuration as needed.
  - Implement a `GitHubReleaseService` querying `api.github.com/repos/<owner>/<repo>/releases/latest` (with a single configurable repo slug constant). Parse an attached `version.json` asset into `VersionManifest` when present; otherwise derive `VersionManifest` from `tag_name`, release `body` (supporting `minSupported:` / `[force]` markers), `html_url`, and the `.apk` browser download URL.
  - Check for updates asynchronously on app startup (non-blocking for `optional`, blocking `PopScope` for `force`/`blocked` while keeping `Export backup` accessible) and manually from Settings.
  - In `UpdateSheet`, wire "Install update" to download the `.apk` with progress tracking and trigger installation on Android, falling back to opening the release URL in the browser on iOS or when no `.apk` asset is attached.

## Testing Decisions

- **Good tests verify external behavior, not implementation details**: Assert on rendered widgets, navigation outcomes, persisted settings/database state, and domain outputs rather than private widget state or internal helper calls.
- **Primary Test Seams (highest practical seam, reusing existing patterns)**:
  1. **App & Widget Seam** (prior art: `app_test.dart`, `capsule_nav_test.dart`): Pump `PocketFlowApp` (or targeted screens) inside `ProviderScope` with an in-memory Drift database and fake `SettingsStore` / `Clock` overrides to verify:
     - 2-tab shell (`Home`, `Money`), Classic vs Modern navbar switching, and absence of `_GlassRim` shine border.
     - Plan opening from the anchored top sheet, Plan search/filter/day-pill filtering, and zero `"Coming soon"` snackbars.
     - Bell icon navigating to `/notifications` and displaying due bills, budget alerts, SMS items, and backup reminders.
     - Add Account, Schedule Payment, Add Category, and Add Buying Item opening as bottom sheets with pinned bottom CTAs.
  2. **Accent & Theme Token Seam**: Unit-test `AppColors.withAccent` across light, dark, and pure-black palettes to verify `navActivePill`, `navActiveLabel`, and `dayPillSelectedBottom` change with the accent and meet contrast requirements.
  3. **Notification Aggregation & Domain Seam** (prior art: `plan_domain_test.dart`, `get_today_summary_test.dart`): Unit-test the notification feed provider with fixed `Clock` and fake repositories for due/overdue payments, reminder offsets, budget thresholds, pending SMS, and backup age.
  4. **GitHub Release Updater Seam** (prior art: `update_decision_test.dart`): Inject a mock HTTP client / release fetcher to test `version.json` asset parsing, `tag_name` + `[force]`/`minSupported:` body fallback parsing, and `decideUpdate` outcomes (`upToDate`, `optional`, `force`, `blocked`).
  5. **File Import/Export Seam** (prior art: `import_export_test.dart`): Wrap file picking and file sharing behind a small injectable platform adapter so backup export/restore and CSV import/export round-trips are tested without platform channel plugins.

## Out of Scope

- OS-level background/scheduled local push notifications (`flutter_local_notifications` / WorkManager).
- Automatic background OS SMS interception (SMS inbox remains manual paste/import).
- Multi-currency exchange-rate conversion (changing base currency updates formatting/currency code as existing settings do).
- Desktop or Web release targets or auto-updaters (primary target remains Android/iOS, with in-app APK install on Android and browser fallback on iOS).

## Further Notes

- Architectural decisions for the 2-tab layout, Classic/Modern navbar modes, Ivy-style sheets, file-based import/export, Notifications center, and GitHub Releases updater have been recorded in `docs/decisions.md`.
- Domain terms (`Khata`, `Paisa`, `Safe-to-spend`, `DPS`, `MFS`, `Zakat Nisab`) align with `docs/GLOSSARY.md`.
