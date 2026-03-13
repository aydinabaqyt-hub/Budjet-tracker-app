import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:collection/collection.dart';

import '../../../core/constants/category_catalog.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/budget_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../../settings/providers/settings_provider.dart';
import '../../transactions/providers/transaction_providers.dart';
import '../providers/budget_providers.dart';

class BudgetsScreen extends ConsumerStatefulWidget {
  const BudgetsScreen({super.key});

  @override
  ConsumerState<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends ConsumerState<BudgetsScreen> {
  final _uuid = const Uuid();
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  String get _selectedMonthKey => Formatters.monthKey(_selectedMonth);

  Future<void> _openBudgetForm({BudgetModel? existing}) async {
    final formKey = GlobalKey<FormState>();
    final limitController = TextEditingController(
      text: existing != null ? existing.limit.toStringAsFixed(2) : '',
    );

    String? selectedCategoryId = existing?.categoryId;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            8,
            16,
            MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  existing == null ? 'Бюджет құру' : 'Бюджетті өңдеу',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                Text(
                  Formatters.monthYear(_selectedMonth),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String?>(
                  initialValue: selectedCategoryId,
                  decoration: const InputDecoration(labelText: 'Бюджет түрі'),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Жалпы айлық бюджет'),
                    ),
                    ...CategoryCatalog.forType(TransactionType.expense).map(
                      (category) => DropdownMenuItem<String?>(
                        value: category.id,
                        child: Text(category.label),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    selectedCategoryId = value;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: limitController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(labelText: 'Бюджет лимиті'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Бюджет лимиті бос болмауы керек.';
                    }
                    final parsed = double.tryParse(value);
                    if (parsed == null || parsed <= 0) {
                      return 'Дұрыс оң лимит енгізіңіз.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;

                      final allBudgets = ref.read(budgetsProvider);
                      final duplicate = allBudgets.any((budget) {
                        final isSameMonth =
                            budget.monthKey == _selectedMonthKey;
                        final isSameCategory =
                            budget.categoryId == selectedCategoryId;
                        final isDifferentRecord = budget.id != existing?.id;
                        return isSameMonth &&
                            isSameCategory &&
                            isDifferentRecord;
                      });

                      if (duplicate) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Осы айда бұл түрдегі бюджет бұрыннан бар.',
                            ),
                          ),
                        );
                        return;
                      }

                      final model = BudgetModel(
                        id: existing?.id ?? _uuid.v4(),
                        monthKey: _selectedMonthKey,
                        categoryId: selectedCategoryId,
                        limit: double.parse(limitController.text.trim()),
                        createdAt: existing?.createdAt ?? DateTime.now(),
                      );

                      await ref.read(budgetsProvider.notifier).save(model);

                      if (context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
                    child: Text(
                      existing == null ? 'Бюджет құру' : 'Өзгерісті сақтау',
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    limitController.dispose();
  }

  Future<void> _deleteBudget(BudgetModel budget) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Бюджетті өшіру керек пе?'),
        content: const Text('Бұл бюджет толық жойылады.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Болдырмау'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Өшіру'),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      await ref.read(budgetsProvider.notifier).delete(budget.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final budgets = ref.watch(budgetsProvider);
    final transactions = ref.watch(transactionsProvider);
    final settings = ref.watch(settingsProvider);

    final monthBudgets = budgets
        .where((budget) => budget.monthKey == _selectedMonthKey)
        .toList(growable: false);

    final monthTransactions = transactions
        .where((transaction) {
          return Formatters.monthKey(transaction.date) == _selectedMonthKey &&
              transaction.type == TransactionType.expense;
        })
        .toList(growable: false);

    final spentByCategory = <String, double>{};
    for (final transaction in monthTransactions) {
      spentByCategory.update(
        transaction.categoryId,
        (value) => value + transaction.amount,
        ifAbsent: () => transaction.amount,
      );
    }

    final totalSpent = monthTransactions.fold<double>(
      0,
      (sum, transaction) => sum + transaction.amount,
    );

    final overallBudget = monthBudgets
        .where((budget) => budget.isOverall)
        .firstOrNull;
    final categoryBudgets = monthBudgets
        .where((budget) => !budget.isOverall)
        .toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Бюджет'),
        actions: [
          IconButton(
            onPressed: () => _openBudgetForm(),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openBudgetForm(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Бюджет орнату'),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _selectedMonth = DateTime(
                            _selectedMonth.year,
                            _selectedMonth.month - 1,
                          );
                        });
                      },
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    Expanded(
                      child: Text(
                        Formatters.monthYear(_selectedMonth),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _selectedMonth = DateTime(
                            _selectedMonth.year,
                            _selectedMonth.month + 1,
                          );
                        });
                      },
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Айлық шолу',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Жұмсалған: ${Formatters.currency(totalSpent, settings.currencyCode)}',
                    ),
                    Text(
                      'Лимит: ${overallBudget == null ? 'Орнатылмаған' : Formatters.currency(overallBudget.limit, settings.currencyCode)}',
                    ),
                    if (overallBudget != null) ...[
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: (totalSpent / overallBudget.limit)
                            .clamp(0, 1)
                            .toDouble(),
                        minHeight: 10,
                        borderRadius: BorderRadius.circular(10),
                        color: totalSpent > overallBudget.limit
                            ? Theme.of(context).colorScheme.error
                            : Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        totalSpent > overallBudget.limit
                            ? 'Лимиттен асты: ${Formatters.currency(totalSpent - overallBudget.limit, settings.currencyCode)}'
                            : 'Қалғаны: ${Formatters.currency(overallBudget.limit - totalSpent, settings.currencyCode)}',
                        style: TextStyle(
                          color: totalSpent > overallBudget.limit
                              ? Theme.of(context).colorScheme.error
                              : Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: categoryBudgets.isEmpty
                  ? const EmptyStateWidget(
                      icon: Icons.account_balance_wallet_rounded,
                      title: 'Санат бюджеттері әлі жоқ',
                      message: 'Шығынды бақылау үшін санат лимиттерін қосыңыз.',
                    )
                  : ListView.builder(
                      itemCount: categoryBudgets.length,
                      itemBuilder: (context, index) {
                        final budget = categoryBudgets[index];
                        final category = CategoryCatalog.byId(
                          budget.categoryId!,
                        );
                        final spent = spentByCategory[budget.categoryId] ?? 0;
                        final progress = (spent / budget.limit)
                            .clamp(0, 1)
                            .toDouble();
                        final remaining = budget.limit - spent;
                        final isWarning = progress >= 0.8 && progress < 1;
                        final isExceeded = progress >= 1;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: category.color
                                          .withValues(alpha: 0.15),
                                      foregroundColor: category.color,
                                      child: Icon(category.icon, size: 20),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        category.label,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                    PopupMenuButton<String>(
                                      onSelected: (value) {
                                        if (value == 'өңдеу') {
                                          _openBudgetForm(existing: budget);
                                        }
                                        if (value == 'өшіру') {
                                          _deleteBudget(budget);
                                        }
                                      },
                                      itemBuilder: (_) => const [
                                        PopupMenuItem(
                                          value: 'өңдеу',
                                          child: Text('Өңдеу'),
                                        ),
                                        PopupMenuItem(
                                          value: 'өшіру',
                                          child: Text('Өшіру'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 9,
                                  borderRadius: BorderRadius.circular(10),
                                  color: isExceeded
                                      ? Theme.of(context).colorScheme.error
                                      : isWarning
                                      ? Colors.orange
                                      : Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${Formatters.currency(spent, settings.currencyCode)} / ${Formatters.currency(budget.limit, settings.currencyCode)}',
                                    ),
                                    Text(
                                      isExceeded
                                          ? 'Асып кетті'
                                          : 'Қалғаны: ${Formatters.currency(remaining, settings.currencyCode)}',
                                      style: TextStyle(
                                        color: isExceeded
                                            ? Theme.of(
                                                context,
                                              ).colorScheme.error
                                            : isWarning
                                            ? Colors.orange
                                            : Theme.of(
                                                context,
                                              ).colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
