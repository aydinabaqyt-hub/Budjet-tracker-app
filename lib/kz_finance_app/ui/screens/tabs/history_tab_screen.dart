import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/transaction_model.dart';
import '../../../providers/finance_providers.dart';
import '../../../theme/formatters.dart';
import '../../widgets/add_transaction_sheet.dart';
import '../../widgets/finance_icon.dart';

class HistoryTabScreen extends ConsumerStatefulWidget {
  const HistoryTabScreen({super.key});

  @override
  ConsumerState<HistoryTabScreen> createState() => _HistoryTabScreenState();
}

class _HistoryTabScreenState extends ConsumerState<HistoryTabScreen> {
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  FinanceTransactionType? _typeFilter;

  Future<void> _editTransaction(FinanceTransaction transaction) async {
    await showAddTransactionSheet(
      context,
      ref,
      editingTransaction: transaction,
      initialType: transaction.type,
      initialWalletId: transaction.walletId,
      initialCategoryId: transaction.categoryId,
      initialTitle: transaction.title,
    );
  }

  Future<void> _deleteTransaction(FinanceTransaction transaction) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Операцияны жою'),
        content: const Text('Бұл операцияны өшіргіңіз келе ме?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Болдырмау'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Жою'),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    try {
      await ref.read(transactionsProvider.notifier).delete(transaction.id);
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Жою қатесі: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final transactions = ref.watch(transactionsProvider);
    final wallets = ref.watch(walletsProvider);
    final categories = ref.watch(categoriesProvider);

    final filtered =
        transactions
            .where((tx) {
              final inMonth =
                  tx.date.year == _selectedMonth.year &&
                  tx.date.month == _selectedMonth.month;
              if (!inMonth) {
                return false;
              }
              if (_typeFilter != null && tx.type != _typeFilter) {
                return false;
              }
              return true;
            })
            .toList(growable: false)
          ..sort((a, b) => b.date.compareTo(a.date));

    final income = filtered
        .where((tx) => tx.type == FinanceTransactionType.income)
        .fold<double>(0, (sum, tx) => sum + tx.amount);
    final expense = filtered
        .where((tx) => tx.type == FinanceTransactionType.expense)
        .fold<double>(0, (sum, tx) => sum + tx.amount);
    final balance = income - expense;

    final grouped = <DateTime, List<FinanceTransaction>>{};
    for (final tx in filtered) {
      final day = DateTime(tx.date.year, tx.date.month, tx.date.day);
      grouped.putIfAbsent(day, () => []).add(tx);
    }

    final days = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      backgroundColor: Colors.black,
      floatingActionButton: FloatingActionButton.large(
        onPressed: () => showAddTransactionSheet(context, ref),
        backgroundColor: const Color(0xFF4D4F56),
        shape: const CircleBorder(),
        child: const Icon(
          Icons.add_rounded,
          size: 52,
          color: Color(0xFFC5C8D1),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
          child: Column(
            children: [
              Row(
                children: [
                  const SizedBox(width: 48),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Тарих',
                        style: TextStyle(
                          fontSize: 48 * 0.8,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _showHistoryFilters,
                    icon: const Icon(
                      Icons.filter_alt_outlined,
                      color: Color(0xFF258AFF),
                      size: 38,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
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
                    icon: const Icon(
                      Icons.chevron_left_rounded,
                      color: Color(0xFF258AFF),
                      size: 46,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _monthLabel(_selectedMonth),
                    style: const TextStyle(
                      fontSize: 46 * 0.72,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Icon(Icons.arrow_drop_down_rounded, size: 30),
                  const Spacer(),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _selectedMonth = DateTime(
                          _selectedMonth.year,
                          _selectedMonth.month + 1,
                        );
                      });
                    },
                    icon: const Icon(
                      Icons.chevron_right_rounded,
                      color: Color(0xFF258AFF),
                      size: 46,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Қалдық',
                style: TextStyle(
                  color: Color(0xFF8B8F9B),
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                KzFormatters.money(balance),
                style: const TextStyle(
                  fontSize: 64 * 0.82,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      title: 'Түсімдер',
                      amount: KzFormatters.money(income),
                      color: const Color(0xFF35E16A),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SummaryCard(
                      title: 'Шығыстар',
                      amount: KzFormatters.money(expense),
                      color: const Color(0xFFFF4A4A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Операциялар тізімі',
                  style: TextStyle(
                    fontSize: 40 * 0.8,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: filtered.isEmpty
                    ? const Center(
                        child: Text(
                          'Бұл айда операция жоқ',
                          style: TextStyle(
                            color: Color(0xFF8C919F),
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: days.length,
                        itemBuilder: (context, index) {
                          final day = days[index];
                          final dayTransactions = grouped[day]!;
                          final dayTotal = dayTransactions.fold<double>(
                            0,
                            (sum, tx) =>
                                sum +
                                (tx.type == FinanceTransactionType.income
                                    ? tx.amount
                                    : -tx.amount),
                          );

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1A1D24),
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF2A2D34),
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(22),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _weekdayDate(day),
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '${dayTotal >= 0 ? '+' : '-'}${KzFormatters.money(dayTotal.abs())}',
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                for (final tx in dayTransactions)
                                  _TransactionTile(
                                    transaction: tx,
                                    walletName: wallets
                                        .where((w) => w.id == tx.walletId)
                                        .map((w) => w.name)
                                        .firstOrNull,
                                    categoryName: categories
                                        .where((c) => c.id == tx.categoryId)
                                        .map((c) => c.name)
                                        .firstOrNull,
                                    onEdit: () => _editTransaction(tx),
                                    onDelete: () => _deleteTransaction(tx),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _monthLabel(DateTime date) {
    const months = [
      'қаңтар',
      'ақпан',
      'наурыз',
      'сәуір',
      'мамыр',
      'маусым',
      'шілде',
      'тамыз',
      'қыркүйек',
      'қазан',
      'қараша',
      'желтоқсан',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  String _weekdayDate(DateTime date) {
    const weekdays = [
      'дүйсенбі',
      'сейсенбі',
      'сәрсенбі',
      'бейсенбі',
      'жұма',
      'сенбі',
      'жексенбі',
    ];

    return '${date.day} ${_monthLabel(date)}, ${weekdays[date.weekday - 1]}';
  }

  Future<void> _showHistoryFilters() async {
    final selected = await showModalBottomSheet<FinanceTransactionType?>(
      context: context,
      backgroundColor: const Color(0xFF1A1D24),
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('Барлық операция'),
                trailing: _typeFilter == null
                    ? const Icon(Icons.check_rounded, color: Color(0xFF3E86FF))
                    : null,
                onTap: () => Navigator.of(context).pop(null),
              ),
              ListTile(
                title: const Text('Тек түсімдер'),
                trailing: _typeFilter == FinanceTransactionType.income
                    ? const Icon(Icons.check_rounded, color: Color(0xFF3E86FF))
                    : null,
                onTap: () =>
                    Navigator.of(context).pop(FinanceTransactionType.income),
              ),
              ListTile(
                title: const Text('Тек шығыстар'),
                trailing: _typeFilter == FinanceTransactionType.expense
                    ? const Icon(Icons.check_rounded, color: Color(0xFF3E86FF))
                    : null,
                onTap: () =>
                    Navigator.of(context).pop(FinanceTransactionType.expense),
              ),
              ListTile(
                title: const Text('Айды таңдау'),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedMonth,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                    locale: const Locale('kk', 'KZ'),
                  );
                  if (picked != null && mounted) {
                    setState(
                      () =>
                          _selectedMonth = DateTime(picked.year, picked.month),
                    );
                  }
                  if (context.mounted) {
                    Navigator.of(context).pop(_typeFilter);
                  }
                },
              ),
            ],
          ),
        );
      },
    );

    if (!mounted) {
      return;
    }
    setState(() => _typeFilter = selected);
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.amount,
    required this.color,
  });

  final String title;
  final String amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2D34),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF9FA5B1),
              fontSize: 20 * 0.85,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            amount,
            style: TextStyle(
              fontSize: 42 * 0.72,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({
    required this.transaction,
    required this.walletName,
    required this.categoryName,
    required this.onEdit,
    required this.onDelete,
  });

  final FinanceTransaction transaction;
  final String? walletName;
  final String? categoryName;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == FinanceTransactionType.income;

    final icon = isIncome
        ? Icons.attach_money_rounded
        : categoryIcon(_mapCategoryToIconKey(transaction.categoryId));

    final color = isIncome ? const Color(0xFF95D14A) : const Color(0xFF4D86F0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Icon(icon, color: Colors.white, size: 30),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.title,
                  style: const TextStyle(
                    fontSize: 28 * 0.75,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  walletName ?? categoryName ?? 'Белгісіз',
                  style: const TextStyle(
                    color: Color(0xFF9FA5B1),
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            color: const Color(0xFF2A2D34),
            onSelected: (value) {
              if (value == 'edit') {
                onEdit();
                return;
              }
              if (value == 'delete') {
                onDelete();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem<String>(value: 'edit', child: Text('Өңдеу')),
              PopupMenuItem<String>(value: 'delete', child: Text('Жою')),
            ],
            icon: const Icon(Icons.more_vert_rounded, color: Color(0xFF8F95A2)),
          ),
          Text(
            '${isIncome ? '+' : '-'}${KzFormatters.money(transaction.amount)}',
            style: TextStyle(
              fontSize: 32 * 0.68,
              fontWeight: FontWeight.w800,
              color: isIncome
                  ? const Color(0xFF2AF94A)
                  : const Color(0xFFFF4A4A),
            ),
          ),
        ],
      ),
    );
  }

  String _mapCategoryToIconKey(String categoryId) {
    return switch (categoryId) {
      'housing' => 'bank',
      'transport' => 'taxi',
      'food' => 'cart',
      'meal' => 'burger',
      'fun' => 'palm',
      'connection' => 'phone',
      'health' => 'med',
      'auto' => 'car',
      'sport' => 'shoe',
      'kids' => 'baby',
      'travel' => 'plane',
      'clothes' => 'shirt',
      'beauty' => 'apple',
      'gifts' => 'cake',
      _ => 'cart',
    };
  }
}

extension<E> on Iterable<E> {
  E? get firstOrNull => isEmpty ? null : first;
}
