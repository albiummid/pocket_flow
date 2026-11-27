/// Domain boundary for full-database backup/restore and CSV export.
abstract interface class BackupRepository {
  Future<String> exportBackupJson({String? password});

  Future<Map<String, int>> restoreBackupJson(
    String rawText, {
    String? password,
  });

  Future<String> exportTransactionsCsv();
}
