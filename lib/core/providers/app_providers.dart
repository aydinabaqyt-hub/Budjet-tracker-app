import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/services/export_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/sample_data_service.dart';
import '../../data/models/budget_model.dart';
import '../../data/models/goal_model.dart';
import '../../data/models/transaction_model.dart';
import '../../data/repositories/budget_repository.dart';
import '../../data/repositories/goal_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/transaction_repository.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences is initialized in main.dart');
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  throw UnimplementedError('NotificationService is initialized in main.dart');
});

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  final box = Hive.box<TransactionModel>(AppConstants.transactionsBox);
  return TransactionRepository(box);
});

final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  final box = Hive.box<BudgetModel>(AppConstants.budgetsBox);
  return BudgetRepository(box);
});

final goalRepositoryProvider = Provider<GoalRepository>((ref) {
  final box = Hive.box<GoalModel>(AppConstants.goalsBox);
  return GoalRepository(box);
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SettingsRepository(prefs);
});

final exportServiceProvider = Provider<ExportService>((ref) {
  return const ExportService();
});

final sampleDataServiceProvider = Provider<SampleDataService>((ref) {
  return SampleDataService(
    transactionRepository: ref.watch(transactionRepositoryProvider),
    budgetRepository: ref.watch(budgetRepositoryProvider),
    goalRepository: ref.watch(goalRepositoryProvider),
    settingsRepository: ref.watch(settingsRepositoryProvider),
  );
});
