import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/design/app_icons.dart';
import 'package:pocket_flow/design/tokens.dart';
import 'package:pocket_flow/design/typography.dart';
import 'package:pocket_flow/design/widgets/app_sheet.dart';
import 'package:pocket_flow/design/widgets/pressable.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/l10n/gen/app_localizations.dart';

/// Opens an Ivy-style bottom sheet to pick the app's base currency.
Future<void> showCurrencyPickerSheet(BuildContext context, WidgetRef ref) {
  final l10n = AppLocalizations.of(context);
  final current = ref.read(baseCurrencyProvider);
  return showAppSheet<void>(
    context: context,
    builder: (ctx) => IvySheetBody(
      title: l10n.menuCurrency,
      closeLabel: l10n.closeAction,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final cur in Currency.all)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.s8),
              child: Pressable(
                radius: AppRadius.card,
                onTap: () {
                  ref
                      .read(settingsProvider.notifier)
                      .change((s) => s.copyWith(baseCurrencyCode: cur.code));
                  Navigator.of(ctx).pop();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: cur == current
                        ? ctx.colors.accentSoft
                        : ctx.colors.card,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    border: Border.all(
                      color: cur == current
                          ? ctx.colors.primary
                          : ctx.colors.line,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${cur.code} (${cur.symbol})',
                          style: ctx.type.section.copyWith(
                            fontSize: 15,
                            color: cur == current
                                ? ctx.colors.accentText
                                : ctx.colors.text,
                          ),
                        ),
                      ),
                      if (cur == current)
                        AppIconView(
                          AppIcon.check,
                          size: AppIconSize.control,
                          color: ctx.colors.primaryText,
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
