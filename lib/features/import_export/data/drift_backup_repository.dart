import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:pocket_flow/core/clock.dart';
import 'package:pocket_flow/data/database/app_database.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/categories/domain/category.dart';
import 'package:pocket_flow/features/import_export/domain/backup_format.dart';
import 'package:pocket_flow/features/import_export/domain/backup_service.dart';
import 'package:pocket_flow/features/import_export/domain/csv_export.dart'
    as csv_export;
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

final class DriftBackupRepository implements BackupRepository {
  DriftBackupRepository(this._db, this._clock, {this.appVersion = '0.1.0'});

  final AppDatabase _db;
  final Clock _clock;
  final String appVersion;

  @override
  Future<String> exportBackupJson({String? password}) async {
    final accounts = await _db.select(_db.accounts).get();
    final categories = await _db.select(_db.categories).get();
    final txs = await _db.select(_db.transactions).get();
    final loans = await _db.select(_db.loans).get();
    final planned = await _db.select(_db.plannedPayments).get();
    final budgets = await _db.select(_db.budgets).get();
    final goals = await _db.select(_db.goals).get();
    final buying = await _db.select(_db.buyingListItems).get();
    final jewelry = await _db.select(_db.jewelryItems).get();
    final rates = await _db.select(_db.goldRates).get();
    final batches = await _db.select(_db.importBatches).get();

    final data = <String, Object?>{
      'accounts': [
        for (final a in accounts)
          {
            'id': a.id,
            'name': a.name,
            'type': a.type,
            'currencyCode': a.currencyCode,
            'openingMinor': a.openingMinor,
            'ownerId': a.ownerId,
            'excludeFromTotals': a.excludeFromTotals,
            'archived': a.archived,
            'colorKey': a.colorKey,
          },
      ],
      'categories': [
        for (final c in categories)
          {
            'id': c.id,
            'nameEn': c.nameEn,
            'nameBn': c.nameBn,
            'kind': c.kind,
            'iconKey': c.iconKey,
            'colorKey': c.colorKey,
            'parentId': c.parentId,
          },
      ],
      'transactions': [
        for (final t in txs)
          {
            'id': t.id,
            'kind': t.kind,
            'amountMinor': t.amountMinor,
            'currencyCode': t.currencyCode,
            'accountId': t.accountId,
            'toAccountId': t.toAccountId,
            'categoryId': t.categoryId,
            'title': t.title,
            'note': t.note,
            'occurredAt': t.occurredAt.toIso8601String(),
            'createdAt': t.createdAt.toIso8601String(),
            'source': t.source,
            'importBatchId': t.importBatchId,
            'recurringId': t.recurringId,
          },
      ],
      'loans': [
        for (final l in loans)
          {
            'id': l.id,
            'personName': l.personName,
            'direction': l.direction,
            'principalMinor': l.principalMinor,
            'paidMinor': l.paidMinor,
            'currencyCode': l.currencyCode,
            'dueDate': l.dueDate?.toIso8601String(),
            'note': l.note,
            'createdAt': l.createdAt.toIso8601String(),
          },
      ],
      'plannedPayments': [
        for (final p in planned)
          {
            'id': p.id,
            'title': p.title,
            'kind': p.kind,
            'amountMinor': p.amountMinor,
            'currencyCode': p.currencyCode,
            'accountId': p.accountId,
            'categoryId': p.categoryId,
            'dueDate': p.dueDate.toIso8601String(),
            'repeat': p.repeat,
            'autoRecord': p.autoRecord,
            'status': p.status,
            'paidAt': p.paidAt?.toIso8601String(),
          },
      ],
      'budgets': [
        for (final b in budgets)
          {
            'id': b.id,
            'categoryId': b.categoryId,
            'limitMinor': b.limitMinor,
            'currencyCode': b.currencyCode,
          },
      ],
      'goals': [
        for (final g in goals)
          {
            'id': g.id,
            'name': g.name,
            'targetMinor': g.targetMinor,
            'savedMinor': g.savedMinor,
            'currencyCode': g.currencyCode,
            'accountId': g.accountId,
            'colorKey': g.colorKey,
            'deadline': g.deadline?.toIso8601String(),
          },
      ],
      'buyingListItems': [
        for (final i in buying)
          {
            'id': i.id,
            'name': i.name,
            'unit': i.unit,
            'unitPriceMinor': i.unitPriceMinor,
            'qty': i.qty,
            'done': i.done,
            'currencyCode': i.currencyCode,
          },
      ],
      'jewelryItems': [
        for (final j in jewelry)
          {
            'id': j.id,
            'name': j.name,
            'metal': j.metal,
            'purity': j.purity,
            'weightMg': j.weightMg,
            'stoneWeightMg': j.stoneWeightMg,
            'makingChargeMinor': j.makingChargeMinor,
            'purchasePriceMinor': j.purchasePriceMinor,
            'purchasedAt': j.purchasedAt?.toIso8601String(),
            'ownerId': j.ownerId,
            'location': j.location,
            'photosJson': j.photosJson,
            'model3dRef': j.model3dRef,
            'nfcTagId': j.nfcTagId,
            'notes': j.notes,
          },
      ],
      'goldRates': [
        for (final r in rates)
          {
            'id': r.id,
            'metal': r.metal,
            'ratePerGramMinor': r.ratePerGramMinor,
            'currencyCode': r.currencyCode,
            'updatedAt': r.updatedAt.toIso8601String(),
          },
      ],
      'importBatches': [
        for (final b in batches)
          {
            'id': b.id,
            'sourceApp': b.sourceApp,
            'fileName': b.fileName,
            'createdAt': b.createdAt.toIso8601String(),
            'rowCount': b.rowCount,
          },
      ],
    };

    final manifest = BackupManifest(
      formatVersion: kBackupFormatVersion,
      appVersion: appVersion,
      createdAt: _clock.now(),
      counts: {
        for (final entry in data.entries)
          entry.key: (entry.value as List<Object?>).length,
      },
    );

    final plain = jsonEncode({'manifest': manifest.toJson(), 'data': data});
    return encodeBackupEnvelope(plain, password: password);
  }

  @override
  Future<Map<String, int>> restoreBackupJson(
    String rawText, {
    String? password,
  }) async {
    final normalized = decodeBackupEnvelope(rawText, password: password);
    final manifest = BackupManifest.fromJson(
      normalized['manifest']! as Map<String, Object?>,
    );
    final data = normalized['data']! as Map<String, Object?>;

    List<Map<String, Object?>> rows(String key) => [
      for (final item in (data[key] as List<Object?>? ?? const []))
        item! as Map<String, Object?>,
    ];

    await _db.transaction(() async {
      await _db.delete(_db.transactions).go();
      await _db.delete(_db.importBatches).go();
      await _db.delete(_db.plannedPayments).go();
      await _db.delete(_db.budgets).go();
      await _db.delete(_db.goals).go();
      await _db.delete(_db.buyingListItems).go();
      await _db.delete(_db.loans).go();
      await _db.delete(_db.jewelryItems).go();
      await _db.delete(_db.goldRates).go();
      await _db.delete(_db.accounts).go();
      await _db.delete(_db.categories).go();

      await _db.batch((b) {
        b.insertAll(_db.accounts, [
          for (final r in rows('accounts'))
            AccountsCompanion.insert(
              id: r['id']! as String,
              name: r['name']! as String,
              type: r['type']! as String,
              currencyCode: Value(r['currencyCode'] as String? ?? 'BDT'),
              openingMinor: Value(r['openingMinor'] as int? ?? 0),
              ownerId: Value(r['ownerId'] as String? ?? 'household'),
              excludeFromTotals: Value(
                r['excludeFromTotals'] as bool? ?? false,
              ),
              archived: Value(r['archived'] as bool? ?? false),
              colorKey: Value(r['colorKey'] as String?),
            ),
        ]);
        b.insertAll(_db.categories, [
          for (final r in rows('categories'))
            CategoriesCompanion.insert(
              id: r['id']! as String,
              nameEn: r['nameEn']! as String,
              nameBn: r['nameBn']! as String,
              kind: r['kind']! as String,
              iconKey: r['iconKey']! as String,
              colorKey: r['colorKey']! as String,
              parentId: Value(r['parentId'] as String?),
            ),
        ]);
        b.insertAll(_db.transactions, [
          for (final r in rows('transactions'))
            TransactionsCompanion.insert(
              id: r['id']! as String,
              kind: r['kind']! as String,
              amountMinor: r['amountMinor']! as int,
              currencyCode: r['currencyCode']! as String,
              accountId: r['accountId']! as String,
              toAccountId: Value(r['toAccountId'] as String?),
              categoryId: Value(r['categoryId'] as String?),
              title: Value(r['title'] as String? ?? ''),
              note: Value(r['note'] as String? ?? ''),
              occurredAt: DateTime.parse(r['occurredAt']! as String),
              createdAt: DateTime.parse(r['createdAt']! as String),
              source: Value(r['source'] as String? ?? 'manual'),
              importBatchId: Value(r['importBatchId'] as String?),
              recurringId: Value(r['recurringId'] as String?),
            ),
        ]);
        b.insertAll(_db.loans, [
          for (final r in rows('loans'))
            LoansCompanion.insert(
              id: r['id']! as String,
              personName: r['personName']! as String,
              direction: r['direction']! as String,
              principalMinor: r['principalMinor']! as int,
              paidMinor: Value(r['paidMinor'] as int? ?? 0),
              currencyCode: Value(r['currencyCode'] as String? ?? 'BDT'),
              dueDate: Value(
                r['dueDate'] == null
                    ? null
                    : DateTime.parse(r['dueDate']! as String),
              ),
              note: Value(r['note'] as String? ?? ''),
              createdAt: DateTime.parse(r['createdAt']! as String),
            ),
        ]);
        b.insertAll(_db.plannedPayments, [
          for (final r in rows('plannedPayments'))
            PlannedPaymentsCompanion.insert(
              id: r['id']! as String,
              title: r['title']! as String,
              kind: r['kind']! as String,
              amountMinor: r['amountMinor']! as int,
              currencyCode: Value(r['currencyCode'] as String? ?? 'BDT'),
              accountId: r['accountId']! as String,
              categoryId: Value(r['categoryId'] as String?),
              dueDate: DateTime.parse(r['dueDate']! as String),
              repeat: Value(r['repeat'] as String? ?? 'once'),
              autoRecord: Value(r['autoRecord'] as bool? ?? false),
              status: Value(r['status'] as String? ?? 'pending'),
              paidAt: Value(
                r['paidAt'] == null
                    ? null
                    : DateTime.parse(r['paidAt']! as String),
              ),
            ),
        ]);
        b.insertAll(_db.budgets, [
          for (final r in rows('budgets'))
            BudgetsCompanion.insert(
              id: r['id']! as String,
              categoryId: r['categoryId']! as String,
              limitMinor: r['limitMinor']! as int,
              currencyCode: Value(r['currencyCode'] as String? ?? 'BDT'),
            ),
        ]);
        b.insertAll(_db.goals, [
          for (final r in rows('goals'))
            GoalsCompanion.insert(
              id: r['id']! as String,
              name: r['name']! as String,
              targetMinor: r['targetMinor']! as int,
              savedMinor: Value(r['savedMinor'] as int? ?? 0),
              currencyCode: Value(r['currencyCode'] as String? ?? 'BDT'),
              accountId: Value(r['accountId'] as String?),
              colorKey: Value(r['colorKey'] as String? ?? 'violet'),
              deadline: Value(
                r['deadline'] == null
                    ? null
                    : DateTime.parse(r['deadline']! as String),
              ),
            ),
        ]);
        b.insertAll(_db.buyingListItems, [
          for (final r in rows('buyingListItems'))
            BuyingListItemsCompanion.insert(
              id: r['id']! as String,
              name: r['name']! as String,
              unit: Value(r['unit'] as String? ?? ''),
              unitPriceMinor: r['unitPriceMinor']! as int,
              qty: Value(r['qty'] as int? ?? 1),
              done: Value(r['done'] as bool? ?? false),
              currencyCode: Value(r['currencyCode'] as String? ?? 'BDT'),
            ),
        ]);
        b.insertAll(_db.jewelryItems, [
          for (final r in rows('jewelryItems'))
            JewelryItemsCompanion.insert(
              id: r['id']! as String,
              name: r['name']! as String,
              metal: r['metal']! as String,
              purity: r['purity']! as String,
              weightMg: r['weightMg']! as int,
              stoneWeightMg: Value(r['stoneWeightMg'] as int? ?? 0),
              makingChargeMinor: Value(r['makingChargeMinor'] as int?),
              purchasePriceMinor: Value(r['purchasePriceMinor'] as int?),
              purchasedAt: Value(
                r['purchasedAt'] == null
                    ? null
                    : DateTime.parse(r['purchasedAt']! as String),
              ),
              ownerId: Value(r['ownerId'] as String? ?? 'household'),
              location: Value(r['location'] as String?),
              photosJson: Value(r['photosJson'] as String? ?? '[]'),
              model3dRef: Value(r['model3dRef'] as String?),
              nfcTagId: Value(r['nfcTagId'] as String?),
              notes: Value(r['notes'] as String? ?? ''),
            ),
        ]);
        b.insertAll(_db.goldRates, [
          for (final r in rows('goldRates'))
            GoldRatesCompanion.insert(
              id: r['id']! as String,
              metal: r['metal']! as String,
              ratePerGramMinor: r['ratePerGramMinor']! as int,
              currencyCode: Value(r['currencyCode'] as String? ?? 'BDT'),
              updatedAt: DateTime.parse(r['updatedAt']! as String),
            ),
        ]);
        b.insertAll(_db.importBatches, [
          for (final r in rows('importBatches'))
            ImportBatchesCompanion.insert(
              id: r['id']! as String,
              sourceApp: r['sourceApp']! as String,
              fileName: r['fileName']! as String,
              createdAt: DateTime.parse(r['createdAt']! as String),
              rowCount: r['rowCount']! as int,
            ),
        ]);
      });
    });

    return manifest.counts;
  }

  @override
  Future<String> exportTransactionsCsv() async {
    final accRows = await _db.select(_db.accounts).get();
    final catRows = await _db.select(_db.categories).get();
    final txRows = await (_db.select(
      _db.transactions,
    )..orderBy([(t) => OrderingTerm.desc(t.occurredAt)])).get();

    final accounts = <String, Account>{
      for (final a in accRows)
        a.id: Account(
          id: a.id,
          name: a.name,
          type: AccountType.values.byName(a.type),
          currencyCode: a.currencyCode,
          openingMinor: a.openingMinor,
          ownerId: a.ownerId,
          excludeFromTotals: a.excludeFromTotals,
          archived: a.archived,
          colorKey: a.colorKey,
        ),
    };
    final categories = <String, Category>{
      for (final c in catRows)
        c.id: Category(
          id: c.id,
          nameEn: c.nameEn,
          nameBn: c.nameBn,
          kind: CategoryKind.values.byName(c.kind),
          iconKey: c.iconKey,
          colorKey: c.colorKey,
          parentId: c.parentId,
        ),
    };
    final txs = [
      for (final t in txRows)
        Transaction(
          id: t.id,
          kind: TransactionKind.values.byName(t.kind),
          amountMinor: t.amountMinor,
          currencyCode: t.currencyCode,
          accountId: t.accountId,
          toAccountId: t.toAccountId,
          categoryId: t.categoryId,
          title: t.title,
          note: t.note,
          occurredAt: t.occurredAt,
          createdAt: t.createdAt,
          source: TransactionSource.values.byName(t.source),
          importBatchId: t.importBatchId,
          recurringId: t.recurringId,
        ),
    ];

    return csv_export.exportTransactionsCsv(
      txs,
      accounts: accounts,
      categories: categories,
    );
  }
}
