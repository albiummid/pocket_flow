import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pocket_flow/features/accounts/domain/account.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';

part 'import_batch.freezed.dart';

@freezed
abstract class ImportBatch with _$ImportBatch {
  const factory ImportBatch({
    required String id,
    required String sourceApp,
    required String fileName,
    required DateTime createdAt,
    required int rowCount,
  }) = _ImportBatch;
}

abstract interface class ImportBatchRepository {
  Stream<List<ImportBatch>> watchAll();

  Future<void> commitBatch({
    required ImportBatch batch,
    required List<Account> newAccounts,
    required List<Transaction> transactions,
  });

  Future<void> undoBatch(String batchId);
}
