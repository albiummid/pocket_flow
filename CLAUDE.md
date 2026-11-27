# Pocket Flow: build context

> **Agent orchestration:** See [`AGENTS.md`](./AGENTS.md) for the multi-model routing strategy (which model handles planning, code execution, search, and error verification, and when to fall back from Antigravity to claudeAgent).

This file is the brief for building the app. Structure rules are in `ARCHITECTURE.md`; run `dart run tool/check_architecture.dart` before every commit. Design reference is the canvas "Finance Companion — Screens", page **v2 · Khata**: https://claude.ai/artifact/DGRW5ssy37VKKWqU1mA5ov

Where this says **decided**, do not reopen it. Where it says **proposed** or **open**, make a sensible call, note it in the PR, and move on.

---

## 1. Product

A personal finance companion for people in Bangladesh. It replaces a paper khata (ledger) and a pile of apps: fast expense and income entry, every kind of money source in one place, jewelry tracked in local units, and planning for bills and goals.

Must-haves:

- Easy, categorized income and expense entry (type a line, or keypad, or from an SMS).
- Multiple money sources: bank, mobile wallets (bKash, Nagad, Rocket), cash, credit cards, DPS and other savings.
- Multi-currency with a base currency (BDT default).
- Jewelry: weight in gram, tola, vori, ana and rati; photos; optional 3D view; NFC tag idea.
- Import from popular apps (Ivy Wallet, Monefy and others) and full export and backup.
- App versioning with optional update, forced update, and version blocking, plus in-app update.
- A Khata (ledger-inspired) look, with a proper dark mode.
- Languages: English and Bangla (বাংলা). Bangla digits are optional.

Non-goals for v1: bank syncing, server accounts, ads, analytics that leave the device.

References (design only, never copy code): Ivy Wallet (GPL-3.0, archived), Mornye (LGPL-3.0). CodingwithTea Admin-Panel-Starter-Kit is the reference for a later small admin panel that publishes the version manifest.

---

## 2. Decisions already made

- **Flutter**, not React Native.
- **Riverpod** for state, not GetX (GetX maintenance and forks are uncertain). The domain and data layers must not import any state library, so switching later stays cheap.
- **Offline-first.** Local database is the source of truth. No backend in v1 except a static version-manifest JSON.
- **Money is stored as integer minor units** (paisa). **Jewelry weight is stored as integer milligrams.** Never use `double` for either.
- **Three bottom tabs:** Plan, Home (was Today), Money, plus a separate round **+** button. Assets is a segment inside Money (Money | Assets), merged 2026-11-27.
- The **+ menu** offers only Expense, Income and Transfer.
- **Accent is crimson** (`#C9385A`) in both light and dark. Indigo remains selectable in Customize.
- **Safe-to-spend** and **hide-amounts** are first-class features (see section 7).

---

## 3. Stack

| Concern | Choice |
|---|---|
| UI | Flutter (Material 3 base, fully custom theme from the tokens in section 8) |
| State | `flutter_riverpod` (+ `riverpod_annotation` if codegen is wanted) |
| Navigation | `go_router` |
| Database | `drift` with SQLCipher (`sqlcipher_flutter_libs`) |
| Models | `freezed` + `json_serializable` |
| Charts | `fl_chart` |
| Updates | `in_app_update` (Android), `upgrader` (fallback), `pub_semver` for comparisons |
| Background work | `workmanager` (reminders, recurring payments) |
| Notifications | `flutter_local_notifications` |
| Files | `file_picker`, `share_plus`, `path_provider` |
| Camera / photos | `image_picker` |
| NFC (later) | `nfc_manager` |
| Lints | `very_good_analysis` or `flutter_lints` with strict casts on |

---

## 4. Architecture and rules

Clean architecture, feature-first folders:

```
lib/
  core/            money.dart, units.dart, formatting.dart, result.dart, clock.dart
  design/          tokens.dart, theme.dart, widgets/ (shared components)
  features/
    today/ plan/ money/ assets/ budgets/ insights/ notepad/ buying_list/
    jewelry/ loans/ sms_inbox/ import_export/ settings/ update/
      domain/      entities, value objects, repository interfaces, use cases (pure Dart)
      data/        drift tables, DAOs, mappers, repository implementations
      presentation/ providers (Riverpod), screens, widgets
  app.dart, router.dart, main.dart
```

Rules:

1. `domain/` and `data/` are pure Dart. No Flutter, no Riverpod imports.
2. `Money` is a value object: `Money(int minor, String currency)`. All arithmetic goes through it. Cross-currency math requires an explicit `ExchangeRate`.
3. `Clock` is injected so due dates, "today" and "overdue" are testable.
4. Every write that touches balances happens in one database transaction.
5. Derived numbers (net worth, safe-to-spend, free money) are computed in use cases, never stored.
6. No hard-coded colors or sizes in widgets. Everything comes from `design/tokens.dart`.
7. All user-visible strings go through localization (English and Bangla) from day one.

---

## 5. Domain model

**Account**
`id, name, type, currency, openingBalance, ownerId, excludeFromTotals, archived, colorKey`
- `type`: `bank | wallet | cash | creditCard | savings | gold`. Loans are modelled separately (below).
- `wallet` subtype: bKash, Nagad, Rocket, other.
- Optional: `smsSenders[]` (links incoming SMS to the account), `lowBalanceThreshold`, `zakatable`.
- Credit card: `creditLimit, statementDay, dueDay, minDueRule`.
- Savings (DPS and similar): `maturityDate, installmentAmount, installmentDay`.
- Owners: Household, Self, Wife, Mother (owner filter on Money and Assets).

**Transaction**
`id, kind (expense|income|transfer), amountMinor, currency, fxRate?, accountId, toAccountId? (transfers), categoryId?, title, note, occurredAt, createdAt, source, importBatchId?, recurringId?, tags[]`
- `source`: `manual | quickAdd | notepad | buyingList | sms | planned | import`.

**Category** `id, nameEn, nameBn, kind, iconKey, colorKey, parentId?`

**Budget** `id, categoryId? (null = overall), period (month), limitMinor`

**PlannedPayment** (recurring or one-off)
`id, title, amountMinor, accountId, categoryId, schedule (once|weekly|monthly + day), nextDueAt, status (upcoming|overdue|paid), autoRecord`
At the due time a popup offers: **Pay**, **Change amount**, **Remind later**. Credit-card bills due within 3 days surface here automatically.

**Loan** (person ledger) `id, person, direction (lent|borrowed), principalMinor, balanceMinor, dueAt?, payments[]`

**Goal / Reserve** `id, name, targetMinor, savedMinor, fromAccountId?, dueAt?, contribution (amount + cadence)`. Reserved money is excluded from "free" money.

**JewelryItem**
`id, name, kind, metal, purity (22K|21K|18K|traditional|silver…), weightMg, stoneWeightMg?, makingChargeMinor?, purchasedAt?, purchasePriceMinor?, ownerId, location?, photos[], model3dRef?, nfcTagId?, notes`
**GoldRate** `date, metal, purity, perGramMinor` (manual entry first, optional fetch later). Value = weight × purity factor × rate.

**ImportBatch** `id, sourceApp, fileName, createdAt, counts` — makes every import undoable as a unit.

**SmsRule / SmsMessage** `senderId, patterns, accountId`; parsed messages become suggested transactions in the SMS inbox.

**Settings**
`themeMode (auto|light|dark), pureBlack, accent, iconStyle (classic|simple), ledgerLines, showPaisa, numberStyle (lakh|intl), moneyTabStyle (classic|modern), modernLayout (bento|stack|mixed), language (en|bn)`

---

## 6. Calculations and constants

**Number format.** Default is lakh grouping: `2,48,350`. Option for international `248,350`. Bangla digits optional. Use tabular figures everywhere amounts line up.

**Jewelry units** (Bangladesh convention; confirm against BAJUS before release):

- 1 vori (ভরি) = 16 ana = 11.664 g = 11,664 mg
- 1 ana = 6 rati = 0.729 g
- 1 rati = 0.1215 g
- 1 tola = 11.664 g (same as vori for this app)

Store mg; convert only for display and input. Round-trip tests are mandatory.

**Zakat reference** (screen is TBD; confirm rules with the user): nisab is commonly 7.5 tola gold (87.48 g) or 52.5 tola silver (612.36 g); rate 2.5%. Accounts and jewelry carry a `zakatable` flag.

**Derived values**

- `spendable` = bank + wallet + cash, excluding archived and excluded accounts.
- `money` (Money tab total) = spendable − credit-card dues.
- `reserved` = sum of goal and reserve balances. `free` = spendable − reserved.
- `netWorth` = money + savings + gold value + loans lent − loans borrowed.
- **Safe to spend today** (decided 2026-11-27): `dailyBudget = (free + spentToday − bills due before next income) / days until next income`, then `safeToday = max(0, dailyBudget − spentToday)`. `free` comes from current balances, which already include today's spending, so `spentToday` is added back to avoid counting it twice. The progress bar shows spent against the daily budget.

Design sample figures (for seeding and screenshots only): net worth ৳ 3,74,450; accounts ৳ 2,48,350; reserved ৳ 85,000; free ৳ 1,63,350; DPS ৳ 1,20,000; credit card −৳ 8,400 (min ৳ 840, due 28 Nov); Money tab ৳ 2,39,950; upcoming bills ৳ 3,150 (DESCO ৳ 2,150, Internet ৳ 1,000); overdue Mobile recharge ৳ 650.

---

## 7. Screens and behavior

Navigation: bottom capsule with **Plan / Home / Money** (active tab shows icon and full title, others icon only; a pill slides between tabs; Home is in the middle), a separate round **+** to its right. Money opens on a **Money | Assets** segmented switch.

**Today**
- Header: date-range pill (tap to filter by day or range), bell (unread dot), arrow-down that opens the **menu sheet**.
- Hero card: **Safe to spend today** with progress bar and a stat row (Balance, Reserved, Free). With a multi-day range it becomes **Total balance** instead.
- Two cards: **Income** and **Expenses** for the selected range; a **cashflow** line appears for ranges.
- **Upcoming** (amber) and **Overdue** (red) bars. Each expands in place to its items with a Pay button.
- Ledger grouped by day. Rows: category chip, account chip, title, amount. Day total when all its rows are visible.
- **Hide amounts:** per-card. In hidden mode each card shows an eye icon and tapping a card reveals only that card. Day totals and cashflow appear only when all their parts are revealed.

**Menu sheet** (from the arrow): eight gradient tiles (Budgets, Loans, Jewelry, Insights, Categories, Planned, Import, Zakat), then Dark mode, Hide amounts, Currency, Language, All settings.

**Add flow**
1. **+** opens an arc of three actions around the button: Expense, Income, Transfer.
2. **Entry sheet:** round keypad with calculator (the result goes back with **Set**), account chips, type switch. Enter confirms the amount.
3. **Transaction details:** title, category (opens a category sheet), description, date and time, Repeat or plan, **Pay with** account chips, the amount (tap to go back to the keypad), and **Add expense**.
- **Quick-add bar** parses free text such as `bazar 1240 bkash` into amount, account and category.
- **Notepad:** lines like `title - price` or `12 x 13`, summed into one expense with the note as description. **Buying list:** title, quantity, price, converts to an expense.

**Plan**
- Two-tone day strip (weekday on a lighter top, date on a deeper block; selected day is crimson).
- Quick-action row: All, New list, then filter, help, close.
- Rows: tinted icon tile, title (and count like `4/8`), tags (type, time, amount), and a tap-to-pay circle (crimson tick when paid, red ring when overdue).
- Link to Budgets. **Planned** is the month view; **Schedule** creates payments.

**Money** (bank-related only)
- Summary with a **+** to the right of the amount (adds an account).
- **Box vs card depends on type and item count, not the type name.** Bank, wallets and cash are spendable and shown as boxes. Credit card, savings, loans and gold are stacked cards. A type with several items gets a wide box; one item gets a small box. A card bill due within 3 days gets its own box.
- No inner vertical scrolling. Stack peek is about 68px.
- **Modern** layouts: Bento, Stack, Mixed. **Classic** is a ledger list with ruled lines and a double red margin. Chosen in Customize.
- Account detail: correct balance, SMS-sender linking, exclude from totals, low-balance alert, archive, owner filter.

**Assets** (the second segment of the Money tab)
- Net worth with a **+** beside it (adds an asset), a Money shortcut row, wealth carousel (gold, jewelry), savings (DPS maturity), and loans.

**Other screens:** Budgets and goals, Insights (reached from the hero card), Categories, SMS inbox (swipe to accept or ignore), Due popup, Import, Backup, Jewelry list and detail (gram/tola/vori/ana/rati converter), Loans, Settings, **Customize**, update-needed sheet.

**Customize:** Theme (auto, light, dark), pure-black switch, category icon style (Classic solid tiles or Simple tinted tiles), accent color (4 main, 18 more), ledger lines, show paisa, number style, Money tab style and Modern layout.

---

## 8. Design system

Look: **Khata**. Warm ledger feel, minimal, consistent icon and font sizes. Base frame 390 × 844. Fonts: **Inter** and **Noto Sans Bengali**.

**Tokens**

| Token | Light | Dark |
|---|---|---|
| paper (ground) | `#FAF6F7` | `#0A0A0C` (pure black option `#000000`) |
| card | `#F2EBEE` | `#151518` |
| card2 / raised | `#E9E0E5` | `#1C1C20` |
| well (chips, circles) | `#EBE0E5` | `#26262B` |
| line | `#E9E1E6` | `#26262B` |
| edge (outlines) | `#DCCFD6` | `#2E2E33` |
| text | `#1B1B2F` | `#F4F1F2` |
| text2 | `#5B5B73` | `#A9A6AD` |
| primary (fills) | `#C9385A`, text on it `#FFFFFF` | `#C9385A`, text on it `#FFFFFF` |
| primaryText (accent text, icons) | `#B02A4B` | `#F48BA7` |
| accentSoft (tinted selected bg) | `#F3D6DE` | `#3A1621` |
| accentText (on accentSoft) | `#A02848` | `#F48BA7` |
| expense / overdue | `#B3261E` | `#FF7A70` |
| income / mint | `#2BD4A0` (text `#047857`) | `#3EE0AE` |
| upcoming (amber) | `#F5A524` | `#FFB547` |
| nav capsule | `#1B1B2F` | `#17171A` |
| nav active | pill `#3A1621`, label `#F48BA7` (same in both modes) | |

Hero and card gradients (135°): Budgets `#3A2FB8 → #6E5FF0`, Loans `#6CC0FA → #2E86D6`, Jewelry `#F8DB7E → #C8922A`, Insights `#1FCF9C → #5BF0CC`, Categories `#E6489A → #A3124F`, Planned `#FFB070 → #E8662C`, Import `#7B4BDB → #4B2A99`, Zakat `#D9483A → #F59A6B`. Today's hero card is a neutral dark gradient (`#1B1B2F → #77758A` light, `#1F1F24 → #43434D` dark).

**Type scale:** title 22/600; section heads 16/700; body 15–16; meta 12–13; tags 11/500 (the minimum); big amounts 36–48/800. Weights stay between 400 and 700 below 20px.

**Sizes:** icons 24 (nav, header), 20 (chips, buttons), 18 (row tiles). Day pills 42 × 53 with 5 gap. Plan quick-action chips 30 tall. Nav capsule: left 16, right 88, bottom 16, height 64. **+** button 64, circle, bottom-right. Add-menu arc: actions on a circle of radius 215 around the **+** center.

**Accessibility (non-negotiable):** touch targets at least 44; if a control looks smaller, pad its hit area. Text contrast at least 4.5:1 (the values above were checked). Real buttons and links, labels on icon-only buttons, never color alone.

---

## 9. Platform concerns

**Version manifest.** A static JSON the app fetches on launch (cached for offline):

```json
{ "latest": "1.4.0", "minSupported": "1.2.0", "blocked": ["1.3.1"],
  "notes": "…", "storeUrl": "…", "apkUrl": "…" }
```

Four states: `upToDate`, `optional`, `force`, `blocked`. Compare with `pub_semver`. A blocked or forced app still lets the user **export a backup**. Android uses in-app update; other channels use the update-needed sheet.

**Backup and import.**
- Backup format has its **own version number**, separate from app and database versions. Include migrations for old backups.
- Export: JSON plus photos in one archive, optionally password-encrypted. Also CSV export.
- Import uses an **adapter per source** (Ivy Wallet, Monefy, …) plus a **generic CSV column mapper**. Every import creates an `ImportBatch` that can be undone as a unit. Show a preview with duplicates flagged before committing.

**SMS (Android).** Parse bank and wallet SMS **on device only**. READ_SMS is a restricted permission on Google Play, so make SMS reading optional, explain it plainly, and provide a fallback (paste or share a message into the app). Never upload message text.

**Security.** SQLCipher-encrypted database, key in the platform keystore. Optional app lock (biometric or PIN). Hide-amounts and screenshot blocking on sensitive screens as settings. No third-party analytics by default.

---

## 10. Build order

1. **Scaffold.** Project, lints, localization, `design/tokens.dart` and theme (light, dark, pure black, accent), shared widgets (cards, chips, capsule nav, tinted tiles).
2. **Core ledger.** Drift schema and migrations, accounts, categories, transactions, `Money`, formatting. Today with the ledger, the add flow (Entry and Transaction details), account detail.
3. **Money and Assets tabs.** Box and card rules, Classic and Modern layouts, credit cards and due logic, savings, loans, net worth.
4. **Plan.** Planned payments, recurring schedules, local notifications, the due popup, Budgets.
5. **Speed entry.** Quick-add parser, Notepad, Buying list, calculator.
6. **Jewelry.** Units conversion, items, photos, gold rates and valuation, then 3D and NFC as stretch.
7. **Backup, import, versioning.** Backup format, adapters, undoable batches, manifest and update states.
8. **SMS inbox, Insights, Zakat, Customize polish, Bangla pass.**

Each step ends with tests passing and the screens matching the canvas in light and dark.

---

## 11. Testing

- Unit tests: `Money` arithmetic, lakh formatting, jewelry conversions (round trip), safe-to-spend, net worth, recurring next-due, quick-add parser, each import adapter with fixture files, backup migration.
- Provider tests with a fake `Clock`.
- Golden tests for Today, Money, Assets, Plan, Entry and Transaction details in light and dark.
- A seed script that loads the design sample figures from section 6.

---

## 12. Open items

- ~~Safe-to-spend formula~~ confirmed 2026-11-27 (see section 7 and docs/decisions.md).
- Hidden-amounts mode is only designed on Today; apply to Money and Assets.
- The Money tab "Arrange" feature (moving types between boxes and cards) was dropped; placement is by the tabs.
- Loans total differs between two design screens (Assets list shows +৳ 2,500; Classic shows +৳ 14,500 net with one person included). Define one rule when building the loans ledger.
- Zakat screen is not designed.
- Several screens are only drawn in the earlier v1 style (Import, Jewelry, Loans, update-needed sheet) and need v2 versions.
- The three small Plan quick-action buttons (filter, help, close) have no defined behavior yet.

---

## 13. Working agreements

- Design canvas: never change a screen in place. Each screen gets versions; the new version stays connected to the flow and the old one is kept but disconnected.
- Keep the UI simple and minimal, with consistent icon and font sizes.
- Do not copy code from GPL or LGPL reference apps. Take ideas only.
- Small, reviewable PRs. Each one states which screen or rule it implements.

---

## 14. Codebase status

Built and tested (143 tests, `flutter analyze` and `dart run tool/check_architecture.dart` passing):

- **Core & data**: `Money`, jewelry units, lakh and Bangla formatting, encrypted drift database (SQLCipher, key in platform keystore), accounts, categories and transactions with repositories, `AddTransaction`, safe-to-spend, net worth, quick-add and notepad parsers, version-manifest decisions, and `FileSettingsStore` JSON persistence.
- **Design & shell**: v2 light/dark tokens, tabular numerals, gradients, 3-tab capsule nav (**Plan**, **Home** in the middle, **Money** with **Money | Assets** segmented switch), inline nav labels by default plus a **Show nav label on selected** toggle (`navLabelSelectedOnly`).
- **Home (`TodayScreen`)**: date range picker, notifications bell badge, top `MenuSheet` (dark mode, iOS style, hide amounts, show nav label on selected, language switch), Safe-to-spend hero card, Income/Expense flow cards, scrollable expandable **Upcoming** / **Overdue** bars with pay dialog, and ledger grouped by day.
- **Add flow**: fan-arc `AddMenu`, keypad + calculator `EntrySheet`, `AddTransactionScreen` details + category picker modal.
- **Money & Assets**: horizontal wallet gradient cards, interactive stacked bank/credit card deck, Assets net worth hero, Wealth carousel, and Savings & loans rows.
- **Plan**: 10-day two-tone day strip, filter chips, tap-to-pay checklist items (`PlanItemsNotifier`, in-memory sample items), and Budgets summary row.

Stubbed on purpose, next in line:

| Piece | Where | Note |
|---|---|---|
| Transaction details (view/edit/delete) | none yet | Tapping a ledger row |
| Account detail, Money Classic toggle, Loans ledger | `assets_screen.dart` (TODOs) | Gold & loans are zero in net worth until built |
| Planned payments, budgets, goals (DB + sub-screens) | `plan_providers.dart` | UI uses in-memory sample items; Drift tables, `Budgets`, `Schedule`, `DuePopup` next |
| Speed entry UI (Quick-add bar, Notepad, Buying list) | `speed_entry/domain` | Parsers done; UI not wired |
| Jewelry CRUD & photos | `jewelry/domain` | Entity done; DB table, screens & valuation next |
| Insights & health score | none yet | Domain + `Health` screen |
| Full Settings & Customize screens, app lock | `menu_sheet.dart` | Quick toggles in menu sheet; dedicated screens & PIN/biometric next |
| Import adapters, backup writer, Update UI | `import_export/domain`, `update/domain` | Interfaces & decision logic done |
| SMS inbox | none yet | See section 9 |
| Golden tests & full Bangla pass | `test/` | Unit & widget tests pass; golden snapshots pending |

---

## Agent skills

Configuration for Matt Pocock's engineering skills (`docs/agents/`):

- **Issue tracker**: Local markdown files in `.scratch/issues/` (see [`docs/agents/issue-tracker.md`](./docs/agents/issue-tracker.md))
- **Triage labels**: Canonical vocabulary (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`) (see [`docs/agents/triage-labels.md`](./docs/agents/triage-labels.md))
- **Domain docs**: Glossary at [`docs/GLOSSARY.md`](./docs/GLOSSARY.md), decision log / ADRs at [`docs/decisions.md`](./docs/decisions.md) (see [`docs/agents/domain.md`](./docs/agents/domain.md))
