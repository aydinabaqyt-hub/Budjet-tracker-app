import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/transaction_model.dart';
import '../../../providers/finance_providers.dart';
import '../../../theme/formatters.dart';
import '../../widgets/finance_icon.dart';
import '../premium_screen.dart';

enum _ReportFocus { income, expense, both }

class ReportTabScreen extends ConsumerStatefulWidget {
  const ReportTabScreen({super.key});

  @override
  ConsumerState<ReportTabScreen> createState() => _ReportTabScreenState();
}

class _ReportTabScreenState extends ConsumerState<ReportTabScreen> {
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  _ReportFocus _focus = _ReportFocus.income;
  bool _lineChart = true;
  String _groupBy = 'Күн';
  bool _showIncomeList = false;

  @override
  Widget build(BuildContext context) {
    final transactions = ref.watch(transactionsProvider);
    final wallets = ref.watch(walletsProvider);
    final categories = ref.watch(categoriesProvider);

    final walletMap = {for (final wallet in wallets) wallet.id: wallet};
    final categoryMap = {
      for (final category in categories) category.id: category,
    };

    final monthTransactions =
        transactions
            .where(
              (tx) =>
                  tx.date.year == _selectedMonth.year &&
                  tx.date.month == _selectedMonth.month,
            )
            .toList(growable: false)
          ..sort((a, b) => a.date.compareTo(b.date));

    final income = monthTransactions
        .where((tx) => tx.type == FinanceTransactionType.income)
        .fold<double>(0, (sum, tx) => sum + tx.amount);
    final expense = monthTransactions
        .where((tx) => tx.type == FinanceTransactionType.expense)
        .fold<double>(0, (sum, tx) => sum + tx.amount);

    final focused = switch (_focus) {
      _ReportFocus.income =>
        monthTransactions
            .where((tx) => tx.type == FinanceTransactionType.income)
            .toList(growable: false),
      _ReportFocus.expense =>
        monthTransactions
            .where((tx) => tx.type == FinanceTransactionType.expense)
            .toList(growable: false),
      _ReportFocus.both => monthTransactions,
    };

    final bottomItems =
        monthTransactions
            .where(
              (tx) =>
                  tx.type ==
                  (_showIncomeList
                      ? FinanceTransactionType.income
                      : FinanceTransactionType.expense),
            )
            .toList(growable: false)
          ..sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'Есеп',
                    style: TextStyle(
                      fontSize: 52 * 0.82,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: _pickMonth,
                    icon: const Icon(
                      Icons.filter_alt_outlined,
                      color: Color(0xFF258AFF),
                      size: 38,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 92,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _FocusCard(
                      title: 'Түсімдер',
                      icon: Icons.bar_chart_rounded,
                      iconColor: const Color(0xFF49BE45),
                      selected: _focus == _ReportFocus.income,
                      onTap: () => setState(() => _focus = _ReportFocus.income),
                    ),
                    const SizedBox(width: 10),
                    _FocusCard(
                      title: 'Шығыстар',
                      icon: Icons.stacked_bar_chart_rounded,
                      iconColor: const Color(0xFFFF4660),
                      selected: _focus == _ReportFocus.expense,
                      onTap: () =>
                          setState(() => _focus = _ReportFocus.expense),
                    ),
                    const SizedBox(width: 10),
                    _FocusCard(
                      title: 'Түсімдер мен шығыстар',
                      icon: Icons.multiline_chart_rounded,
                      iconColor: const Color(0xFF45D26A),
                      selected: _focus == _ReportFocus.both,
                      width: 250,
                      onTap: () => setState(() => _focus = _ReportFocus.both),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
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
                      color: Color(0xFF9DA3B1),
                      size: 46,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A2D34),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      children: [
                        Text(
                          _monthLabel(_selectedMonth),
                          style: const TextStyle(
                            fontSize: 36 * 0.62,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Icon(Icons.arrow_drop_down_rounded, size: 28),
                      ],
                    ),
                  ),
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
                      color: Color(0xFF9DA3B1),
                      size: 46,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A2D34),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        _IconToggle(
                          icon: Icons.pie_chart_outline_rounded,
                          selected: !_lineChart,
                          onTap: () => setState(() => _lineChart = false),
                        ),
                        const SizedBox(width: 4),
                        _IconToggle(
                          icon: Icons.show_chart_rounded,
                          selected: _lineChart,
                          onTap: () => setState(() => _lineChart = true),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'Топтау',
                        style: TextStyle(
                          color: Color(0xFF8B90A0),
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      InkWell(
                        onTap: _pickGrouping,
                        child: Row(
                          children: [
                            Text(
                              _groupBy,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Icon(Icons.arrow_drop_down_rounded, size: 28),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _PremiumChartCard(
                spots: _buildSpots(focused),
                maxY: _chartMax(focused),
                useLineChart: _lineChart,
                onOpenPremium: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const PremiumScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2D34),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    _TotalCell(
                      title: 'Түсімдер',
                      amount: income,
                      color: const Color(0xFF49BE45),
                    ),
                    _TotalCell(
                      title: 'Шығыстар',
                      amount: expense,
                      color: const Color(0xFFFF4660),
                    ),
                    _TotalCell(
                      title: 'Барлығы',
                      amount: income - expense,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2D34),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _SegmentButton(
                        label: 'Түсімдер',
                        selected: _showIncomeList,
                        onTap: () => setState(() => _showIncomeList = true),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: _SegmentButton(
                        label: 'Шығыстар',
                        selected: !_showIncomeList,
                        onTap: () => setState(() => _showIncomeList = false),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (bottomItems.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'Бұл кезеңде дерек жоқ',
                      style: TextStyle(
                        color: Color(0xFF8D92A0),
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1D24),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    children: [
                      for (final tx in bottomItems.take(8))
                        _ReportTxTile(
                          transaction: tx,
                          walletName: walletMap[tx.walletId]?.name,
                          categoryIconKey: categoryMap[tx.categoryId]?.iconKey,
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<FlSpot> _buildSpots(List<FinanceTransaction> items) {
    if (items.isEmpty) {
      return const [FlSpot(1, 0), FlSpot(31, 0)];
    }

    double rolling = 0;
    final spots = <FlSpot>[];
    for (final tx in items) {
      if (_focus == _ReportFocus.income) {
        rolling += tx.amount;
      } else if (_focus == _ReportFocus.expense) {
        rolling += tx.amount;
      } else {
        rolling += tx.type == FinanceTransactionType.income
            ? tx.amount
            : -tx.amount;
      }
      spots.add(FlSpot(tx.date.day.toDouble(), rolling));
    }
    return spots;
  }

  double _chartMax(List<FinanceTransaction> items) {
    if (items.isEmpty) {
      return 100000;
    }

    double rolling = 0;
    double max = 1;
    for (final tx in items) {
      if (_focus == _ReportFocus.both) {
        rolling += tx.type == FinanceTransactionType.income
            ? tx.amount
            : -tx.amount;
      } else {
        rolling += tx.amount;
      }
      if (rolling > max) {
        max = rolling;
      }
    }
    return (max * 1.2).clamp(100000, 5000000).toDouble();
  }

  Future<void> _pickMonth() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedMonth,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      locale: const Locale('kk', 'KZ'),
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() => _selectedMonth = DateTime(picked.year, picked.month));
  }

  Future<void> _pickGrouping() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF1A1D24),
      showDragHandle: true,
      builder: (context) {
        const values = ['Күн', 'Апта', 'Ай'];
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final value in values)
                ListTile(
                  title: Text(value),
                  trailing: value == _groupBy
                      ? const Icon(
                          Icons.check_rounded,
                          color: Color(0xFF3E86FF),
                        )
                      : null,
                  onTap: () => Navigator.of(context).pop(value),
                ),
            ],
          ),
        );
      },
    );

    if (selected != null && mounted) {
      setState(() => _groupBy = selected);
    }
  }

  String _monthLabel(DateTime date) {
    const months = [
      'Қаңтар',
      'Ақпан',
      'Наурыз',
      'Сәуір',
      'Мамыр',
      'Маусым',
      'Шілде',
      'Тамыз',
      'Қыркүйек',
      'Қазан',
      'Қараша',
      'Желтоқсан',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }
}

class _FocusCard extends StatelessWidget {
  const _FocusCard({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.selected,
    required this.onTap,
    this.width = 158,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final bool selected;
  final VoidCallback onTap;
  final double width;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: width,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF2E323B) : const Color(0xFF1A1D24),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? const Color(0xFF4E5563) : const Color(0xFF232733),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 40),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconToggle extends StatelessWidget {
  const _IconToggle({
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 58,
        height: 52,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF4C515D) : const Color(0xFF20242D),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: selected ? const Color(0xFF3E86FF) : const Color(0xFFA3A8B7),
          size: 30,
        ),
      ),
    );
  }
}

class _PremiumChartCard extends StatelessWidget {
  const _PremiumChartCard({
    required this.spots,
    required this.maxY,
    required this.useLineChart,
    required this.onOpenPremium,
  });

  final List<FlSpot> spots;
  final double maxY;
  final bool useLineChart;
  final VoidCallback onOpenPremium;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 340,
      decoration: BoxDecoration(
        color: const Color(0xFF13171F),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Opacity(
              opacity: 0.22,
              child: useLineChart
                  ? LineChart(
                      LineChartData(
                        minX: 1,
                        maxX: 31,
                        minY: 0,
                        maxY: maxY,
                        gridData: const FlGridData(show: true),
                        borderData: FlBorderData(show: false),
                        titlesData: const FlTitlesData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            isCurved: true,
                            color: const Color(0xFF3E86FF),
                            barWidth: 3,
                            spots: spots,
                            dotData: const FlDotData(show: false),
                          ),
                        ],
                      ),
                    )
                  : PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 36,
                        sections: [
                          PieChartSectionData(
                            value: 45,
                            color: Color(0xFF3E86FF),
                            showTitle: false,
                          ),
                          PieChartSectionData(
                            value: 32,
                            color: Color(0xFF49BE45),
                            showTitle: false,
                          ),
                          PieChartSectionData(
                            value: 23,
                            color: Color(0xFFFF4660),
                            showTitle: false,
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.48),
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.lock_rounded,
                size: 112,
                color: Color(0xFF5E6472),
              ),
              const SizedBox(height: 8),
              const Text(
                'Графиктер премиумда қолжетімді',
                style: TextStyle(
                  fontSize: 38 * 0.64,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: 260,
                child: ElevatedButton(
                  onPressed: onOpenPremium,
                  child: const Text('Көру'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TotalCell extends StatelessWidget {
  const _TotalCell({
    required this.title,
    required this.amount,
    required this.color,
  });

  final String title;
  final double amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFFD2D7E0),
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            KzFormatters.money(amount),
            style: TextStyle(
              color: color,
              fontSize: 52 * 0.62,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF676C78) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _ReportTxTile extends StatelessWidget {
  const _ReportTxTile({
    required this.transaction,
    required this.walletName,
    required this.categoryIconKey,
  });

  final FinanceTransaction transaction;
  final String? walletName;
  final String? categoryIconKey;

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == FinanceTransactionType.income;
    final icon = isIncome
        ? Icons.savings_rounded
        : categoryIcon(categoryIconKey ?? 'other');

    return ListTile(
      dense: true,
      leading: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: isIncome ? const Color(0xFF95D14A) : const Color(0xFFF46A35),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
      title: Text(
        transaction.title,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        walletName ?? 'Әмиян',
        style: const TextStyle(color: Color(0xFF9AA0AD), fontSize: 18),
      ),
      trailing: Text(
        KzFormatters.money(transaction.amount),
        style: TextStyle(
          color: isIncome ? const Color(0xFF35E16A) : const Color(0xFFFF4A4A),
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
