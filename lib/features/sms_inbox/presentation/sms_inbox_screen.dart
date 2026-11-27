import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/core/formatting.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/category_palette.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/app_sheet.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/accounts/presentation/account_providers.dart';
import 'package:pocket_flow/features/categories/domain/category.dart';
import 'package:pocket_flow/features/categories/presentation/category_providers.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/sms_inbox/presentation/sms_providers.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// On-device SMS inbox screen (`/sms-inbox`), matching `SmsInbox.dc.html`.
class SmsInboxScreen extends ConsumerWidget {
  const SmsInboxScreen({super.key});

  Future<void> _showPasteDialog(BuildContext context, WidgetRef ref) async {
    await showAppDialog<void>(
      context: context,
      builder: (_) => _PasteSmsDialog(
        onSubmit: ({required sender, required body}) => ref
            .read(smsInboxProvider.notifier)
            .addFromText(sender: sender, body: body),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final fmt = ref.watch(amountFormatProvider);
    final bangla = fmt.bangla;
    final items = ref.watch(smsInboxProvider);
    final accounts = ref.watch(accountsProvider).value ?? const <Account>[];
    final categories = {
      for (final k in ref.watch(categoriesProvider).value ?? const <Category>[])
        k.id: k,
    };
    final locale = Localizations.localeOf(context).toString();

    final current = items.isNotEmpty ? items.first : null;
    final senderTone = categoryTone('pink');

    String accountLabel(String? hint) {
      if (hint != null) {
        for (final a in accounts) {
          if (a.id.toLowerCase().contains(hint) ||
              a.name.toLowerCase().contains(hint)) {
            return a.name;
          }
        }
      }
      return accounts.isNotEmpty ? accounts.first.name : '—';
    }

    return Scaffold(
      backgroundColor: c.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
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
                      l10n.smsInboxTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.type.title.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (items.isNotEmpty) ...[
                    Text(
                      fmt.bangla
                          ? toBanglaDigits(l10n.smsOfTotal(1, items.length))
                          : l10n.smsOfTotal(1, items.length),
                      style: context.type.meta.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Semantics(
                    button: true,
                    label: l10n.smsPasteAction,
                    excludeSemantics: true,
                    child: Pressable(
                      radius: 12,
                      onTap: () => _showPasteDialog(context, ref),
                      child: Container(
                        height: kMinTapTarget,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: c.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          l10n.smsPasteAction,
                          style: context.type.label.copyWith(
                            color: c.onPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: current == null
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: c.card,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Center(
                                child: AppIconView(
                                  AppIcon.phone,
                                  size: 26,
                                  color: c.primaryText,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n.smsEmptyTitle,
                              style: context.type.section,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.smsEmptyBody,
                              textAlign: TextAlign.center,
                              style: context.type.meta,
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      children: [
                        Dismissible(
                          key: ValueKey(current.id),
                          onDismissed: (dir) {
                            if (dir == DismissDirection.startToEnd) {
                              ref
                                  .read(smsInboxProvider.notifier)
                                  .accept(current);
                            } else {
                              ref
                                  .read(smsInboxProvider.notifier)
                                  .ignore(current.id);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: c.paper,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: c.line),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      height: 28,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: senderTone.tone,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        current.sender,
                                        style: context.type.label.copyWith(
                                          color: senderTone.onTone,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        DateFormat(
                                          'd MMM, h:mm a',
                                          locale,
                                        ).format(current.receivedAt),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: context.type.label.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: c.card,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    current.body,
                                    style: context.type.meta.copyWith(
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  l10n.smsSavedAsHeader,
                                  style: context.type.meta.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _SmsFieldBox(
                                        label: l10n.fieldAmount,
                                        value: fmt.format(
                                          current.parsed.amount,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _SmsFieldBox(
                                        label:
                                            current.parsed.kind ==
                                                TransactionKind.income
                                            ? l10n.smsReceivedFrom
                                            : l10n.smsPaidTo,
                                        value: current.parsed.counterparty,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _SmsFieldBox(
                                        label: l10n.menuCategories,
                                        value:
                                            categories[current
                                                    .parsed
                                                    .suggestedCategoryId]
                                                ?.name(bangla: bangla) ??
                                            l10n.noCategory,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _SmsFieldBox(
                                        label: l10n.quickAddFrom,
                                        value: accountLabel(
                                          current.parsed.accountHint,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.smsSwipeHint,
                          textAlign: TextAlign.center,
                          style: context.type.label,
                        ),
                      ],
                    ),
            ),
            if (current != null)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  8,
                  20,
                  20 + MediaQuery.paddingOf(context).bottom,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        button: true,
                        label: l10n.smsIgnoreAction,
                        excludeSemantics: true,
                        child: Pressable(
                          radius: 14,
                          onTap: () => ref
                              .read(smsInboxProvider.notifier)
                              .ignore(current.id),
                          child: Container(
                            height: 52,
                            decoration: BoxDecoration(
                              border: Border.all(color: c.line),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              l10n.smsIgnoreAction,
                              style: context.type.section.copyWith(
                                fontSize: 14,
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
                        label: l10n.smsEditAction,
                        excludeSemantics: true,
                        child: Pressable(
                          radius: 14,
                          onTap: () => context.push(
                            '/add?kind=${current.parsed.kind.name}',
                          ),
                          child: Container(
                            height: 52,
                            decoration: BoxDecoration(
                              color: c.card,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              l10n.smsEditAction,
                              style: context.type.section.copyWith(
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: Semantics(
                        button: true,
                        label: l10n.save,
                        excludeSemantics: true,
                        child: Pressable(
                          radius: 14,
                          effectColor: c.onPrimary,
                          onTap: () => ref
                              .read(smsInboxProvider.notifier)
                              .accept(current),
                          child: Container(
                            height: 52,
                            decoration: BoxDecoration(
                              color: c.primary,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              l10n.save,
                              style: context.type.section.copyWith(
                                fontSize: 14,
                                color: c.onPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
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

class _SmsFieldBox extends StatelessWidget {
  const _SmsFieldBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.type.label),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.type.section.copyWith(fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class _PasteSmsDialog extends StatefulWidget {
  const _PasteSmsDialog({required this.onSubmit});

  final bool Function({required String sender, required String body}) onSubmit;

  @override
  State<_PasteSmsDialog> createState() => _PasteSmsDialogState();
}

class _PasteSmsDialogState extends State<_PasteSmsDialog> {
  final _senderCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _senderCtrl.dispose();
    _bodyCtrl.dispose();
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
            Text(l10n.smsPasteAction, style: context.type.title),
            const SizedBox(height: 10),
            TextField(
              controller: _senderCtrl,
              decoration: InputDecoration(labelText: l10n.smsSenderLabel),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _bodyCtrl,
              autofocus: true,
              maxLines: 4,
              decoration: InputDecoration(labelText: l10n.smsPasteHint),
              onChanged: (_) => setState(() => _error = null),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: context.type.meta.copyWith(
                  color: context.colors.expense,
                ),
              ),
            ],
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
                  onPressed: () {
                    final ok = widget.onSubmit(
                      sender: _senderCtrl.text,
                      body: _bodyCtrl.text,
                    );
                    if (ok) {
                      Navigator.of(context).pop();
                    } else {
                      setState(() => _error = l10n.smsParseError);
                    }
                  },
                  child: Text(l10n.save),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
