import '../mock/seed_data.dart';
import '../models/category_model.dart';
import '../models/goal_model.dart';
import '../models/settings_model.dart';
import '../models/transaction_model.dart';
import '../models/wallet_model.dart';

class FinanceRepository {
  FinanceRepository();

  FinanceSettings? _settings;
  List<FinanceWallet>? _wallets;
  List<FinanceCategory>? _categories;
  List<FinanceGoal>? _goals;
  List<FinanceTransaction>? _transactions;

  Future<void> ensureSeedData() async {
    _settings ??= FinanceSettings.defaults();
    _wallets ??= List<FinanceWallet>.from(SeedData.defaultWallets());
    _categories ??= List<FinanceCategory>.from(SeedData.defaultCategories());
    _goals ??= List<FinanceGoal>.from(SeedData.defaultGoals());
    _transactions ??= List<FinanceTransaction>.from(
      SeedData.defaultTransactions(),
    )..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<FinanceSettings> loadSettings() async {
    await ensureSeedData();
    return _settings!;
  }

  Future<void> saveSettings(FinanceSettings settings) async {
    _settings = settings;
  }

  Future<List<FinanceWallet>> loadWallets() async {
    await ensureSeedData();
    return List<FinanceWallet>.from(_wallets!);
  }

  Future<void> saveWallets(List<FinanceWallet> wallets) async {
    _wallets = List<FinanceWallet>.from(wallets);
  }

  Future<List<FinanceCategory>> loadCategories() async {
    await ensureSeedData();
    return List<FinanceCategory>.from(_categories!);
  }

  Future<void> saveCategories(List<FinanceCategory> categories) async {
    _categories = List<FinanceCategory>.from(categories);
  }

  Future<List<FinanceGoal>> loadGoals() async {
    await ensureSeedData();
    return List<FinanceGoal>.from(_goals!);
  }

  Future<void> saveGoals(List<FinanceGoal> goals) async {
    _goals = List<FinanceGoal>.from(goals);
  }

  Future<List<FinanceTransaction>> loadTransactions() async {
    await ensureSeedData();
    final items = List<FinanceTransaction>.from(_transactions!);
    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  Future<void> saveTransactions(List<FinanceTransaction> transactions) async {
    _transactions = List<FinanceTransaction>.from(transactions)
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> upsertTransaction(
    FinanceTransaction transaction, {
    required bool isUpdate,
  }) async {
    await ensureSeedData();

    final items = List<FinanceTransaction>.from(_transactions!);
    final index = items.indexWhere((item) => item.id == transaction.id);

    if (index == -1) {
      items.add(transaction);
    } else {
      items[index] = transaction;
    }

    items.sort((a, b) => b.date.compareTo(a.date));
    _transactions = items;
  }

  Future<void> deleteTransaction(String transactionId) async {
    await ensureSeedData();

    _transactions = _transactions!
        .where((item) => item.id != transactionId)
        .toList(growable: false)
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> clearAllData() async {
    _settings = FinanceSettings.defaults();
    _wallets = List<FinanceWallet>.from(SeedData.defaultWallets());
    _categories = List<FinanceCategory>.from(SeedData.defaultCategories());
    _goals = List<FinanceGoal>.from(SeedData.defaultGoals());
    _transactions = List<FinanceTransaction>.from(SeedData.defaultTransactions())
      ..sort((a, b) => b.date.compareTo(a.date));
  }
}