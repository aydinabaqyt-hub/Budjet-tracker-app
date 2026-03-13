import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/formatters.dart';
import '../../../data/models/transaction_model.dart';
import '../../transactions/providers/transaction_providers.dart';

class MonthlyFlowPoint {
  const MonthlyFlowPoint({
    required this.month,
    required this.income,
    required this.expense,
  });

  final DateTime month;
  final double income;
  final double expense;
}

class AnalyticsSnapshot {
  const AnalyticsSnapshot({
    required this.expenseByCategory,
    required this.monthlyFlow,
    required this.topCategoryId,
    required this.avgDailyExpense,
    required this.biggestExpense,
    required this.expenseChangePercent,
    required this.currentMonthIncome,
    required this.currentMonthExpense,
  });

  final Map<String, double> expenseByCategory;
  final List<MonthlyFlowPoint> monthlyFlow;
  final String? topCategoryId;
  final double avgDailyExpense;
  final TransactionModel? biggestExpense;
  final double expenseChangePercent;
  final double currentMonthIncome;
  final double currentMonthExpense;

  bool get hasData => expenseByCategory.isNotEmpty || monthlyFlow.isNotEmpty;
}

final analyticsSnapshotProvider = Provider<AnalyticsSnapshot>((ref) {
  final transactions = ref.watch(transactionsProvider);

  final now = DateTime.now();
  final currentMonthKey = Formatters.monthKey(now);
  final previousMonthKey = Formatters.monthKey(
    DateTime(now.year, now.month - 1),
  );

  final currentMonthTransactions = transactions
      .where(
        (transaction) =>
            Formatters.monthKey(transaction.date) == currentMonthKey,
      )
      .toList(growable: false);

  final previousMonthTransactions = transactions
      .where(
        (transaction) =>
            Formatters.monthKey(transaction.date) == previousMonthKey,
      )
      .toList(growable: false);

  final currentMonthIncome = currentMonthTransactions
      .where((transaction) => transaction.type == TransactionType.income)
      .fold<double>(0, (sum, transaction) => sum + transaction.amount);

  final currentMonthExpense = currentMonthTransactions
      .where((transaction) => transaction.type == TransactionType.expense)
      .fold<double>(0, (sum, transaction) => sum + transaction.amount);

  final previousMonthExpense = previousMonthTransactions
      .where((transaction) => transaction.type == TransactionType.expense)
      .fold<double>(0, (sum, transaction) => sum + transaction.amount);

  final expenseByCategory = <String, double>{};
  for (final transaction in currentMonthTransactions) {
    if (transaction.type == TransactionType.expense) {
      expenseByCategory.update(
        transaction.categoryId,
        (value) => value + transaction.amount,
        ifAbsent: () => transaction.amount,
      );
    }
  }

  String? topCategory;
  double topCategoryValue = 0;
  expenseByCategory.forEach((categoryId, amount) {
    if (amount > topCategoryValue) {
      topCategoryValue = amount;
      topCategory = categoryId;
    }
  });

  TransactionModel? biggestExpense;
  for (final transaction in transactions) {
    if (transaction.type != TransactionType.expense) continue;
    if (biggestExpense == null) {
      biggestExpense = transaction;
      continue;
    }
    if (transaction.amount > biggestExpense.amount) {
      biggestExpense = transaction;
    }
  }

  final daysElapsed = now.day.clamp(1, 31).toDouble();
  final avgDailyExpense = currentMonthExpense / daysElapsed;

  final expenseChangePercent = previousMonthExpense == 0
      ? 0.0
      : ((currentMonthExpense - previousMonthExpense) / previousMonthExpense) *
            100.0;

  final monthlyFlow = List.generate(6, (index) {
    final month = DateTime(now.year, now.month - (5 - index), 1);
    final key = Formatters.monthKey(month);

    final monthTransactions = transactions
        .where((transaction) => Formatters.monthKey(transaction.date) == key)
        .toList(growable: false);

    final income = monthTransactions
        .where((transaction) => transaction.type == TransactionType.income)
        .fold<double>(0, (sum, transaction) => sum + transaction.amount);

    final expense = monthTransactions
        .where((transaction) => transaction.type == TransactionType.expense)
        .fold<double>(0, (sum, transaction) => sum + transaction.amount);

    return MonthlyFlowPoint(month: month, income: income, expense: expense);
  });

  return AnalyticsSnapshot(
    expenseByCategory: expenseByCategory,
    monthlyFlow: monthlyFlow,
    topCategoryId: topCategory,
    avgDailyExpense: avgDailyExpense,
    biggestExpense: biggestExpense,
    expenseChangePercent: expenseChangePercent,
    currentMonthIncome: currentMonthIncome,
    currentMonthExpense: currentMonthExpense,
  );
});
