import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/transaction_model.dart';

final transactionsProvider =
    NotifierProvider<TransactionsNotifier, List<TransactionModel>>(
      TransactionsNotifier.new,
    );

class TransactionsNotifier extends Notifier<List<TransactionModel>> {
  @override
  List<TransactionModel> build() {
    return ref.watch(transactionRepositoryProvider).getAll();
  }

  Future<void> save(TransactionModel transaction) async {
    await ref.watch(transactionRepositoryProvider).upsert(transaction);
    state = ref.watch(transactionRepositoryProvider).getAll();
  }

  Future<void> delete(String id) async {
    await ref.watch(transactionRepositoryProvider).delete(id);
    state = ref.watch(transactionRepositoryProvider).getAll();
  }

  Future<void> clear() async {
    await ref.watch(transactionRepositoryProvider).clear();
    state = const [];
  }
}

final currentMonthTransactionsProvider = Provider<List<TransactionModel>>((
  ref,
) {
  final transactions = ref.watch(transactionsProvider);
  final currentKey = Formatters.monthKey(DateTime.now());

  return transactions
      .where(
        (transaction) => Formatters.monthKey(transaction.date) == currentKey,
      )
      .toList(growable: false);
});

final currentMonthIncomeProvider = Provider<double>((ref) {
  return ref
      .watch(currentMonthTransactionsProvider)
      .fold<double>(
        0,
        (total, transaction) => transaction.type == TransactionType.income
            ? total + transaction.amount
            : total,
      );
});

final currentMonthExpenseProvider = Provider<double>((ref) {
  return ref
      .watch(currentMonthTransactionsProvider)
      .fold<double>(
        0,
        (total, transaction) => transaction.type == TransactionType.expense
            ? total + transaction.amount
            : total,
      );
});

final totalBalanceProvider = Provider<double>((ref) {
  final all = ref.watch(transactionsProvider);
  final income = all
      .where((transaction) => transaction.type == TransactionType.income)
      .fold<double>(0, (sum, transaction) => sum + transaction.amount);
  final expense = all
      .where((transaction) => transaction.type == TransactionType.expense)
      .fold<double>(0, (sum, transaction) => sum + transaction.amount);

  return income - expense;
});
