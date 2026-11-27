import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/features/jewelry/domain/gold_rate.dart';
import 'package:pocket_flow/features/jewelry/domain/jewelry_item.dart';
import 'package:pocket_flow/features/jewelry/domain/jewelry_valuation.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';

final jewelryItemsProvider = StreamProvider<List<JewelryItem>>(
  (ref) => ref.watch(jewelryRepositoryProvider).watchAll(),
);

final goldRatesProvider = StreamProvider<List<GoldRate>>(
  (ref) => ref.watch(goldRateRepositoryProvider).watchAll(),
);

final jewelrySummaryProvider = Provider<JewelrySummary>((ref) {
  final items = ref.watch(jewelryItemsProvider).value ?? const <JewelryItem>[];
  final rates = ref.watch(goldRatesProvider).value ?? const <GoldRate>[];
  final base = ref.watch(baseCurrencyProvider);
  return summarizeJewelry(items, rates, base);
});
