import 'package:hive_flutter/hive_flutter.dart';

import '../../core/constants/app_constants.dart';
import '../models/budget_model.dart';
import '../models/goal_model.dart';
import '../models/transaction_model.dart';

class HiveStorage {
  HiveStorage._();

  static Future<void> initialize() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TransactionTypeAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(TransactionModelAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(BudgetModelAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(GoalModelAdapter());
    }

    await Hive.openBox<TransactionModel>(AppConstants.transactionsBox);
    await Hive.openBox<BudgetModel>(AppConstants.budgetsBox);
    await Hive.openBox<GoalModel>(AppConstants.goalsBox);
  }
}
