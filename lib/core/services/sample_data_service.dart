import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/budget_model.dart';
import '../../data/models/goal_model.dart';
import '../../data/models/transaction_model.dart';
import '../../data/repositories/budget_repository.dart';
import '../../data/repositories/goal_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/transaction_repository.dart';

class SampleDataService {
  SampleDataService({
    required TransactionRepository transactionRepository,
    required BudgetRepository budgetRepository,
    required GoalRepository goalRepository,
    required SettingsRepository settingsRepository,
  }) : _transactions = transactionRepository,
       _budgets = budgetRepository,
       _goals = goalRepository,
       _settings = settingsRepository;

  final TransactionRepository _transactions;
  final BudgetRepository _budgets;
  final GoalRepository _goals;
  final SettingsRepository _settings;
  final Uuid _uuid = const Uuid();

  Future<void> seedIfNeeded() async {
    final alreadySeeded = _settings.isSampleDataSeeded();
    if (alreadySeeded) return;

    if (_transactions.getAll().isNotEmpty ||
        _budgets.getAll().isNotEmpty ||
        _goals.getAll().isNotEmpty) {
      await _settings.setSampleDataSeeded(true);
      return;
    }

    await seedNow();
    await _settings.setSampleDataSeeded(true);
  }

  Future<void> resetAndSeed() async {
    await _transactions.clear();
    await _budgets.clear();
    await _goals.clear();
    await seedNow();
    await _settings.setSampleDataSeeded(true);
  }

  Future<void> seedNow() async {
    final now = DateTime.now();

    final sampleTransactions = [
      TransactionModel(
        id: _uuid.v4(),
        title: 'Айлық жалақы',
        amount: 3200,
        type: TransactionType.income,
        categoryId: 'salary',
        date: DateTime(now.year, now.month, 1),
        note: 'Негізгі табыс',
        paymentMethod: 'Банк аударымы',
      ),
      TransactionModel(
        id: _uuid.v4(),
        title: 'Азық-түлік',
        amount: 82.5,
        type: TransactionType.expense,
        categoryId: 'food',
        date: now.subtract(const Duration(days: 1)),
        note: 'Апталық дүкен',
        paymentMethod: 'Карта',
      ),
      TransactionModel(
        id: _uuid.v4(),
        title: 'Такси',
        amount: 18.2,
        type: TransactionType.expense,
        categoryId: 'transport',
        date: now.subtract(const Duration(days: 2)),
        note: 'Әуежайға жол',
        paymentMethod: 'Қолма-қол',
      ),
      TransactionModel(
        id: _uuid.v4(),
        title: 'Фриланс жоба',
        amount: 450,
        type: TransactionType.income,
        categoryId: 'freelance',
        date: now.subtract(const Duration(days: 4)),
        note: 'Лендинг дизайны',
        paymentMethod: 'Банк аударымы',
      ),
      TransactionModel(
        id: _uuid.v4(),
        title: 'Кино кеші',
        amount: 26,
        type: TransactionType.expense,
        categoryId: 'entertainment',
        date: now.subtract(const Duration(days: 5)),
        note: 'Билет және жеңіл тағам',
        paymentMethod: 'Карта',
      ),
      TransactionModel(
        id: _uuid.v4(),
        title: 'Электр төлемі',
        amount: 74,
        type: TransactionType.expense,
        categoryId: 'bills',
        date: now.subtract(const Duration(days: 6)),
        note: 'Ай сайынғы коммуналдық төлем',
        paymentMethod: 'Банк аударымы',
      ),
      TransactionModel(
        id: _uuid.v4(),
        title: 'Демалыс сапары',
        amount: 230,
        type: TransactionType.expense,
        categoryId: 'travel',
        date: now.subtract(const Duration(days: 10)),
        note: 'Пойыз және қонақүй',
        paymentMethod: 'Карта',
      ),
      TransactionModel(
        id: _uuid.v4(),
        title: 'Өткен айдағы кешкі ас',
        amount: 58,
        type: TransactionType.expense,
        categoryId: 'food',
        date: DateTime(now.year, now.month - 1, 18),
        note: 'Отбасылық ас',
        paymentMethod: 'Карта',
      ),
    ];

    for (final transaction in sampleTransactions) {
      await _transactions.upsert(transaction);
    }

    final monthKey = Formatters.monthKey(DateTime(now.year, now.month));

    final sampleBudgets = [
      BudgetModel(
        id: _uuid.v4(),
        monthKey: monthKey,
        limit: 1800,
        createdAt: now,
      ),
      BudgetModel(
        id: _uuid.v4(),
        monthKey: monthKey,
        categoryId: 'food',
        limit: 500,
        createdAt: now,
      ),
      BudgetModel(
        id: _uuid.v4(),
        monthKey: monthKey,
        categoryId: 'transport',
        limit: 220,
        createdAt: now,
      ),
      BudgetModel(
        id: _uuid.v4(),
        monthKey: monthKey,
        categoryId: 'entertainment',
        limit: 180,
        createdAt: now,
      ),
    ];

    for (final budget in sampleBudgets) {
      await _budgets.upsert(budget);
    }

    final sampleGoals = [
      GoalModel(
        id: _uuid.v4(),
        title: 'Қауіпсіздік қоры',
        targetAmount: 5000,
        currentAmount: 1900,
        deadline: now.add(const Duration(days: 180)),
        colorValue: Colors.blue.toARGB32(),
        iconCodePoint: Icons.shield_rounded.codePoint,
        createdAt: now,
      ),
      GoalModel(
        id: _uuid.v4(),
        title: 'Жазғы демалыс',
        targetAmount: 2500,
        currentAmount: 640,
        deadline: now.add(const Duration(days: 120)),
        colorValue: Colors.orange.toARGB32(),
        iconCodePoint: Icons.beach_access_rounded.codePoint,
        createdAt: now,
      ),
    ];

    for (final goal in sampleGoals) {
      await _goals.upsert(goal);
    }
  }
}
