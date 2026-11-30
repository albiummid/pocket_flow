import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/app_sheet.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/update/domain/update_decision.dart';
import 'package:pocket_flow/features/update/domain/version_manifest.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the update-needed modal sheet (`Update.dc.html` in Khata style).
///
/// Even when [decision] blocks usage (`force` or `blocked`), the user can
/// always tap `Export backup` to take their data out.
Future<void> showUpdateSheet(
  BuildContext context, {
  required VersionManifest manifest,
  required UpdateDecision decision,
}) {
  return showAppSheet<void>(
    context: context,
    builder: (_) => PopScope(
      canPop: decision.canUseApp,
      child: UpdateSheet(manifest: manifest, decision: decision),
    ),
  );
}

class UpdateSheet extends ConsumerStatefulWidget {
  const UpdateSheet({
    super.key,
    required this.manifest,
    required this.decision,
  });

  final VersionManifest manifest;
  final UpdateDecision decision;

  @override
  ConsumerState<UpdateSheet> createState() => _UpdateSheetState();
}

class _UpdateSheetState extends ConsumerState<UpdateSheet> {
  bool _downloading = false;
  double _progress = 0;

  Future<void> _installUpdate() async {
    if (_downloading) return;
    final apkUrl = widget.manifest.apkUrl;
    final storeUrl = widget.manifest.storeUrl;

    if (defaultTargetPlatform == TargetPlatform.android && apkUrl != null) {
      setState(() {
        _downloading = true;
        _progress = 0;
      });
      try {
        await ref
            .read(releaseFetcherProvider)
            .downloadAndInstallApk(
              apkUrl,
              expectedSha256: widget.manifest.apkSha256,
              onProgress: (p) {
                if (mounted) setState(() => _progress = p);
              },
            );
      } on Object catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Update failed: $error')),
          );
        }
        if (storeUrl != null) {
          await launchUrl(
            Uri.parse(storeUrl),
            mode: LaunchMode.externalApplication,
          );
        }
      } finally {
        if (mounted) setState(() => _downloading = false);
      }
      return;
    }

    if (storeUrl != null) {
      await launchUrl(
        Uri.parse(storeUrl),
        mode: LaunchMode.externalApplication,
      );
    } else if (mounted && widget.decision.canUseApp) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;

    final title = switch (widget.decision.state) {
      UpdateState.blocked => l10n.updateBlockedTitle,
      UpdateState.force => l10n.updateRequiredTitle,
      _ => l10n.updateOptionalTitle,
    };

    final noteLines = widget.manifest.notes
        .split('\n')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 22),
      child: Semantics(
        label: title,
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: c.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: AppIconView(
                      AppIcon.arrowDown,
                      size: AppIconSize.nav,
                      color: c.onPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: context.type.title.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (widget.decision.canUseApp)
                  IconButton(
                    tooltip: l10n.updateLaterAction,
                    onPressed: _downloading
                        ? null
                        : () => Navigator.of(context).pop(),
                    icon: AppIconView(
                      AppIcon.close,
                      size: AppIconSize.control,
                      color: c.text2,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              l10n.updateRequiredBody,
              style: context.type.meta.copyWith(fontSize: 14, height: 1.45),
            ),
            if (noteLines.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                l10n.updateWhatsNew,
                style: context.type.section.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              for (final line in noteLines)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: c.income,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: AppIconView(
                            AppIcon.check,
                            size: 12,
                            color: c.onIncome,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          line,
                          style: context.type.meta.copyWith(
                            fontSize: 14,
                            color: c.text,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            if (_downloading) ...[
              const SizedBox(height: 8),
              Text(
                _progress > 0
                    ? '${l10n.updateDownloading} ${(_progress * 100).round()}%'
                    : l10n.updateDownloading,
                style: context.type.meta,
              ),
              const SizedBox(height: 6),
              LinearProgressIndicator(
                value: _progress > 0 ? _progress : null,
                color: c.primary,
                backgroundColor: c.well,
                minHeight: 6,
                borderRadius: BorderRadius.circular(999),
              ),
              const SizedBox(height: 8),
            ] else ...[
              const SizedBox(height: 6),
              Text(
                l10n.updateSafeNote,
                style: context.type.meta.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    button: true,
                    label: l10n.exportBackup,
                    excludeSemantics: true,
                    child: Pressable(
                      radius: 26,
                      onTap: () {
                        final router = GoRouter.of(context);
                        Navigator.of(context).pop();
                        router.push('/backup');
                      },
                      child: Container(
                        height: 52,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: c.card,
                          borderRadius: BorderRadius.circular(26),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          l10n.exportBackup,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.type.section.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: Semantics(
                    button: true,
                    label: l10n.updateInstallAction,
                    excludeSemantics: true,
                    child: Pressable(
                      radius: 26,
                      effectColor: c.onPrimary,
                      onTap: _downloading ? null : _installUpdate,
                      child: Container(
                        height: 52,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: _downloading
                              ? c.primary.withValues(alpha: 0.6)
                              : c.primary,
                          borderRadius: BorderRadius.circular(26),
                        ),
                        alignment: Alignment.center,
                        child: _downloading
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: c.onPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      _progress > 0
                                          ? '${(_progress * 100).round()}%'
                                          : l10n.updateDownloading,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.type.section.copyWith(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: c.onPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : Text(
                                l10n.updateInstallAction,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.type.section.copyWith(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: c.onPrimary,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
