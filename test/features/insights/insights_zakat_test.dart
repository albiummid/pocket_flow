import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_flow/core/money.dart';
import 'package:pocket_flow/features/categories/domain/category.dart';
import 'package:pocket_flow/features/insights/domain/insights_calculator.dart';
import 'package:pocket_flow/features/plan/domain/budget.dart';
import 'package:pocket_flow/features/plan/domain/goal.dart';
import 'package:pocket_flow/features/transactions/domain/transaction.dart';
import 'package:pocket_flow/features/zakat/domain/zakat_calculator.dart';

void main() {
  test(
    'computeMonthlyInsights computes daily heatmap, top categories, and score',
    () {
      final now = DateTime(2026, 11, 25);
      final report = computeMonthlyInsights(
        month: now,
        transactions: [
          Transaction(
            id: 't1',
            kind: TransactionKind.income,
            amountMinor: 8500000,
            currencyCode: 'BDT',
            accountId: 'dbbl',
            occurredAt: DateTime(2026, 11, 1),
            createdAt: DateTime(2026, 11, 1),
          ),
          Transaction(
            id: 't2',
            kind: TransactionKind.expense,
            amountMinor: 1800000,
            currencyCode: 'BDT',
            accountId: 'dbbl',
            categoryId: 'cat_rent',
            occurredAt: DateTime(2026, 11, 2),
            createdAt: DateTime(2026, 11, 2),
          ),
          Transaction(
            id: 't3',
            kind: TransactionKind.expense,
            amountMinor: 124000,
            currencyCode: 'BDT',
            accountId: 'bkash',
            categoryId: 'cat_groceries',
            occurredAt: DateTime(2026, 11, 25),
            createdAt: DateTime(2026, 11, 25),
          ),
        ],
        categories: const [
          Category(
            id: 'cat_rent',
            nameEn: 'Rent',
            nameBn: 'ভাড়া',
            kind: CategoryKind.expense,
            iconKey: 'home',
            colorKey: 'violet',
          ),
          Category(
            id: 'cat_groceries',
            nameEn: 'Groceries',
            nameBn: 'বাজার',
            kind: CategoryKind.expense,
            iconKey: 'cart',
            colorKey: 'mint',
          ),
        ],
        budgets: const [
          Budget(id: 'b1', categoryId: 'cat_groceries', limitMinor: 1500000),
        ],
        goals: const [
          Goal(
            id: 'g1',
            name: 'Emergency',
            targetMinor: 5000000,
            savedMinor: 2500000,
          ),
        ],
        currency: Currency.bdt,
      );

      expect(report.incomeMinor, 8500000);
      expect(report.expenseMinor, 1924000);
      expect(report.dailyLevel[2], 4);
      expect(report.dailyLevel[25], 1);
      expect(report.topCategories.first.categoryId, 'cat_rent');
      expect(report.healthScore, inInclusiveRange(50, 100));
    },
  );

  test('computeZakat checks nisab and calculates 2.5% accurately', () {
    // Silver nisab: 612.36 g * 200 Tk/g = 122,472 Tk = 12,247,200 paisa.
    final above = computeZakat(
      cashAndBank: const Money(30000000, Currency.bdt),
      goldAndSilver: const Money(10000000, Currency.bdt),
      loansReceivable: const Money(2000000, Currency.bdt),
      debtsOwed: const Money(2000000, Currency.bdt),
      goldRatePerGramMinor: 1200000,
      silverRatePerGramMinor: 20000,
      standard: ZakatNisabStandard.silver,
    );
    expect(above.netZakatable, const Money(40000000, Currency.bdt));
    expect(above.nisabThreshold, const Money(12247200, Currency.bdt));
    expect(above.isAboveNisab, isTrue);
    expect(
      above.zakatDue,
      const Money(1000000, Currency.bdt),
    ); // 2.5% of 4,00,000 = 10,000

    final below = computeZakat(
      cashAndBank: const Money(5000000, Currency.bdt),
      goldAndSilver: Money.zero(Currency.bdt),
      loansReceivable: Money.zero(Currency.bdt),
      debtsOwed: Money.zero(Currency.bdt),
      goldRatePerGramMinor: 1200000,
      silverRatePerGramMinor: 20000,
      standard: ZakatNisabStandard.gold,
    );
    expect(below.isAboveNisab, isFalse);
    expect(below.zakatDue, Money.zero(Currency.bdt));
  });
}
