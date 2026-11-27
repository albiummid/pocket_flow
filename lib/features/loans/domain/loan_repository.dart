import 'package:pocket_flow/features/loans/domain/loan.dart';

abstract interface class LoanRepository {
  Stream<List<Loan>> watchAll();

  Future<void> upsert(Loan loan);

  Future<void> recordPayment(String id, int amountMinor);

  Future<void> delete(String id);
}
