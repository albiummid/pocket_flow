import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/features/import_export/domain/import_adapter.dart';
import 'package:pocket_flow/features/import_export/domain/import_adapters.dart';
import 'package:pocket_flow/features/import_export/domain/import_batch.dart';
import 'package:pocket_flow/features/import_export/presentation/file_portability.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';

final filePortabilityProvider = Provider<FilePortability>(
  (_) => const PlatformFilePortability(),
);

final importBatchesProvider = StreamProvider<List<ImportBatch>>(
  (ref) => ref.watch(importBatchRepositoryProvider).watchAll(),
);

final importAdaptersProvider = Provider<List<ImportAdapter>>((ref) {
  final base = ref.watch(baseCurrencyProvider);
  return [
    IvyWalletImportAdapter(defaultCurrency: base),
    MonefyImportAdapter(defaultCurrency: base),
    GenericCsvImportAdapter(defaultCurrency: base),
  ];
});
