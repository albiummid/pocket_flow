import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:pocket_flow/data/database/app_database.dart';
import 'package:pocket_flow/features/jewelry/domain/gold_rate.dart';
import 'package:pocket_flow/features/jewelry/domain/jewelry_item.dart';
import 'package:pocket_flow/features/jewelry/domain/jewelry_repository.dart';

final class DriftJewelryRepository implements JewelryRepository {
  DriftJewelryRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<JewelryItem>> watchAll() {
    final query = _db.select(_db.jewelryItems)
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Future<JewelryItem?> byId(String id) async {
    final row = await (_db.select(
      _db.jewelryItems,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  @override
  Future<void> upsert(JewelryItem item) {
    return _db.transaction(() async {
      await _db
          .into(_db.jewelryItems)
          .insertOnConflictUpdate(
            JewelryItemsCompanion(
              id: Value(item.id),
              name: Value(item.name),
              metal: Value(item.metal.name),
              purity: Value(item.purity),
              weightMg: Value(item.weightMg),
              stoneWeightMg: Value(item.stoneWeightMg),
              makingChargeMinor: Value(item.makingChargeMinor),
              purchasePriceMinor: Value(item.purchasePriceMinor),
              purchasedAt: Value(item.purchasedAt),
              ownerId: Value(item.ownerId),
              location: Value(item.location),
              photosJson: Value(jsonEncode(item.photos)),
              model3dRef: Value(item.model3dRef),
              nfcTagId: Value(item.nfcTagId),
              notes: Value(item.notes),
            ),
          );
    });
  }

  @override
  Future<void> delete(String id) {
    return _db.transaction(() async {
      await (_db.delete(_db.jewelryItems)..where((t) => t.id.equals(id))).go();
    });
  }

  JewelryItem _toDomain(JewelryItemRow r) {
    final decoded = jsonDecode(r.photosJson);
    final photos = decoded is List
        ? decoded.whereType<String>().toList()
        : const <String>[];
    return JewelryItem(
      id: r.id,
      name: r.name,
      metal: Metal.values.byName(r.metal),
      purity: r.purity,
      weightMg: r.weightMg,
      stoneWeightMg: r.stoneWeightMg,
      makingChargeMinor: r.makingChargeMinor,
      purchasePriceMinor: r.purchasePriceMinor,
      purchasedAt: r.purchasedAt,
      ownerId: r.ownerId,
      location: r.location,
      photos: photos,
      model3dRef: r.model3dRef,
      nfcTagId: r.nfcTagId,
      notes: r.notes,
    );
  }
}

final class DriftGoldRateRepository implements GoldRateRepository {
  DriftGoldRateRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<GoldRate>> watchAll() {
    return _db
        .select(_db.goldRates)
        .watch()
        .map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Future<void> upsert(GoldRate rate) {
    return _db.transaction(() async {
      await _db
          .into(_db.goldRates)
          .insertOnConflictUpdate(
            GoldRatesCompanion(
              id: Value(rate.id),
              metal: Value(rate.metal.name),
              ratePerGramMinor: Value(rate.ratePerGramMinor),
              currencyCode: Value(rate.currencyCode),
              updatedAt: Value(rate.updatedAt),
            ),
          );
    });
  }

  GoldRate _toDomain(GoldRateRow r) => GoldRate(
    id: r.id,
    metal: Metal.values.byName(r.metal),
    ratePerGramMinor: r.ratePerGramMinor,
    currencyCode: r.currencyCode,
    updatedAt: r.updatedAt,
  );
}
