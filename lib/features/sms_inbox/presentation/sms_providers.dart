import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/core/result.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/accounts/presentation/account_providers.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';
import 'package:pocket_flow/features/sms_inbox/domain/sms_parser.dart';
import 'package:pocket_flow/features/transactions/domain/add_transaction.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

final class SmsInboxItem {
  const SmsInboxItem({
    required this.id,
    required this.sender,
    required this.body,
    required this.receivedAt,
    required this.parsed,
  });

  final String id;
  final String sender;
  final String body;
  final DateTime receivedAt;
  final ParsedSms parsed;
}

class SmsInboxNotifier extends Notifier<List<SmsInboxItem>> {
  @override
  List<SmsInboxItem> build() => const <SmsInboxItem>[];

  bool addFromText({required String sender, required String body}) {
    final base = ref.read(baseCurrencyProvider);
    final parsed = SmsParser(defaultCurrency: base)
        .parse(sender: sender.trim().isEmpty ? 'SMS' : sender, body: body);
    if (parsed == null) return false;
    final id = ref.read(newIdProvider)();
    final now = ref.read(clockProvider).now();
    state = [
      SmsInboxItem(
        id: id,
        sender: sender.trim().isEmpty
            ? (parsed.accountHint ?? 'SMS')
            : sender.trim(),
        body: body.trim(),
        receivedAt: now,
        parsed: parsed,
      ),
      ...state,
    ];
    return true;
  }

  void ignore(String id) {
    state = [
      for (final item in state)
        if (item.id != id) item,
    ];
  }

  Future<bool> accept(SmsInboxItem item) async {
    final accounts = ref.read(accountsProvider).value ?? const <Account>[];
    if (accounts.isEmpty) return false;

    String? accountId;
    final hint = item.parsed.accountHint;
    if (hint != null) {
      for (final a in accounts) {
        if (!a.archived &&
            (a.id.toLowerCase().contains(hint) ||
                a.name.toLowerCase().contains(hint))) {
          accountId = a.id;
          break;
        }
      }
    }
    accountId ??= accounts
        .firstWhere(
          (a) => !a.archived && a.type.isSpendable,
          orElse: () => accounts.first,
        )
        .id;

    final result = await ref.read(addTransactionProvider)(
      AddTransactionInput(
        kind: item.parsed.kind,
        amount: item.parsed.amount,
        accountId: accountId,
        categoryId: item.parsed.suggestedCategoryId,
        title: item.parsed.counterparty,
        note: item.body,
        occurredAt: item.receivedAt,
        source: TransactionSource.sms,
      ),
    );
    if (result is Ok) {
      ignore(item.id);
      return true;
    }
    return false;
  }
}

final smsInboxProvider = NotifierProvider<SmsInboxNotifier, List<SmsInboxItem>>(
  SmsInboxNotifier.new,
);
