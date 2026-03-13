import 'dart:math';

import 'package:hive/hive.dart';

import '../models/goal_model.dart';

class GoalRepository {
  const GoalRepository(this._box);

  final Box<GoalModel> _box;

  List<GoalModel> getAll() {
    final list = _box.values.toList(growable: false);
    list.sort((a, b) {
      if (a.deadline == null && b.deadline == null) {
        return b.createdAt?.compareTo(a.createdAt ?? DateTime(0)) ?? 0;
      }
      if (a.deadline == null) return 1;
      if (b.deadline == null) return -1;
      return a.deadline!.compareTo(b.deadline!);
    });
    return list;
  }

  Future<void> upsert(GoalModel goal) {
    return _box.put(goal.id, goal);
  }

  Future<void> delete(String id) {
    return _box.delete(id);
  }

  Future<void> contribute(String id, double amount) async {
    final existing = _box.get(id);
    if (existing == null) return;

    final updated = existing.copyWith(
      currentAmount: min(
        existing.currentAmount + amount,
        existing.targetAmount,
      ),
    );
    await _box.put(updated.id, updated);
  }

  Future<void> clear() {
    return _box.clear();
  }
}
