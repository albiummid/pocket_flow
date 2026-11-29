# 07: Native file-based JSON backup & CSV import/export

**What to build:** Replace clipboard copying and multi-line paste text fields in Backup and CSV Import with native file picking (`.json` and `.csv`) and native file export/sharing via `file_picker` and `share_plus` behind a testable platform adapter seam, updating `lastBackupAt` whenever a backup is exported.

**Blocked by:** 06: In-app Notifications center & persisted reminder/auto-backup state

**Status:** ready-for-agent

- [ ] Exporting a JSON backup or CSV transaction export writes a named file and opens the native share sheet / save-to-device flow instead of relying solely on clipboard copy.
- [ ] Restoring a JSON backup and importing a CSV statement open a native file picker filtered to `.json` / `.csv` files and pass the file contents into the existing restore/import pipeline.
- [ ] Exporting a JSON backup updates `lastBackupAt` in `AppSettings` so backup reminders in Notifications clear.
- [ ] File picking and sharing are abstracted behind an injectable adapter seam so unit/widget tests verify JSON backup/restore and CSV import/export round-trips without platform channels.
