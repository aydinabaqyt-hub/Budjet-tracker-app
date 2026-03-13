import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/category_model.dart';
import '../../data/models/transaction_model.dart';
import '../../data/models/wallet_model.dart';
import '../../providers/finance_providers.dart';
import '../../theme/formatters.dart';
import '../widgets/add_transaction_sheet.dart';
import '../widgets/finance_icon.dart';
import '../widgets/transfer_sheet.dart';

enum FinanceDetailMode { income, wallet, expense }

class FinanceDetailScreen extends ConsumerStatefulWidget {
  const FinanceDetailScreen({
    super.key,
    required this.mode,
    required this.title,
    this.walletId,
    this.categoryId,
  });

  final FinanceDetailMode mode;
  final String title;
  final String? walletId;
  final String? categoryId;

  @override
  ConsumerState<FinanceDetailScreen> createState() =>
      _FinanceDetailScreenState();
}

class _FinanceDetailScreenState extends ConsumerState<FinanceDetailScreen> {
  final TextEditingController _searchController = TextEditingController();
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  FinanceTransactionType? _typeFilter;
  bool _fabExpanded = false;

  bool get _isWalletMode => widget.mode == FinanceDetailMode.wallet;
  bool get _isIncomeMode => widget.mode == FinanceDetailMode.income;
  bool get _isExpenseMode => widget.mode == FinanceDetailMode.expense;

  void _toggleFabMenu() {
    setState(() => _fabExpanded = !_fabExpanded);
  }

  Future<void> _openIncomeSheet() async {
    setState(() => _fabExpanded = false);
    await showAddTransactionSheet(
      context,
      ref,
      initialType: FinanceTransactionType.income,
      initialWalletId: widget.walletId,
      initialCategoryId: 'salary',
      initialTitle: 'Жалақы',
    );
  }

  Future<void> _openExpenseSheet() async {
    setState(() => _fabExpanded = false);
    await showAddTransactionSheet(
      context,
      ref,
      initialType: FinanceTransactionType.expense,
      initialWalletId: widget.walletId,
      initialCategoryId: widget.categoryId,
      initialTitle: _isExpenseMode ? widget.title : null,
    );
  }

  Future<void> _openTransferSheet() async {
    setState(() => _fabExpanded = false);
    await showTransferSheet(context, ref, initialFromWalletId: widget.walletId);
  }

  Future<void> _onEditPressed({
    required List<FinanceWallet> wallets,
    required List<FinanceCategory> categories,
  }) async {
    if (_isIncomeMode) {
      await _editSalaryAmount(wallets);
      return;
    }

    if (_isWalletMode && widget.walletId != null) {
      FinanceWallet? wallet;
      for (final item in wallets) {
        if (item.id == widget.walletId) {
          wallet = item;
          break;
        }
      }
      if (wallet == null) {
        return;
      }
      final controller = TextEditingController(text: wallet.name);
      final updated = await showDialog<String>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Әмиян атауын өзгерту'),
            content: TextField(
              controller: controller,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'Жаңа атау'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Болдырмау'),
              ),
              FilledButton(
                onPressed: () =>
                    Navigator.of(context).pop(controller.text.trim()),
                child: const Text('Сақтау'),
              ),
            ],
          );
        },
      );
      if (updated == null || updated.isEmpty || !mounted) {
        return;
      }
      await ref
          .read(walletsProvider.notifier)
          .renameWallet(walletId: wallet.id, newName: updated);
      return;
    }

    if (_isExpenseMode && widget.categoryId != null) {
      FinanceCategory? category;
      for (final item in categories) {
        if (item.id == widget.categoryId) {
          category = item;
          break;
        }
      }
      if (category == null) {
        return;
      }
      final controller = TextEditingController(text: category.name);
      final updated = await showDialog<String>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Санат атауын өзгерту'),
            content: TextField(
              controller: controller,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'Жаңа атау'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Болдырмау'),
              ),
              FilledButton(
                onPressed: () =>
                    Navigator.of(context).pop(controller.text.trim()),
                child: const Text('Сақтау'),
              ),
            ],
          );
        },
      );
      if (updated == null || updated.isEmpty || !mounted) {
        return;
      }
      await ref
          .read(categoriesProvider.notifier)
          .renameCategory(categoryId: category.id, newName: updated);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Бұл бөлімде атауды операция карточкасынан өзгерте аласыз.',
        ),
      ),
    );
  }

  Future<void> _editSalaryAmount(List<FinanceWallet> wallets) async {
    if (wallets.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Алдымен әмиян қосыңыз.')));
      return;
    }

    String selectedWalletId = widget.walletId ?? wallets.first.id;
    if (!wallets.any((wallet) => wallet.id == selectedWalletId)) {
      selectedWalletId = wallets.first.id;
    }

    final amountController = TextEditingController();
    final amount = await showDialog<double>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Жалақы сомасын енгізу'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: amountController,
                    autofocus: true,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Мысалы: 250000',
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: selectedWalletId,
                    decoration: const InputDecoration(labelText: 'Әмиян'),
                    items: wallets
                        .map(
                          (wallet) => DropdownMenuItem<String>(
                            value: wallet.id,
                            child: Text(wallet.name),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }
                      setDialogState(() => selectedWalletId = value);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Болдырмау'),
                ),
                FilledButton(
                  onPressed: () {
                    final parsed = double.tryParse(
                      amountController.text.trim().replaceAll(',', '.'),
                    );
                    if (parsed == null || parsed <= 0) {
                      return;
                    }
                    Navigator.of(context).pop(parsed);
                  },
                  child: const Text('Сақтау'),
                ),
              ],
            );
          },
        );
      },
    );

    if (amount == null) {
      return;
    }

    final now = DateTime.now();
    final year = _selectedMonth.year;
    final month = _selectedMonth.month;
    final monthLastDay = DateTime(year, month + 1, 0).day;
    final safeDay = math.min(now.day, monthLastDay);
    final txDate = DateTime(year, month, safeDay);

    await ref
        .read(transactionsProvider.notifier)
        .add(
          title: 'Жалақы',
          amount: amount,
          type: FinanceTransactionType.income,
          walletId: selectedWalletId,
          categoryId: widget.categoryId ?? 'salary',
          date: txDate,
        );

    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Жалақы сәтті сақталды.')));
  }

  Future<void> _onFilterPressed() async {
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
                title: const Text('Барлығы'),
                trailing: _typeFilter == null
                    ? const Icon(Icons.check_rounded, color: Color(0xFF3E86FF))
                    : null,
                onTap: () => Navigator.of(context).pop(null),
              ),
              ListTile(
                title: const Text('Тек түсім'),
                trailing: _typeFilter == FinanceTransactionType.income
                    ? const Icon(Icons.check_rounded, color: Color(0xFF3E86FF))
                    : null,
                onTap: () =>
                    Navigator.of(context).pop(FinanceTransactionType.income),
              ),
              ListTile(
                title: const Text('Тек шығыс'),
                trailing: _typeFilter == FinanceTransactionType.expense
                    ? const Icon(Icons.check_rounded, color: Color(0xFF3E86FF))
                    : null,
                onTap: () =>
                    Navigator.of(context).pop(FinanceTransactionType.expense),
              ),
              const SizedBox(height: 8),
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
                  if (picked == null || !context.mounted) {
                    return;
                  }
                  Navigator.of(context).pop(_typeFilter);
                  if (!mounted) {
                    return;
                  }
                  setState(() {
                    _selectedMonth = DateTime(picked.year, picked.month);
                  });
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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allTransactions = ref.watch(transactionsProvider);
    final wallets = ref.watch(walletsProvider);
    final categories = ref.watch(categoriesProvider);

    final walletMap = {for (final wallet in wallets) wallet.id: wallet};
    final categoryMap = {
      for (final category in categories) category.id: category,
    };

    final scoped = _scopeTransactions(allTransactions)
      ..sort((a, b) => b.date.compareTo(a.date));

    final monthScoped = scoped
        .where(
          (tx) =>
              tx.date.year == _selectedMonth.year &&
              tx.date.month == _selectedMonth.month,
        )
        .toList(growable: false);

    final search = _searchController.text.trim().toLowerCase();
    final typeFiltered = _typeFilter == null
        ? monthScoped
        : monthScoped
              .where((tx) => tx.type == _typeFilter)
              .toList(growable: false);

    final visible = search.isEmpty
        ? typeFiltered
        : typeFiltered
              .where(
                (tx) =>
                    tx.title.toLowerCase().contains(search) ||
                    tx.note.toLowerCase().contains(search),
              )
              .toList(growable: false);

    final income = monthScoped
        .where((tx) => tx.type == FinanceTransactionType.income)
        .fold<double>(0, (sum, tx) => sum + tx.amount);
    final expense = monthScoped
        .where((tx) => tx.type == FinanceTransactionType.expense)
        .fold<double>(0, (sum, tx) => sum + tx.amount);

    final scopedTotal = switch (widget.mode) {
      FinanceDetailMode.income => income,
      FinanceDetailMode.wallet => income - expense,
      FinanceDetailMode.expense => expense,
    };

    final dayIndex = math.max(DateTime.now().day, 1);
    final perDayValue = (_isExpenseMode ? expense : income) / dayIndex;

    final grouped = <DateTime, List<FinanceTransaction>>{};
    for (final tx in visible) {
      final day = DateTime(tx.date.year, tx.date.month, tx.date.day);
      grouped.putIfAbsent(day, () => []).add(tx);
    }

    final days = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      backgroundColor: Colors.black,
      floatingActionButton: _FinanceDetailFabMenu(
        expanded: _fabExpanded,
        onToggle: _toggleFabMenu,
        onTransfer: _openTransferSheet,
        onIncome: _openIncomeSheet,
        onExpense: _openExpenseSheet,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.chevron_left_rounded,
                      color: Color(0xFF258AFF),
                      size: 46,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => _onEditPressed(
                      wallets: wallets,
                      categories: categories,
                    ),
                    icon: const Icon(
                      Icons.edit_rounded,
                      color: Color(0xFF258AFF),
                      size: 32,
                    ),
                  ),
                  IconButton(
                    onPressed: _onFilterPressed,
                    icon: const Icon(
                      Icons.filter_alt_outlined,
                      color: Color(0xFF258AFF),
                      size: 38,
                    ),
                  ),
                ],
              ),
              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: Color(0xFF7A808D),
                    size: 34,
                  ),
                  hintText: 'Ескертпеден іздеу',
                  hintStyle: TextStyle(color: Color(0xFF7A808D), fontSize: 18),
                ),
              ),
              const SizedBox(height: 12),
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
                      fontSize: 24,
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
              const SizedBox(height: 6),
              if (_isWalletMode)
                _WalletHeader(
                  balance: scopedTotal,
                  income: income,
                  expense: expense,
                )
              else
                _IncomeExpenseHeader(
                  isExpense: _isExpenseMode,
                  total: scopedTotal,
                  budget: scopedTotal,
                  perDay: perDayValue,
                  monthlySeries: _buildMonthlySeries(scoped),
                  onEditTap: _isIncomeMode
                      ? () => _editSalaryAmount(wallets)
                      : null,
                ),
              if (_isIncomeMode)
                _SubcategoriesBlock(
                  amount: scopedTotal,
                  hasData: monthScoped.isNotEmpty,
                ),
              const SizedBox(height: 14),
              const Text(
                'Операциялар тізімі',
                style: TextStyle(
                  fontSize: 40 * 0.74,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              if (visible.isEmpty)
                _EmptyState(isExpenseMode: _isExpenseMode)
              else
                Column(
                  children: [
                    for (final day in days)
                      _DayBlock(
                        day: day,
                        items: grouped[day]!,
                        mode: widget.mode,
                        walletMap: walletMap,
                        categoryMap: categoryMap,
                      ),
                  ],
                ),
              SizedBox(
                height:
                    math.max(MediaQuery.of(context).padding.bottom, 16) + 90,
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<FinanceTransaction> _scopeTransactions(List<FinanceTransaction> all) {
    return all
        .where((tx) {
          return switch (widget.mode) {
            FinanceDetailMode.income =>
              tx.type == FinanceTransactionType.income &&
                  (widget.categoryId == null ||
                      tx.categoryId == widget.categoryId),
            FinanceDetailMode.wallet => tx.walletId == widget.walletId,
            FinanceDetailMode.expense =>
              tx.type == FinanceTransactionType.expense &&
                  tx.categoryId == widget.categoryId,
          };
        })
        .toList(growable: false);
  }

  List<_MonthValue> _buildMonthlySeries(List<FinanceTransaction> scoped) {
    final start = DateTime(_selectedMonth.year, _selectedMonth.month - 6);
    final result = <_MonthValue>[];

    for (var i = 0; i < 8; i++) {
      final month = DateTime(start.year, start.month + i);
      final monthTransactions = scoped.where(
        (tx) => tx.date.year == month.year && tx.date.month == month.month,
      );

      final value = switch (widget.mode) {
        FinanceDetailMode.income =>
          monthTransactions
              .where((tx) => tx.type == FinanceTransactionType.income)
              .fold<double>(0, (sum, tx) => sum + tx.amount),
        FinanceDetailMode.expense =>
          monthTransactions
              .where((tx) => tx.type == FinanceTransactionType.expense)
              .fold<double>(0, (sum, tx) => sum + tx.amount),
        FinanceDetailMode.wallet => monthTransactions.fold<double>(
          0,
          (sum, tx) =>
              sum +
              (tx.type == FinanceTransactionType.income
                  ? tx.amount
                  : -tx.amount),
        ),
      };

      result.add(
        _MonthValue(
          date: month,
          amount: value,
          selected:
              month.year == _selectedMonth.year &&
              month.month == _selectedMonth.month,
        ),
      );
    }

    return result;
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
}

class _WalletHeader extends StatelessWidget {
  const _WalletHeader({
    required this.balance,
    required this.income,
    required this.expense,
  });

  final double balance;
  final double income;
  final double expense;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'Қалдық',
          style: TextStyle(
            color: Color(0xFF8B8F9B),
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          KzFormatters.money(balance),
          style: const TextStyle(
            fontSize: 64 * 0.78,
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
      ],
    );
  }
}

class _IncomeExpenseHeader extends StatelessWidget {
  const _IncomeExpenseHeader({
    required this.isExpense,
    required this.total,
    required this.budget,
    required this.perDay,
    required this.monthlySeries,
    this.onEditTap,
  });

  final bool isExpense;
  final double total;
  final double budget;
  final double perDay;
  final List<_MonthValue> monthlySeries;
  final VoidCallback? onEditTap;

  @override
  Widget build(BuildContext context) {
    final maxValue = monthlySeries.fold<double>(
      1,
      (max, entry) => entry.amount > max ? entry.amount : max,
    );

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _MetricColumn(
              title: 'Бюджет',
              value: KzFormatters.money(budget),
              action: 'ӨЗГЕРТУ',
              onActionTap: onEditTap,
            ),
            const Spacer(),
            _MetricColumn(
              title: isExpense ? 'Шығыс' : 'Түсім',
              value: KzFormatters.money(total),
              center: true,
              emphasis: true,
            ),
            const Spacer(),
            _MetricColumn(
              title: '~ Күнге',
              value: KzFormatters.money(perDay),
              alignEnd: true,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final entry in monthlySeries) ...[
              _MonthBar(
                value: maxValue == 0 ? 0 : entry.amount / maxValue,
                label: _monthShort(entry.date),
                selected: entry.selected,
              ),
              const SizedBox(width: 10),
            ],
          ],
        ),
      ],
    );
  }

  String _monthShort(DateTime date) {
    const values = [
      'қаң.',
      'ақп.',
      'нау.',
      'сәу.',
      'мам.',
      'мау.',
      'шіл.',
      'там.',
      'қыр.',
      'қаз.',
      'қар.',
      'жел.',
    ];
    return values[date.month - 1];
  }
}

class _MetricColumn extends StatelessWidget {
  const _MetricColumn({
    required this.title,
    required this.value,
    this.action,
    this.onActionTap,
    this.center = false,
    this.alignEnd = false,
    this.emphasis = false,
  });

  final String title;
  final String value;
  final String? action;
  final VoidCallback? onActionTap;
  final bool center;
  final bool alignEnd;
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    final alignment = center
        ? CrossAxisAlignment.center
        : alignEnd
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start;

    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF8B8F9B),
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: emphasis ? 32 : 20,
            fontWeight: emphasis ? FontWeight.w900 : FontWeight.w700,
          ),
        ),
        if (action != null)
          GestureDetector(
            onTap: onActionTap,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                action!,
                style: const TextStyle(
                  color: Color(0xFF2A8FFF),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MonthBar extends StatelessWidget {
  const _MonthBar({
    required this.value,
    required this.label,
    required this.selected,
  });

  final double value;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final normalized = value.clamp(0, 1).toDouble();

    return SizedBox(
      width: 72,
      child: Column(
        children: [
          Container(
            width: 68,
            height: 144,
            alignment: Alignment.bottomCenter,
            decoration: BoxDecoration(
              color: const Color(0xFF1A1D24),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Container(
              width: 68,
              height: math.max(26, 144 * normalized),
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFF4B88F0)
                    : const Color(0xFF2A2D34),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : const Color(0xFF8A8E99),
              fontSize: 16,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SubcategoriesBlock extends StatelessWidget {
  const _SubcategoriesBlock({required this.amount, required this.hasData});

  final double amount;
  final bool hasData;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ішкі санаттар',
            style: TextStyle(fontSize: 44 * 0.72, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  hasData ? 'Санатсыз 100%' : 'Санат жоқ',
                  style: const TextStyle(
                    color: Color(0xFFB2B5BE),
                    fontSize: 22 * 0.85,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                KzFormatters.money(amount),
                style: const TextStyle(
                  fontSize: 24 * 0.9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: hasData ? 120 : 50,
            height: 12,
            decoration: BoxDecoration(
              color: const Color(0xFFFF5E57),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayBlock extends StatelessWidget {
  const _DayBlock({
    required this.day,
    required this.items,
    required this.mode,
    required this.walletMap,
    required this.categoryMap,
  });

  final DateTime day;
  final List<FinanceTransaction> items;
  final FinanceDetailMode mode;
  final Map<String, FinanceWallet> walletMap;
  final Map<String, FinanceCategory> categoryMap;

  @override
  Widget build(BuildContext context) {
    final dayTotal = items.fold<double>(
      0,
      (sum, tx) =>
          sum +
          (tx.type == FinanceTransactionType.income ? tx.amount : -tx.amount),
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
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFF2A2D34),
              borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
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
          for (final tx in items)
            _TransactionTile(
              tx: tx,
              mode: mode,
              walletMap: walletMap,
              categoryMap: categoryMap,
            ),
        ],
      ),
    );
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
    final weekday = weekdays[date.weekday - 1];
    return '${date.day} ${months[date.month - 1]} ${date.year}, $weekday';
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({
    required this.tx,
    required this.mode,
    required this.walletMap,
    required this.categoryMap,
  });

  final FinanceTransaction tx;
  final FinanceDetailMode mode;
  final Map<String, FinanceWallet> walletMap;
  final Map<String, FinanceCategory> categoryMap;

  @override
  Widget build(BuildContext context) {
    final wallet = walletMap[tx.walletId];
    final category = categoryMap[tx.categoryId];

    final subtitle = switch (mode) {
      FinanceDetailMode.wallet => category?.name ?? 'Санат',
      FinanceDetailMode.income ||
      FinanceDetailMode.expense => wallet?.name ?? 'Әмиян',
    };

    final amountColor = tx.type == FinanceTransactionType.income
        ? const Color(0xFF35E16A)
        : const Color(0xFFFF4A4A);

    final leadingColor = tx.type == FinanceTransactionType.income
        ? const Color(0xFF95D14A)
        : Color(category?.colorValue ?? 0xFF444954);

    final leadingIcon = tx.type == FinanceTransactionType.income
        ? Icons.attach_money_rounded
        : categoryIcon(category?.iconKey ?? '');

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: leadingColor,
              shape: BoxShape.circle,
            ),
            child: Icon(leadingIcon, color: Colors.white, size: 32),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF9EA3B0),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Text(
            KzFormatters.money(tx.amount),
            style: TextStyle(
              color: amountColor,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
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
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2D34),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFFA9AFBA),
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            amount,
            style: TextStyle(
              fontSize: 24 * 0.92,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.isExpenseMode});

  final bool isExpenseMode;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 96),
      child: Center(
        child: Column(
          children: [
            const Text(
              'Бұл кезеңде дерек жоқ',
              style: TextStyle(
                fontSize: 48 * 0.62,
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              isExpenseMode
                  ? 'Шығыс қосу үшін «Бас бет» экранында операция жасаңыз'
                  : 'Операция қосып, қозғалысты бақылауды бастаңыз',
              style: const TextStyle(
                color: Color(0xFF8C919F),
                fontSize: 19,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _FinanceDetailFabMenu extends StatelessWidget {
  const _FinanceDetailFabMenu({
    required this.expanded,
    required this.onToggle,
    required this.onTransfer,
    required this.onIncome,
    required this.onExpense,
  });

  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback onTransfer;
  final VoidCallback onIncome;
  final VoidCallback onExpense;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (expanded) ...[
          _FabMenuAction(
            label: 'Аударым',
            icon: Icons.swap_horiz_rounded,
            iconColor: const Color(0xFF4D86F0),
            onTap: onTransfer,
          ),
          const SizedBox(height: 10),
          _FabMenuAction(
            label: 'Түсім',
            icon: Icons.add_rounded,
            iconColor: const Color(0xFF63D86A),
            onTap: onIncome,
          ),
          const SizedBox(height: 10),
          _FabMenuAction(
            label: 'Шығыс',
            icon: Icons.add_rounded,
            iconColor: const Color(0xFFFF6A6A),
            onTap: onExpense,
          ),
          const SizedBox(height: 10),
        ],
        FloatingActionButton.large(
          heroTag: 'finance_detail_menu_fab',
          onPressed: onToggle,
          backgroundColor: const Color(0xFF4D4F56),
          child: Icon(
            expanded ? Icons.close_rounded : Icons.add_rounded,
            size: 48,
            color: expanded ? const Color(0xFF9EA5B3) : const Color(0xFF63D86A),
          ),
        ),
      ],
    );
  }
}

class _FabMenuAction extends StatelessWidget {
  const _FabMenuAction({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 21,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 58,
          height: 58,
          child: FloatingActionButton(
            heroTag: '${label}_fab_action',
            onPressed: onTap,
            backgroundColor: const Color(0xFF4D4F56),
            child: Icon(icon, size: 34, color: iconColor),
          ),
        ),
      ],
    );
  }
}

class _MonthValue {
  const _MonthValue({
    required this.date,
    required this.amount,
    required this.selected,
  });

  final DateTime date;
  final double amount;
  final bool selected;
}
