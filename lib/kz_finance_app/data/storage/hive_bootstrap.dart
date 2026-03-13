import 'package:hive_flutter/hive_flutter.dart';

import '../models/category_model.dart';
import '../models/goal_model.dart';
import '../models/settings_model.dart';
import '../models/transaction_model.dart';
import '../models/wallet_model.dart';

class HiveBootstrap {
  HiveBootstrap._();

  static const String transactionsBox = 'finance_transactions_v3';
  static const String walletsBox = 'finance_wallets_v3';
  static const String categoriesBox = 'finance_categories_v3';
  static const String goalsBox = 'finance_goals_v3';
  static const String settingsBox = 'finance_settings_v3';

  static Future<void> initialize() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(30)) {
      Hive.registerAdapter(FinanceTransactionAdapter());
    }
    if (!Hive.isAdapterRegistered(31)) {
      Hive.registerAdapter(FinanceTransactionTypeAdapter());
    }
    if (!Hive.isAdapterRegistered(32)) {
      Hive.registerAdapter(FinanceWalletAdapter());
    }
    if (!Hive.isAdapterRegistered(33)) {
      Hive.registerAdapter(FinanceCategoryAdapter());
    }
    if (!Hive.isAdapterRegistered(34)) {
      Hive.registerAdapter(FinanceGoalAdapter());
    }
    if (!Hive.isAdapterRegistered(35)) {
      Hive.registerAdapter(FinanceSettingsAdapter());
    }

    await Future.wait([
      Hive.openBox<FinanceTransaction>(transactionsBox),
      Hive.openBox<FinanceWallet>(walletsBox),
      Hive.openBox<FinanceCategory>(categoriesBox),
      Hive.openBox<FinanceGoal>(goalsBox),
      Hive.openBox<FinanceSettings>(settingsBox),
    ]);
  }
}
