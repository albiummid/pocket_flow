import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/features/loans/domain/loan.dart';
import 'package:pocket_flow/features/loans/domain/loans_summary.dart';
import 'package:pocket_flow/features/settings/presentation/settings_providers.dart';

final loansProvider = StreamProvider.autoDispose<List<Loan>>(
  (ref) => ref.watch(loanRepositoryProvider).watchAll(),
);

final loansSummaryProvider = Provider.autoDispose<LoansSummary>((ref) {
  final loans = ref.watch(loansProvider).value ?? const <Loan>[];
  final base = ref.watch(baseCurrencyProvider);
  return computeLoansSummary(loans, base);
});
