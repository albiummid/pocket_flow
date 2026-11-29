import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/app_sheet.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/import_export/presentation/import_export_providers.dart';
import 'package:pocket_flow/features/settings/domain/app_settings.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Backup and data screen (`/backup`), matching `Backup.dc.html`.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _encryptWithPassword = false;
  bool _hasExported = false;
  bool _busy = false;

  Future<void> _runBackup() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    String? password;
    if (_encryptWithPassword) {
      password = await _askPassword(context);
      if (password == null || !mounted) return;
    }
    setState(() => _busy = true);
    try {
      final jsonText = await ref
          .read(backupRepositoryProvider)
          .exportBackupJson(password: password);
      if (!mounted) return;
      final savedPath = await ref
          .read(filePortabilityProvider)
          .saveTextFile(
            fileName: 'pocket_flow_backup.json',
            content: jsonText,
            mimeType: 'application/json',
          );
      if (!mounted || savedPath == null) return;
      final now = ref.read(clockProvider).now();
      await ref
          .read(settingsProvider.notifier)
          .change((s) => s.copyWith(lastBackupAt: now));
      if (!mounted) return;
      setState(() => _hasExported = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.backupCreatedDone(jsonText.length))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showRestoreDialog() async {
    final l10n = AppLocalizations.of(context);
    final picked = await ref
        .read(filePortabilityProvider)
        .pickTextFile(extensions: const ['json']);
    if (picked == null || !mounted) return;

    final count = await showAppSheet<int>(
      context: context,
      builder: (_) => _RestoreBackupDialog(
        fileName: picked.name,
        onRestore: (password) async {
          final counts = await ref
              .read(backupRepositoryProvider)
              .restoreBackupJson(picked.content, password: password);
          return counts['transactions'] ?? 0;
        },
      ),
    );

    if (count != null && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.backupRestoredCount(count))));
    }
  }

  Future<void> _exportCsv() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final csv = await ref
          .read(backupRepositoryProvider)
          .exportTransactionsCsv();
      await ref
          .read(filePortabilityProvider)
          .saveTextFile(
            fileName: 'pocket_flow_transactions.csv',
            content: csv,
            mimeType: 'text/csv',
          );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _askPassword(BuildContext context) {
    return showAppSheet<String>(
      context: context,
      builder: (_) => const _PasswordDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final settings = ref.watch(currentSettingsProvider);
    final fmt = ref.watch(amountFormatProvider);
    final locale = Localizations.localeOf(context).toString();
    final lastBackupAt = settings.lastBackupAt;
    final lastTimeText = lastBackupAt == null
        ? l10n.backupNever
        : () {
            final s = DateFormat('d MMM, h:mm a', locale).format(lastBackupAt);
            return fmt.bangla ? toBanglaDigits(s) : s;
          }();

    return Scaffold(
      backgroundColor: c.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Row(
                children: [
                  Semantics(
                    button: true,
                    label: l10n.backAction,
                    excludeSemantics: true,
                    child: Pressable(
                      radius: 12,
                      onTap: () => context.pop(),
                      child: Container(
                        width: kMinTapTarget,
                        height: kMinTapTarget,
                        decoration: BoxDecoration(
                          color: c.card,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: AppIconView(
                            AppIcon.back,
                            size: AppIconSize.control,
                            color: c.text,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.backupTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.type.title.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 32),
                children: [
                  Column(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: c.card,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Center(
                          child: AppIconView(
                            AppIcon.backup,
                            size: 32,
                            color: c.primaryText,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.backupLastLabel,
                        style: context.type.meta.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        lastTimeText,
                        style: context.type.section.copyWith(fontSize: 16),
                      ),
                      if (_hasExported) ...[
                        const SizedBox(height: 2),
                        Text(
                          l10n.backupLocalEncrypted,
                          style: context.type.label.copyWith(
                            color: c.incomeText,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          button: true,
                          label: l10n.backupNow,
                          excludeSemantics: true,
                          child: Pressable(
                            radius: 14,
                            effectColor: c.onPrimary,
                            onTap: _busy ? null : _runBackup,
                            child: Container(
                              height: 50,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              decoration: BoxDecoration(
                                color: c.primary,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                l10n.backupNow,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.type.section.copyWith(
                                  fontSize: 14,
                                  color: c.onPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Semantics(
                          button: true,
                          label: l10n.backupRestore,
                          excludeSemantics: true,
                          child: Pressable(
                            radius: 14,
                            onTap: _busy ? null : _showRestoreDialog,
                            child: Container(
                              height: 50,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color: c.primary, width: 2),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                l10n.backupRestore,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.type.section.copyWith(
                                  fontSize: 14,
                                  color: c.primaryText,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: c.line)),
                    ),
                    child: Column(
                      children: [
                        _BackupToggleRow(
                          title: l10n.backupAutoLabel,
                          subtitle: l10n.backupAutoSub,
                          value: settings.autoBackup,
                          onChanged: (v) => ref
                              .read(settingsProvider.notifier)
                              .change((s) => s.copyWith(autoBackup: v)),
                        ),
                        _BackupToggleRow(
                          title: l10n.backupEncryptLabel,
                          subtitle: l10n.backupEncryptSub,
                          value: _encryptWithPassword,
                          onChanged: (v) =>
                              setState(() => _encryptWithPassword = v),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            border: Border(bottom: BorderSide(color: c.line)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.backupFrequencyLabel,
                                  style: context.type.section.copyWith(
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: c.card,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _FreqOption(
                                      label: l10n.backupDaily,
                                      selected:
                                          settings.backupFrequency ==
                                          BackupFrequency.daily,
                                      onTap: () => ref
                                          .read(settingsProvider.notifier)
                                          .change(
                                            (s) => s.copyWith(
                                              backupFrequency:
                                                  BackupFrequency.daily,
                                            ),
                                          ),
                                    ),
                                    _FreqOption(
                                      label: l10n.backupWeekly,
                                      selected:
                                          settings.backupFrequency ==
                                          BackupFrequency.weekly,
                                      onTap: () => ref
                                          .read(settingsProvider.notifier)
                                          .change(
                                            (s) => s.copyWith(
                                              backupFrequency:
                                                  BackupFrequency.weekly,
                                            ),
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.backupFilesHeader,
                    style: context.type.meta.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  _BackupFileRow(
                    icon: AppIcon.backup,
                    title: l10n.backupSaveFile,
                    subtitle: l10n.backupSaveFileSub,
                    onTap: _runBackup,
                  ),
                  _BackupFileRow(
                    icon: AppIcon.repeat,
                    title: l10n.backupRestoreFile,
                    subtitle: l10n.backupRestoreFileSub,
                    onTap: _showRestoreDialog,
                  ),
                  _BackupFileRow(
                    icon: AppIcon.arrowDown,
                    title: l10n.backupImportOther,
                    subtitle: l10n.backupImportOtherSub,
                    onTap: () => context.push('/import'),
                  ),
                  _BackupFileRow(
                    icon: AppIcon.arrowUp,
                    title: l10n.backupExportCsv,
                    subtitle: l10n.backupExportCsvSub,
                    onTap: _exportCsv,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BackupToggleRow extends StatelessWidget {
  const _BackupToggleRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      toggled: value,
      label: title,
      excludeSemantics: true,
      child: Pressable(
        radius: 8,
        onTap: () => onChanged(!value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.line)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.type.section.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(subtitle, style: context.type.label),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 48,
                height: 30,
                padding: const EdgeInsets.all(3),
                alignment: value
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                decoration: BoxDecoration(
                  color: value ? c.primary : c.line,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: c.onPrimary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FreqOption extends StatelessWidget {
  const _FreqOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      radius: 8,
      onTap: onTap,
      child: Container(
        height: 30,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? c.paper : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: context.type.label.copyWith(
            color: selected ? c.text : c.text2,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _BackupFileRow extends StatelessWidget {
  const _BackupFileRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final AppIcon icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: title,
      excludeSemantics: true,
      child: Pressable(
        radius: 10,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.line)),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: c.card,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: AppIconView(icon, size: 18, color: c.primaryText),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.type.section.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 1),
                    Text(subtitle, style: context.type.label),
                  ],
                ),
              ),
              AppIconView(AppIcon.chevronRight, size: 16, color: c.text2),
            ],
          ),
        ),
      ),
    );
  }
}

class _RestoreBackupDialog extends StatefulWidget {
  const _RestoreBackupDialog({required this.fileName, required this.onRestore});

  final String fileName;
  final Future<int> Function(String password) onRestore;

  @override
  State<_RestoreBackupDialog> createState() => _RestoreBackupDialogState();
}

class _RestoreBackupDialogState extends State<_RestoreBackupDialog> {
  final _passCtrl = TextEditingController();
  String? _err;

  @override
  void dispose() {
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    try {
      final count = await widget.onRestore(_passCtrl.text);
      if (mounted) {
        Navigator.of(context).pop(count);
      }
    } on Object {
      if (mounted) {
        setState(() => _err = l10n.backupErrorInvalid);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IvySheetBody(
      title: l10n.backupRestoreFile,
      closeLabel: l10n.closeAction,
      ctaLabel: l10n.backupRestore,
      onCta: _submit,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.colors.card,
              borderRadius: BorderRadius.circular(AppRadius.card),
            ),
            child: Text(
              widget.fileName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.type.section.copyWith(fontSize: 15),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _passCtrl,
            obscureText: true,
            decoration: InputDecoration(labelText: l10n.backupPasswordHint),
          ),
          if (_err != null) ...[
            const SizedBox(height: 8),
            Text(
              _err!,
              style: context.type.meta.copyWith(color: context.colors.expense),
            ),
          ],
        ],
      ),
    );
  }
}

class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog();

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IvySheetBody(
      title: l10n.backupEncryptLabel,
      closeLabel: l10n.closeAction,
      ctaLabel: l10n.save,
      onCta: () => Navigator.of(context).pop(_ctrl.text),
      child: TextField(
        controller: _ctrl,
        obscureText: true,
        autofocus: true,
        decoration: InputDecoration(labelText: l10n.backupPasswordHint),
      ),
    );
  }
}
