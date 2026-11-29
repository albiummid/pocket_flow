# 05: Plan screen interactive controls & zero "Coming soon" stubs

**What to build:** Replace all remaining `"Coming soon"` snackbars and non-wired UI controls across the app with working behavior: interactive Plan search, 10-day pill date filtering, `All`/`Clear` reset, Filter sheet, and Help/Hints guide sheet; tappable transaction kind pill on Add Transaction; tappable Currency picker sheet in Menu and Settings; cleaned-up Assets screen without static zeroed Diamond/Bronze placeholders and with tappable Gold rate and Savings rows; and working `ledgerLines` Khata ruled lines with the unused `modernLayout` setting removed.

**Blocked by:** None (can start immediately)

**Status:** ready-for-agent

- [ ] Zero `"Coming soon"` snackbars remain in the codebase.
- [ ] Plan screen Search filters planned payments live; tapping a day pill filters by that date; Filter opens a filter sheet (All, Expense, Income, Overdue, Upcoming); `All` and `Clear` reset active filters; Help/Hints opens a Plan guide sheet.
- [ ] Tapping the kind pill on Add Transaction switches between Expense, Income, and Transfer.
- [ ] Tapping the Currency row in Menu or Settings opens a currency picker bottom sheet that updates `baseCurrencyCode`.
- [ ] Assets screen removes static `0`-value Diamond/Bronze placeholder cards, opens the Gold Rates sheet when tapping the Gold rate timestamp, and navigates to account details when tapping Savings rows.
- [ ] `ledgerLines` renders subtle horizontal Khata ruled lines in Today/ledger lists when enabled, and the unused `modernLayout` setting is removed from Customize and `AppSettings`.
- [ ] Widget tests cover Plan filtering/search/reset, kind pill switching, currency selection, and `ledgerLines` rendering.
