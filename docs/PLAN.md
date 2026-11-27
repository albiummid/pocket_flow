# Build plan

Phases expand §10 of [finance-companion-context.md](finance-companion-context.md). Work one phase at a time. Tick items as they merge. Design files are under `reference/Finance Companion — Screens-project/v2/` unless noted; every screen must match both the light and the `*Dark` file.

Each phase is done when:
- `flutter analyze` is clean and `flutter test` passes,
- its screens match the canvas in light and dark (goldens committed),
- decisions made along the way are in [decisions.md](decisions.md).

---

## Phase 0 — Scaffold and design system

Goal: a running app shell with the Khata look, and the core value types every later phase depends on.

- [ ] `flutter create --org <org> --project-name pocket_flow --platforms android,ios .`
- [ ] Lints: `very_good_analysis`, `strict-casts`, `strict-inference`, `strict-raw-types`
- [ ] Folder skeleton from CLAUDE.md "Layout"
- [ ] Localization: `l10n.yaml`, `app_en.arb`, `app_bn.arb`, language switch provider
- [ ] Fonts: Inter, Noto Sans Bengali (bundled, not fetched at runtime)
- [ ] `design/tokens.dart`: every color in §8 (light/dark/pure black), the 8 menu gradients + Today hero gradient, type scale, icon and component sizes
- [ ] `design/theme.dart`: light, dark, pure-black; accent crimson `#C9385A` default, indigo selectable; tabular figures for amounts
- [ ] Shared widgets: card, chip, tinted icon tile (classic/simple), gradient tile, amount text (respects hide-amounts, paisa, number style), section header, bottom sheet scaffold
- [ ] Capsule bottom nav (Today / Plan / Money; active shows label; Assets is a segment inside Money) + separate round **+** (64) per §8 sizes
- [ ] `go_router` shell with placeholder tab screens
- [ ] `core/money.dart` (`Money`, `ExchangeRate`), `core/clock.dart`, `core/result.dart`
- [ ] `core/formatting.dart`: lakh `2,48,350` and international grouping, ৳ symbol, optional paisa, optional Bangla digits

Tests: Money arithmetic and currency mismatch errors; formatting (lakh, intl, negative, paisa, Bangla digits); shell goldens light/dark.

Exit: app launches on Android, tabs switch, tokens drive every color in the shell.

---

## Phase 1 — Core ledger

Goal: record real transactions and see them on Today.

- [ ] drift database with SQLCipher; key generated once, stored via `flutter_secure_storage`
- [ ] Schema v1 + migration test harness (`drift_dev schema dump` + generated migration tests)
- [ ] Tables and repos: `accounts`, `categories` (seeded en/bn defaults), `transactions`, `settings`
- [ ] Use cases: add/edit/delete expense, income, transfer (one DB transaction each); account balances
- [ ] Today (`Today`, `TodayDark`): header with date-range pill, bell, menu arrow; hero **Safe to spend today** (→ **Total balance** for a range); Income and Expenses cards; cashflow line for ranges; ledger grouped by day with day totals
- [ ] Add flow: `AddMenu` arc (Expense / Income / Transfer, radius 215) → `EntrySheet` keypad with account chips and type switch → `CalcSheet` (Set returns result) → `TransactionDetails` (title, category sheet, description, date/time, Pay with, amount back to keypad)
- [ ] `AccountDetail` basics: balance, correct balance, archive, exclude from totals
- [ ] Seed command loading the §6 sample figures (debug builds only)

Tests: transfer atomicity (failure mid-write leaves balances unchanged); safe-to-spend use case with fake `Clock`; Today, EntrySheet, TransactionDetails goldens.

---

## Phase 2 — Money and Assets tabs

Goal: every money source in one place, and net worth.

- [ ] Account types: bank, wallet (bKash/Nagad/Rocket/other), cash, credit card (limit, statement day, due day, min-due rule), savings/DPS (maturity, installment), gold
- [ ] Owners (Household, Self, Wife, Mother) and owner filter
- [ ] Derived values use cases: `spendable`, `money`, `reserved`, `free`, `netWorth` (§6)
- [ ] Money tab Modern (`Money`): box vs card by type and item count; credit-card bill due within 3 days gets its own box; stack peek ~68px; no inner vertical scroll; **+** beside total adds account
- [ ] Modern layouts Bento / Stack / Mixed
- [ ] Money tab Classic (`MoneyClassic`): ruled ledger, double red margin
- [ ] Loans ledger (person, lent/borrowed, payments) — resolve the loans-total open item first
- [ ] Assets tab (`MoneyAssets`, `MoneyClassicAssets`): net worth + **+**, Money shortcut, wealth carousel, savings, loans
- [ ] Hide amounts per card on Today (`TodayHidden`), Money and Assets; totals shown only when all parts are revealed
- [ ] Menu sheet (`TopSheet`): 8 gradient tiles + Dark mode, Hide amounts, Currency, Language, All settings
- [ ] Account detail: SMS-sender list, low-balance threshold, owner

Tests: derived values against §6 sample figures (net worth ৳ 3,74,450; Money tab ৳ 2,39,950; free ৳ 1,63,350); box/card placement rules; Money (both styles) and Assets goldens.

---

## Phase 3 — Plan and budgets

Goal: bills and goals that remind and record themselves.

- [ ] `PlannedPayment` (once / weekly / monthly + day), next-due computation, status upcoming/overdue/paid, autoRecord
- [ ] Plan tab (`Plan`): two-tone day strip, quick-action row, rows with tap-to-pay circle
- [ ] Planned month view (`Planned`) and Schedule screen (`Schedule`)
- [ ] `workmanager` job + `flutter_local_notifications`
- [ ] Due popup (`DuePopup`): Pay, Change amount, Remind later
- [ ] Credit-card bills due within 3 days surface as planned items
- [ ] Today: Upcoming (amber) and Overdue (red) bars that expand in place with Pay
- [ ] Safe-to-spend now subtracts bills due before next income
- [ ] Budgets and goals/reserves (`Budgets`): overall and per-category monthly limits; reserved money excluded from free

Tests: recurrence next-due across month ends and leap years with fake `Clock`; overdue transitions; Plan and Budgets goldens.

---

## Phase 4 — Speed entry

- [ ] Quick-add parser: `bazar 1240 bkash` → amount, account, category (en + bn keywords, Bangla digits)
- [ ] Quick-add bar (`QuickAdd`)
- [ ] Notepad (`Notepad`): `title - price` and `12 x 13` lines summed live → `NoteSave` creates one expense with the note as description
- [ ] Buying list (`BuyingList`): title, quantity, price, tick items → converts to an expense

Tests: table-driven parser tests (ambiguous amounts, unknown account, Bangla input); notepad line evaluator.

---

## Phase 5 — Jewelry

- [ ] `core/units.dart`: gram, tola, vori, ana, rati ↔ mg using §6 constants
- [ ] JewelryItem + GoldRate tables; manual gold rate entry per metal/purity
- [ ] Valuation: weight × purity factor × rate
- [ ] Jewelry list and detail in Khata style (v1 reference: root `Jewelry.dc.html`, `JewelryDetail.dc.html`), unit converter, photos via `image_picker`
- [ ] Jewelry value feeds the Assets wealth carousel and net worth
- [ ] Stretch: 3D model view, NFC tag (`nfc_manager`)

Tests: round-trip conversions for every unit pair (mandatory); valuation per purity.

---

## Phase 6 — Backup, import, versioning

- [ ] Backup format with its own version number; JSON + photos in one archive; optional password encryption
- [ ] Backup migrations for older backup versions
- [ ] CSV export
- [ ] Backup screen (`Backup`)
- [ ] Import: adapter interface; Ivy Wallet and Monefy adapters; generic CSV column mapper
- [ ] Import preview with duplicates flagged; every import is an `ImportBatch` undoable as a unit
- [ ] Import screen in Khata style (v1 reference: root `Import.dc.html`)
- [ ] Version manifest fetch on launch, cached offline; states `upToDate | optional | force | blocked` via `pub_semver`
- [ ] Update-needed sheet in Khata style (v1 reference: root `Update.dc.html`); `in_app_update` on Android; export backup allowed when forced or blocked

Tests: each adapter with fixture files; backup round trip and migration; manifest state table.

---

## Phase 7 — SMS, Insights, Zakat, polish

- [ ] SMS parsing on device; READ_SMS optional with plain explanation; paste/share fallback
- [ ] SMS inbox (`SmsInbox`): swipe to accept or ignore, sender → account linking
- [ ] Insights (`Insights`), reached from the hero card
- [ ] Categories management (`Categories`)
- [ ] Zakat screen (needs design + rules confirmed; nisab and 2.5% per §6; `zakatable` flags)
- [ ] Settings (`Settings`) and Customize (`Customize`) complete: theme, pure black, icon style, accent (4 + 18), ledger lines, show paisa, number style, Money tab style and layout
- [ ] App lock (biometric/PIN), screenshot blocking on sensitive screens
- [ ] Full Bangla pass and accessibility audit (targets, contrast, semantics)

Tests: SMS parser per bank/wallet with fixture messages; remaining goldens.

---

## Open items

From §12. Decide by the phase listed and record in [decisions.md](decisions.md).

| Item | Decide by |
|---|---|
| Safe-to-spend formula (proposed in §6) — confirm | Phase 1 (basic), Phase 3 (with bills) |
| Hide-amounts on Money and Assets (only designed on Today) | Phase 2 |
| Loans total differs between Assets (+৳ 2,500) and Classic (+৳ 14,500) — define one rule | Phase 2 |
| Money "Arrange" feature dropped; placement by type tabs | Phase 2 (confirm no UI for it) |
| Plan quick-action buttons (filter, help, close) have no behavior | Phase 3 |
| v2 designs missing for Import, Jewelry, Loans, Update sheet | Before Phase 2 (Loans), 5, 6 |
| Zakat screen not designed; rules to confirm with user | Phase 7 |
