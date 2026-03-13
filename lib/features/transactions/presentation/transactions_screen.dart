import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/category_catalog.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/transaction_model.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../../../shared/widgets/transaction_tile.dart';
import '../../settings/providers/settings_provider.dart';
import '../providers/transaction_providers.dart';
import 'transaction_form_screen.dart';

enum TransactionSort { newest, oldest, highestAmount }

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _searchController = TextEditingController();

  TransactionType? _selectedType;
  String? _selectedCategoryId;
  DateTimeRange? _selectedDateRange;
  TransactionSort _sort = TransactionSort.newest;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openForm([TransactionModel? transaction]) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TransactionFormScreen(transaction: transaction),
      ),
    );
  }

  Future<bool> _confirmDeletion() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Транзакцияны өшіру керек пе?'),
        content: const Text('Бұл әрекетті қайтару мүмкін емес.'),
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

    return result ?? false;
  }

  List<TransactionModel> _applyFilters(List<TransactionModel> transactions) {
    var filtered = transactions.where((transaction) {
      final query = _searchController.text.trim().toLowerCase();
      final matchesQuery =
          query.isEmpty ||
          transaction.title.toLowerCase().contains(query) ||
          transaction.note.toLowerCase().contains(query);

      final matchesType =
          _selectedType == null || transaction.type == _selectedType;
      final matchesCategory =
          _selectedCategoryId == null ||
          transaction.categoryId == _selectedCategoryId;

      final matchesDateRange =
          _selectedDateRange == null ||
          (transaction.date.isAfter(
                _selectedDateRange!.start.subtract(const Duration(days: 1)),
              ) &&
              transaction.date.isBefore(
                _selectedDateRange!.end.add(const Duration(days: 1)),
              ));

      return matchesQuery && matchesType && matchesCategory && matchesDateRange;
    }).toList();

    switch (_sort) {
      case TransactionSort.newest:
        filtered.sort((a, b) => b.date.compareTo(a.date));
      case TransactionSort.oldest:
        filtered.sort((a, b) => a.date.compareTo(b.date));
      case TransactionSort.highestAmount:
        filtered.sort((a, b) => b.amount.compareTo(a.amount));
    }

    return filtered;
  }

  Future<void> _showTransactionDetails(
    TransactionModel transaction,
    String currencyCode,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        final category = CategoryCatalog.byId(transaction.categoryId);

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: category.color.withValues(alpha: 0.15),
                      foregroundColor: category.color,
                      child: Icon(category.icon),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        transaction.title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Сома: ${Formatters.currency(transaction.amount, currencyCode)}',
                ),
                Text('Түрі: ${transaction.type.label}'),
                Text('Санат: ${category.label}'),
                Text('Күні: ${Formatters.date(transaction.date)}'),
                if (transaction.paymentMethod != null)
                  Text('Төлем: ${transaction.paymentMethod}'),
                if (transaction.note.isNotEmpty)
                  Text('Ескертпе: ${transaction.note}'),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.edit_rounded),
                        label: const Text('Өңдеу'),
                        onPressed: () {
                          Navigator.of(context).pop();
                          _openForm(transaction);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.tonalIcon(
                        icon: const Icon(Icons.delete_rounded),
                        label: const Text('Өшіру'),
                        onPressed: () async {
                          final shouldDelete = await _confirmDeletion();
                          if (shouldDelete) {
                            await ref
                                .read(transactionsProvider.notifier)
                                .delete(transaction.id);
                          }
                          if (mounted && context.mounted) {
                            Navigator.of(context).pop();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final transactions = ref.watch(transactionsProvider);
    final settings = ref.watch(settingsProvider);
    final filtered = _applyFilters(transactions);

    final allCategories = _selectedType == null
        ? CategoryCatalog.all
        : CategoryCatalog.forType(_selectedType!);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Транзакциялар'),
        actions: [
          IconButton(
            onPressed: _openForm,
            icon: const Icon(Icons.add_rounded),
            tooltip: 'Транзакция қосу',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Қосу'),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Атауы не ескертпе бойынша іздеу',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  setState(() => _searchController.clear());
                                },
                                icon: const Icon(Icons.close_rounded),
                              )
                            : null,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<TransactionType?>(
                            initialValue: _selectedType,
                            decoration: const InputDecoration(
                              labelText: 'Түрі',
                            ),
                            items: const [
                              DropdownMenuItem<TransactionType?>(
                                value: null,
                                child: Text('Барлығы'),
                              ),
                              DropdownMenuItem<TransactionType?>(
                                value: TransactionType.income,
                                child: Text('Кіріс'),
                              ),
                              DropdownMenuItem<TransactionType?>(
                                value: TransactionType.expense,
                                child: Text('Шығыс'),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _selectedType = value;
                                if (_selectedCategoryId != null &&
                                    !allCategories.any(
                                      (item) => item.id == _selectedCategoryId,
                                    )) {
                                  _selectedCategoryId = null;
                                }
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String?>(
                            initialValue: _selectedCategoryId,
                            decoration: const InputDecoration(
                              labelText: 'Санат',
                            ),
                            items: [
                              const DropdownMenuItem<String?>(
                                value: null,
                                child: Text('Барлығы'),
                              ),
                              ...allCategories.map(
                                (category) => DropdownMenuItem<String?>(
                                  value: category.id,
                                  child: Text(category.label),
                                ),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() => _selectedCategoryId = value);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<TransactionSort>(
                            initialValue: _sort,
                            decoration: const InputDecoration(
                              labelText: 'Сұрыптау',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: TransactionSort.newest,
                                child: Text('Жаңасы алдымен'),
                              ),
                              DropdownMenuItem(
                                value: TransactionSort.oldest,
                                child: Text('Ескісі алдымен'),
                              ),
                              DropdownMenuItem(
                                value: TransactionSort.highestAmount,
                                child: Text('Ең жоғары сома'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _sort = value);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.date_range_rounded),
                            label: Text(
                              _selectedDateRange == null
                                  ? 'Күн аралығы'
                                  : '${Formatters.shortDate(_selectedDateRange!.start)} - '
                                        '${Formatters.shortDate(_selectedDateRange!.end)}',
                              overflow: TextOverflow.ellipsis,
                            ),
                            onPressed: () async {
                              final range = await showDateRangePicker(
                                context: context,
                                firstDate: DateTime(2020),
                                lastDate: DateTime.now().add(
                                  const Duration(days: 365),
                                ),
                                initialDateRange: _selectedDateRange,
                              );

                              if (range != null) {
                                setState(() => _selectedDateRange = range);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                            _selectedType = null;
                            _selectedCategoryId = null;
                            _selectedDateRange = null;
                            _sort = TransactionSort.newest;
                          });
                        },
                        child: const Text('Сүзгіні тазалау'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: filtered.isEmpty
                  ? const EmptyStateWidget(
                      icon: Icons.receipt_long_rounded,
                      title: 'Транзакциялар табылмады',
                      message:
                          'Көбірек нәтиже үшін транзакция қосыңыз немесе сүзгіні өзгертіңіз.',
                    )
                  : ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final transaction = filtered[index];
                        final currentDate = DateTime(
                          transaction.date.year,
                          transaction.date.month,
                          transaction.date.day,
                        );

                        final previousDate = index == 0
                            ? null
                            : DateTime(
                                filtered[index - 1].date.year,
                                filtered[index - 1].date.month,
                                filtered[index - 1].date.day,
                              );

                        final showHeader =
                            index == 0 || previousDate != currentDate;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (showHeader)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(2, 8, 2, 8),
                                child: Text(
                                  Formatters.dayGroup(transaction.date),
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                            Dismissible(
                              key: ValueKey(transaction.id),
                              direction: DismissDirection.endToStart,
                              confirmDismiss: (_) => _confirmDeletion(),
                              background: Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.errorContainer,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                child: Icon(
                                  Icons.delete_rounded,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onErrorContainer,
                                ),
                              ),
                              onDismissed: (_) {
                                ref
                                    .read(transactionsProvider.notifier)
                                    .delete(transaction.id);
                              },
                              child: TransactionTile(
                                transaction: transaction,
                                currencyCode: settings.currencyCode,
                                onTap: () => _showTransactionDetails(
                                  transaction,
                                  settings.currencyCode,
                                ),
                              ),
                            ),
                          ],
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
