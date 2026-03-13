import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/budget_model.dart';

final budgetsProvider = NotifierProvider<BudgetsNotifier, List<BudgetModel>>(
  BudgetsNotifier.new,
);

class BudgetsNotifier extends Notifier<List<BudgetModel>> {
  @override
  List<BudgetModel> build() {
    return ref.watch(budgetRepositoryProvider).getAll();
  }

  Future<void> save(BudgetModel budget) async {
    await ref.watch(budgetRepositoryProvider).upsert(budget);
    state = ref.watch(budgetRepositoryProvider).getAll();
  }

  Future<void> delete(String id) async {
    await ref.watch(budgetRepositoryProvider).delete(id);
    state = ref.watch(budgetRepositoryProvider).getAll();
  }

  Future<void> clear() async {
    await ref.watch(budgetRepositoryProvider).clear();
    state = const [];
  }
}

final currentMonthBudgetsProvider = Provider<List<BudgetModel>>((ref) {
  final monthKey = Formatters.monthKey(DateTime.now());
  return ref
      .watch(budgetsProvider)
      .where((budget) => budget.monthKey == monthKey)
      .toList(growable: false);
});
