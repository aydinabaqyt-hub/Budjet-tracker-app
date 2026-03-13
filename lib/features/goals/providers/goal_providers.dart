import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../../../data/models/goal_model.dart';

final goalsProvider = NotifierProvider<GoalsNotifier, List<GoalModel>>(
  GoalsNotifier.new,
);

class GoalsNotifier extends Notifier<List<GoalModel>> {
  @override
  List<GoalModel> build() {
    return ref.watch(goalRepositoryProvider).getAll();
  }

  Future<void> save(GoalModel goal) async {
    await ref.watch(goalRepositoryProvider).upsert(goal);
    state = ref.watch(goalRepositoryProvider).getAll();
  }

  Future<void> delete(String id) async {
    await ref.watch(goalRepositoryProvider).delete(id);
    state = ref.watch(goalRepositoryProvider).getAll();
  }

  Future<void> contribute(String id, double amount) async {
    await ref.watch(goalRepositoryProvider).contribute(id, amount);
    state = ref.watch(goalRepositoryProvider).getAll();
  }

  Future<void> clear() async {
    await ref.watch(goalRepositoryProvider).clear();
    state = const [];
  }
}

final totalGoalSavedProvider = Provider<double>((ref) {
  return ref
      .watch(goalsProvider)
      .fold<double>(0, (sum, goal) => sum + goal.currentAmount);
});
