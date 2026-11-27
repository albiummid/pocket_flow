import 'package:flutter/services.dart';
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
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Backup and data screen (`/backup`), matching `Backup.dc.html`.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _autoBackup = true;
  bool _encryptWithPassword = false;
  bool _daily = true;
  DateTime? _lastBackupAt;
  String? _lastBackupPayload;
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
      final now = ref.read(clockProvider).now();
      setState(() {
        _lastBackupAt = now;
        _lastBackupPayload = jsonText;
      });
      await Clipboard.setData(ClipboardData(text: jsonText));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.backupCreatedDone(jsonText.length))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showRestoreDialog() async {
    final l10n = AppLocalizations.of(context);
    final count = await showAppDialog<int>(
      context: context,
      builder: (_) => _RestoreBackupDialog(
        initialJson: _lastBackupPayload ?? '',
        onRestore: (jsonText, password) async {
          final counts = await ref
              .read(backupRepositoryProvider)
              .restoreBackupJson(jsonText, password: password);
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
    final l10n = AppLocalizations.of(context);
    final csv = await ref
        .read(backupRepositoryProvider)
        .exportTransactionsCsv();
    if (!mounted) return;
    await showAppDialog<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.backupExportCsv, style: ctx.type.title),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: ctx.colors.card,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  csv,
                  maxLines: 8,
                  overflow: TextOverflow.ellipsis,
                  style: ctx.type.label.copyWith(color: ctx.colors.text),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  FilledButton(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: csv));
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    },
                    child: Text(l10n.closeAction),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<String?> _askPassword(BuildContext context) {
    return showAppDialog<String>(
      context: context,
      builder: (_) => const _PasswordDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final fmt = ref.watch(amountFormatProvider);
    final locale = Localizations.localeOf(context).toString();
    final lastTimeText = _lastBackupAt == null
        ? l10n.backupNever
        : () {
            final s = DateFormat(
              'd MMM, h:mm a',
              locale,
            ).format(_lastBackupAt!);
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
                      if (_lastBackupPayload != null) ...[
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
                          value: _autoBackup,
                          onChanged: (v) => setState(() => _autoBackup = v),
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
                                      selected: _daily,
                                      onTap: () =>
                                          setState(() => _daily = true),
                                    ),
                                    _FreqOption(
                                      label: l10n.backupWeekly,
                                      selected: !_daily,
                                      onTap: () =>
                                          setState(() => _daily = false),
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
  const _RestoreBackupDialog({
    required this.initialJson,
    required this.onRestore,
  });

  final String initialJson;
  final Future<int> Function(String jsonText, String password) onRestore;

  @override
  State<_RestoreBackupDialog> createState() => _RestoreBackupDialogState();
}

class _RestoreBackupDialogState extends State<_RestoreBackupDialog> {
  late final TextEditingController _jsonCtrl = TextEditingController(
    text: widget.initialJson,
  );
  final _passCtrl = TextEditingController();
  String? _err;

  @override
  void dispose() {
    _jsonCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.backupRestoreFile, style: context.type.title),
            const SizedBox(height: 10),
            TextField(
              controller: _jsonCtrl,
              maxLines: 4,
              decoration: InputDecoration(labelText: l10n.backupPasteJsonHint),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _passCtrl,
              obscureText: true,
              decoration: InputDecoration(labelText: l10n.backupPasswordHint),
            ),
            if (_err != null) ...[
              const SizedBox(height: 8),
              Text(
                _err!,
                style: context.type.meta.copyWith(
                  color: context.colors.expense,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.cancelAction),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () async {
                    try {
                      final count = await widget.onRestore(
                        _jsonCtrl.text.trim(),
                        _passCtrl.text,
                      );
                      if (context.mounted) {
                        Navigator.of(context).pop(count);
                      }
                    } on Object {
                      if (mounted) {
                        setState(() => _err = l10n.backupErrorInvalid);
                      }
                    }
                  },
                  child: Text(l10n.backupRestore),
                ),
              ],
            ),
          ],
        ),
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
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.backupEncryptLabel, style: context.type.title),
          const SizedBox(height: 10),
          TextField(
            controller: _ctrl,
            obscureText: true,
            autofocus: true,
            decoration: InputDecoration(labelText: l10n.backupPasswordHint),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.cancelAction),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(_ctrl.text),
                child: Text(l10n.save),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
