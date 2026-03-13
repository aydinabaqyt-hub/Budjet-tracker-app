import 'package:hive/hive.dart';

import '../models/budget_model.dart';

class BudgetRepository {
  const BudgetRepository(this._box);

  final Box<BudgetModel> _box;

  List<BudgetModel> getAll() {
    final list = _box.values.toList(growable: false);
    list.sort((a, b) => b.monthKey.compareTo(a.monthKey));
    return list;
  }

  Future<void> upsert(BudgetModel budget) {
    return _box.put(budget.id, budget);
  }

  Future<void> delete(String id) {
    return _box.delete(id);
  }

  Future<void> clear() {
    return _box.clear();
  }
}
