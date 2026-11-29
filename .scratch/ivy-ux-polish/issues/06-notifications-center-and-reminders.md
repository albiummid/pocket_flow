# 06: In-app Notifications center & persisted reminder/auto-backup state

**What to build:** Persist planned-payment reminder offsets (`remindOffsets`) and auto-backup settings (`autoBackup`, `backupFrequency`, `lastBackupAt`), create a dedicated `/notifications` screen aggregating due/overdue bills, near/over-budget categories, pending SMS inbox items, and backup reminders, and wire all notification bell icons across the app to open it.

**Blocked by:** 03: Anchored top sheet & 2-tab shell with Classic/Modern navbar modes

**Status:** ready-for-agent

- [ ] `PlannedPayment` persists selected reminder offsets (`at due time`, `1 hour before`, `1 day before`) across app restarts.
- [ ] `AppSettings` persists `autoBackup`, `backupFrequency`, and `lastBackupAt`.
- [ ] A `/notifications` screen aggregates: (1) due/overdue planned payments honoring reminder offsets, (2) categories near or over budget, (3) pending SMS inbox items, and (4) overdue backup reminders when auto-backup is enabled.
- [ ] Tapping any item in Notifications navigates to or opens the relevant action (e.g., due payment popup, budgets, SMS inbox, or backup).
- [ ] Notification bell icons in Home, Money, and Plan navigate to `/notifications` and show a badge dot only when at least one active notification exists.
- [ ] Unit and widget tests verify notification aggregation against a fixed `Clock` and bell navigation to `/notifications`.
