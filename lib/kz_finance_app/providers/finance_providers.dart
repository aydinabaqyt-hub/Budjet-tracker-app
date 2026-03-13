import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../data/models/category_model.dart';
import '../data/models/goal_model.dart';
import '../data/models/settings_model.dart';
import '../data/models/transaction_model.dart';
import '../data/models/wallet_model.dart';
import '../data/services/auth_service.dart';
import '../data/storage/finance_repository.dart';

final financeRepositoryProvider = Provider<FinanceRepository>((ref) {
  throw UnimplementedError('FinanceRepository is provided in main.dart');
});

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

final authStateChangesProvider = StreamProvider<dynamic>((ref) {
  return ref.watch(authServiceProvider).authStateChanges();
});

final appBootstrapProvider = Provider<AppBootstrapController>((ref) {
  return AppBootstrapController(ref);
});

class AppBootstrapController {
  AppBootstrapController(this._ref);

  final Ref _ref;

  Future<void> loadForCurrentUser() async {
    final auth = _ref.read(authServiceProvider);
    if (!auth.isSignedIn) {
      await clearInMemory();
      return;
    }

    final repo = _ref.read(financeRepositoryProvider);
    await repo.ensureSeedData();

    await Future.wait([
      _ref.read(settingsProvider.notifier).load(),
      _ref.read(walletsProvider.notifier).load(),
      _ref.read(categoriesProvider.notifier).load(),
      _ref.read(goalsProvider.notifier).load(),
      _ref.read(transactionsProvider.notifier).load(),
    ]);
  }

  Future<void> clearInMemory() async {
    _ref.read(settingsProvider.notifier).clearState();
    _ref.read(walletsProvider.notifier).clearState();
    _ref.read(categoriesProvider.notifier).clearState();
    _ref.read(goalsProvider.notifier).clearState();
    _ref.read(transactionsProvider.notifier).clearState();
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, FinanceSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<FinanceSettings> {
  @override
  FinanceSettings build() => FinanceSettings.defaults();

  Future<void> load() async {
    final auth = ref.read(authServiceProvider);
    if (!auth.isSignedIn) {
      clearState();
      return;
    }

    state = await ref.read(financeRepositoryProvider).loadSettings();
  }

  void clearState() {
    state = FinanceSettings.defaults();
  }

  Future<void> setCurrency(String value) async {
    state = state.copyWith(currency: value);
    final auth = ref.read(authServiceProvider);
    if (auth.isSignedIn) {
      await ref.read(financeRepositoryProvider).saveSettings(state);
    }
  }

  Future<void> setDailyNotifications(bool value) async {
    state = state.copyWith(dailyNotifications: value);
    final auth = ref.read(authServiceProvider);
    if (auth.isSignedIn) {
      await ref.read(financeRepositoryProvider).saveSettings(state);
    }
  }

  Future<void> setTipsNotifications(bool value) async {
    state = state.copyWith(tipsNotifications: value);
    final auth = ref.read(authServiceProvider);
    if (auth.isSignedIn) {
      await ref.read(financeRepositoryProvider).saveSettings(state);
    }
  }

  Future<void> setDebtsEnabled(bool value) async {
    state = state.copyWith(debtsEnabled: value);
    final auth = ref.read(authServiceProvider);
    if (auth.isSignedIn) {
      await ref.read(financeRepositoryProvider).saveSettings(state);
    }
  }

  Future<void> registerAccount({
    required String name,
    required String email,
    required String password,
  }) async {
    await ref
        .read(authServiceProvider)
        .signUp(name: name, email: email, password: password);
    await ref.read(appBootstrapProvider).loadForCurrentUser();
  }

  Future<bool> signInAccount({
    required String email,
    required String password,
  }) async {
    await ref
        .read(authServiceProvider)
        .signIn(email: email, password: password);
    await ref.read(appBootstrapProvider).loadForCurrentUser();
    return true;
  }

  Future<void> signOutAccount() async {
    await ref.read(authServiceProvider).signOut();
    await ref.read(appBootstrapProvider).clearInMemory();
  }

  Future<void> completeOnboarding() async {
    state = state.copyWith(onboardingCompleted: true);
    final auth = ref.read(authServiceProvider);
    if (auth.isSignedIn) {
      await ref.read(financeRepositoryProvider).saveSettings(state);
    }
  }
}

final walletsProvider = NotifierProvider<WalletsNotifier, List<FinanceWallet>>(
  WalletsNotifier.new,
);

class WalletsNotifier extends Notifier<List<FinanceWallet>> {
  @override
  List<FinanceWallet> build() => const [];

  Future<void> load() async {
    final auth = ref.read(authServiceProvider);
    if (!auth.isSignedIn) {
      clearState();
      return;
    }

    state = await ref.read(financeRepositoryProvider).loadWallets();
  }

  void clearState() {
    state = const [];
  }

  Future<void> setWallets(List<FinanceWallet> wallets) async {
    state = wallets;
    final auth = ref.read(authServiceProvider);
    if (auth.isSignedIn) {
      await ref.read(financeRepositoryProvider).saveWallets(wallets);
    }
  }

  Future<void> addWallet(String name) async {
    final random = Random();
    final colors = [0xFF79B5E8, 0xFFF15A4A, 0xFF7A68EE, 0xFF55C18A];
    final iconKeys = ['wallet', 'card', 'wallet', 'card'];

    await addWalletCustom(
      name: name,
      iconKey: iconKeys[random.nextInt(iconKeys.length)],
      colorValue: colors[random.nextInt(colors.length)],
    );
  }

  Future<String?> addWalletCustom({
    required String name,
    required String iconKey,
    required int colorValue,
    double initialBalance = 0,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    final wallet = FinanceWallet(
      id: const Uuid().v4(),
      name: trimmed,
      balance: initialBalance,
      iconKey: iconKey,
      colorValue: colorValue,
    );

    final updated = [...state, wallet];
    state = updated;

    final auth = ref.read(authServiceProvider);
    if (auth.isSignedIn) {
      await ref.read(financeRepositoryProvider).saveWallets(updated);
    }

    return wallet.id;
  }

  Future<void> renameWallet({
    required String walletId,
    required String newName,
  }) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) {
      return;
    }

    final updated = state
        .map(
          (wallet) =>
              wallet.id == walletId ? wallet.copyWith(name: trimmed) : wallet,
        )
        .toList(growable: false);

    state = updated;

    final auth = ref.read(authServiceProvider);
    if (auth.isSignedIn) {
      await ref.read(financeRepositoryProvider).saveWallets(updated);
    }
  }

  Future<void> applyTransactionDiff({
    FinanceTransaction? oldTransaction,
    FinanceTransaction? newTransaction,
  }) async {
    if (oldTransaction == null && newTransaction == null) {
      return;
    }

    final balances = <String, double>{
      for (final wallet in state) wallet.id: wallet.balance,
    };

    if (oldTransaction != null) {
      final previous = balances[oldTransaction.walletId];
      if (previous != null) {
        balances[oldTransaction.walletId] = previous - _effect(oldTransaction);
      }
    }

    if (newTransaction != null) {
      final previous = balances[newTransaction.walletId];
      if (previous != null) {
        balances[newTransaction.walletId] = previous + _effect(newTransaction);
      }
    }

    final updated = state
        .map(
          (wallet) =>
              wallet.copyWith(balance: balances[wallet.id] ?? wallet.balance),
        )
        .toList(growable: false);

    state = updated;

    final auth = ref.read(authServiceProvider);
    if (auth.isSignedIn) {
      await ref.read(financeRepositoryProvider).saveWallets(updated);
    }
  }

  double _effect(FinanceTransaction tx) {
    return tx.type == FinanceTransactionType.income ? tx.amount : -tx.amount;
  }
}

final categoriesProvider =
    NotifierProvider<CategoriesNotifier, List<FinanceCategory>>(
      CategoriesNotifier.new,
    );

class CategoriesNotifier extends Notifier<List<FinanceCategory>> {
  @override
  List<FinanceCategory> build() => const [];

  Future<void> load() async {
    final auth = ref.read(authServiceProvider);
    if (!auth.isSignedIn) {
      clearState();
      return;
    }

    state = await ref.read(financeRepositoryProvider).loadCategories();
  }

  void clearState() {
    state = const [];
  }

  Future<void> toggle(String id) async {
    final updated = state
        .map(
          (item) =>
              item.id == id ? item.copyWith(selected: !item.selected) : item,
        )
        .toList(growable: false);

    state = updated;

    final auth = ref.read(authServiceProvider);
    if (auth.isSignedIn) {
      await ref.read(financeRepositoryProvider).saveCategories(updated);
    }
  }

  Future<void> setSelected(Set<String> ids) async {
    final updated = state
        .map((item) => item.copyWith(selected: ids.contains(item.id)))
        .toList(growable: false);

    state = updated;

    final auth = ref.read(authServiceProvider);
    if (auth.isSignedIn) {
      await ref.read(financeRepositoryProvider).saveCategories(updated);
    }
  }

  Future<void> renameCategory({
    required String categoryId,
    required String newName,
  }) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) {
      return;
    }

    final updated = state
        .map(
          (category) => category.id == categoryId
              ? category.copyWith(name: trimmed)
              : category,
        )
        .toList(growable: false);

    state = updated;

    final auth = ref.read(authServiceProvider);
    if (auth.isSignedIn) {
      await ref.read(financeRepositoryProvider).saveCategories(updated);
    }
  }

  Future<void> addCategory(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }

    final random = Random();
    const iconKeys = [
      'bank',
      'home',
      'soda',
      'cart',
      'taxi',
      'burger',
      'palm',
      'phone',
      'med',
      'car',
      'shoe',
      'baby',
      'plane',
      'shirt',
      'apple',
      'cake',
    ];
    const colorValues = [
      0xFFF1653B,
      0xFF6FAEDF,
      0xFFF2C945,
      0xFF1F4BAF,
      0xFFB9E455,
      0xFFD63873,
      0xFF4F525A,
      0xFF5A63E8,
    ];

    await addCategoryCustom(
      name: trimmed,
      iconKey: iconKeys[random.nextInt(iconKeys.length)],
      colorValue: colorValues[random.nextInt(colorValues.length)],
    );
  }

  Future<String?> addCategoryCustom({
    required String name,
    required String iconKey,
    required int colorValue,
    List<String> subCategories = const [],
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    final normalizedSubCategories = subCategories
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toSet()
        .toList(growable: false);

    final category = FinanceCategory(
      id: const Uuid().v4(),
      name: trimmed,
      iconKey: iconKey,
      colorValue: colorValue,
      selected: true,
      subCategories: normalizedSubCategories,
    );

    final updated = [...state, category];
    state = updated;

    final auth = ref.read(authServiceProvider);
    if (auth.isSignedIn) {
      await ref.read(financeRepositoryProvider).saveCategories(updated);
    }

    return category.id;
  }
}

final goalsProvider = NotifierProvider<GoalsNotifier, List<FinanceGoal>>(
  GoalsNotifier.new,
);

class GoalsNotifier extends Notifier<List<FinanceGoal>> {
  @override
  List<FinanceGoal> build() => const [];

  Future<void> load() async {
    final auth = ref.read(authServiceProvider);
    if (!auth.isSignedIn) {
      clearState();
      return;
    }

    state = await ref.read(financeRepositoryProvider).loadGoals();
  }

  void clearState() {
    state = const [];
  }

  Future<void> selectGoal(String id) async {
    final updated = state
        .map((goal) => goal.copyWith(selected: goal.id == id))
        .toList(growable: false);

    state = updated;

    final auth = ref.read(authServiceProvider);
    if (auth.isSignedIn) {
      await ref.read(financeRepositoryProvider).saveGoals(updated);
    }
  }

  Future<void> setMany(Set<String> selected) async {
    final updated = state
        .map((goal) => goal.copyWith(selected: selected.contains(goal.id)))
        .toList(growable: false);

    state = updated;

    final auth = ref.read(authServiceProvider);
    if (auth.isSignedIn) {
      await ref.read(financeRepositoryProvider).saveGoals(updated);
    }
  }
}

final transactionsProvider =
    NotifierProvider<TransactionsNotifier, List<FinanceTransaction>>(
      TransactionsNotifier.new,
    );

class TransactionsNotifier extends Notifier<List<FinanceTransaction>> {
  @override
  List<FinanceTransaction> build() => const [];

  Future<void> load() async {
    final auth = ref.read(authServiceProvider);
    if (!auth.isSignedIn) {
      clearState();
      return;
    }

    state = await ref.read(financeRepositoryProvider).loadTransactions();
  }

  void clearState() {
    state = const [];
  }

  Future<void> add({
    required String title,
    required double amount,
    required FinanceTransactionType type,
    required String walletId,
    required String categoryId,
    String note = '',
    DateTime? date,
  }) async {
    final now = DateTime.now();
    final transaction = FinanceTransaction(
      id: const Uuid().v4(),
      title: title,
      amount: amount,
      type: type,
      walletId: walletId,
      categoryId: categoryId,
      date: date ?? now,
      note: note,
      createdAt: now,
      updatedAt: now,
    );

    final previous = state;
    final updated = [transaction, ...state]
      ..sort((a, b) => b.date.compareTo(a.date));
    state = updated;

    try {
      final repo = ref.read(financeRepositoryProvider);
      await repo.upsertTransaction(transaction, isUpdate: false);
      await ref
          .read(walletsProvider.notifier)
          .applyTransactionDiff(newTransaction: transaction);
    } catch (_) {
      state = previous;
      rethrow;
    }
  }

  Future<void> update(FinanceTransaction transaction) async {
    final index = state.indexWhere((item) => item.id == transaction.id);
    if (index == -1) {
      return;
    }

    final previous = state;
    final old = state[index];
    final now = DateTime.now();
    final nextTx = transaction.copyWith(
      createdAt: old.createdAt ?? transaction.createdAt,
      updatedAt: now,
    );

    final updated = [...state];
    updated[index] = nextTx;
    updated.sort((a, b) => b.date.compareTo(a.date));
    state = updated;

    try {
      await ref
          .read(financeRepositoryProvider)
          .upsertTransaction(nextTx, isUpdate: true);
      await ref
          .read(walletsProvider.notifier)
          .applyTransactionDiff(oldTransaction: old, newTransaction: nextTx);
    } catch (_) {
      state = previous;
      rethrow;
    }
  }

  Future<void> delete(String transactionId) async {
    final index = state.indexWhere((item) => item.id == transactionId);
    if (index == -1) {
      return;
    }

    final previous = state;
    final removing = state[index];

    state =
        state.where((item) => item.id != transactionId).toList(growable: false)
          ..sort((a, b) => b.date.compareTo(a.date));

    try {
      await ref
          .read(financeRepositoryProvider)
          .deleteTransaction(transactionId);
      await ref
          .read(walletsProvider.notifier)
          .applyTransactionDiff(oldTransaction: removing);
    } catch (_) {
      state = previous;
      rethrow;
    }
  }

  Future<void> transfer({
    required String fromWalletId,
    required String toWalletId,
    required double amount,
    String note = '',
    DateTime? date,
  }) async {
    if (fromWalletId == toWalletId || amount <= 0) {
      return;
    }

    final now = DateTime.now();
    final txDate = date ?? now;

    final outTx = FinanceTransaction(
      id: const Uuid().v4(),
      title: 'Әмияндар арасында аударым',
      amount: amount,
      type: FinanceTransactionType.expense,
      walletId: fromWalletId,
      categoryId: 'transfer',
      date: txDate,
      note: note,
      createdAt: now,
      updatedAt: now,
    );

    final inTx = FinanceTransaction(
      id: const Uuid().v4(),
      title: 'Әмияндар арасында аударым',
      amount: amount,
      type: FinanceTransactionType.income,
      walletId: toWalletId,
      categoryId: 'transfer',
      date: txDate,
      note: note,
      createdAt: now,
      updatedAt: now,
    );

    final previous = state;
    final updated = [inTx, outTx, ...state]
      ..sort((a, b) => b.date.compareTo(a.date));
    state = updated;

    try {
      final repo = ref.read(financeRepositoryProvider);
      await repo.upsertTransaction(outTx, isUpdate: false);
      await repo.upsertTransaction(inTx, isUpdate: false);
      await ref
          .read(walletsProvider.notifier)
          .applyTransactionDiff(newTransaction: outTx);
      await ref
          .read(walletsProvider.notifier)
          .applyTransactionDiff(newTransaction: inTx);
    } catch (_) {
      state = previous;
      rethrow;
    }
  }
}

final totalIncomeProvider = Provider<double>((ref) {
  return ref
      .watch(transactionsProvider)
      .where((tx) => tx.type == FinanceTransactionType.income)
      .fold(0.0, (sum, tx) => sum + tx.amount);
});

final totalExpenseProvider = Provider<double>((ref) {
  return ref
      .watch(transactionsProvider)
      .where((tx) => tx.type == FinanceTransactionType.expense)
      .fold(0.0, (sum, tx) => sum + tx.amount);
});

final totalBalanceProvider = Provider<double>((ref) {
  return ref.watch(totalIncomeProvider) - ref.watch(totalExpenseProvider);
});

final expensesByCategoryProvider = Provider<Map<String, double>>((ref) {
  final map = <String, double>{};
  for (final tx in ref.watch(transactionsProvider)) {
    if (tx.type != FinanceTransactionType.expense) {
      continue;
    }
    map.update(
      tx.categoryId,
      (value) => value + tx.amount,
      ifAbsent: () => tx.amount,
    );
  }
  return map;
});