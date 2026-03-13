import 'package:hive/hive.dart';

import '../models/transaction_model.dart';

class TransactionRepository {
  const TransactionRepository(this._box);

  final Box<TransactionModel> _box;

  List<TransactionModel> getAll() {
    final list = _box.values.toList(growable: false);
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<void> upsert(TransactionModel transaction) {
    return _box.put(transaction.id, transaction);
  }

  Future<void> delete(String id) {
    return _box.delete(id);
  }

  Future<void> clear() {
    return _box.clear();
  }
}
