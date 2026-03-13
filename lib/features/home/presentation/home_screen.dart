import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/formatters.dart';
import '../../../data/models/transaction_model.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../../../shared/widgets/finance_stat_card.dart';
import '../../../shared/widgets/transaction_tile.dart';
import '../../analytics/presentation/analytics_screen.dart';
import '../../analytics/providers/analytics_providers.dart';
import '../../goals/providers/goal_providers.dart';
import '../../settings/providers/settings_provider.dart';
import '../../transactions/presentation/transaction_form_screen.dart';
import '../../transactions/providers/transaction_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, required this.onNavigateTab});

  final ValueChanged<int> onNavigateTab;

  Future<void> _openTransactionForm(
    BuildContext context,
    TransactionType type,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TransactionFormScreen(initialType: type),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final allTransactions = ref.watch(transactionsProvider);
    final currentMonthIncome = ref.watch(currentMonthIncomeProvider);
    final currentMonthExpense = ref.watch(currentMonthExpenseProvider);
    final totalBalance = ref.watch(totalBalanceProvider);
    final totalGoalSaved = ref.watch(totalGoalSavedProvider);
    final analytics = ref.watch(analyticsSnapshotProvider);

    final recentTransactions = allTransactions.take(5).toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Қаржы Бақылауы'),
        actions: [
          IconButton(
            tooltip: 'Талдау',
            icon: const Icon(Icons.insights_rounded),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AnalyticsScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: allTransactions.isEmpty
            ? EmptyStateWidget(
                icon: Icons.wallet_rounded,
                title: 'Әзірге қаржылық жазбалар жоқ',
                message:
                    'Алғашқы кіріс немесе шығыс енгізіп, бақылауды бастаңыз.',
                action: FilledButton.icon(
                  onPressed: () =>
                      _openTransactionForm(context, TransactionType.expense),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Транзакция қосу'),
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  Text(
                    _greeting(),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${Formatters.monthYear(DateTime.now())} айына қаржы көрінісі',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _BalanceCard(
                    balance: totalBalance,
                    currencyCode: settings.currencyCode,
                    income: currentMonthIncome,
                    expense: currentMonthExpense,
                  ),
                  const SizedBox(height: 10),
                  GridView.count(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.45,
                    children: [
                      FinanceStatCard(
                        title: 'Осы айдағы кіріс',
                        value: Formatters.currency(
                          currentMonthIncome,
                          settings.currencyCode,
                        ),
                        icon: Icons.arrow_downward_rounded,
                        color: const Color(0xFF2E7D32),
                      ),
                      FinanceStatCard(
                        title: 'Осы айдағы шығыс',
                        value: Formatters.currency(
                          currentMonthExpense,
                          settings.currencyCode,
                        ),
                        icon: Icons.arrow_upward_rounded,
                        color: const Color(0xFFC62828),
                      ),
                      FinanceStatCard(
                        title: 'Мақсатқа жиналған',
                        value: Formatters.currency(
                          totalGoalSaved,
                          settings.currencyCode,
                        ),
                        icon: Icons.savings_rounded,
                        color: const Color(0xFF0277BD),
                      ),
                      FinanceStatCard(
                        title: 'Таза қалдық',
                        value: Formatters.currency(
                          currentMonthIncome - currentMonthExpense,
                          settings.currencyCode,
                        ),
                        icon: Icons.trending_up_rounded,
                        color: const Color(0xFF00897B),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Жылдам әрекеттер',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _QuickActionChip(
                                icon: Icons.add_card_rounded,
                                label: 'Кіріс қосу',
                                onTap: () => _openTransactionForm(
                                  context,
                                  TransactionType.income,
                                ),
                              ),
                              _QuickActionChip(
                                icon: Icons.remove_circle_outline_rounded,
                                label: 'Шығыс қосу',
                                onTap: () => _openTransactionForm(
                                  context,
                                  TransactionType.expense,
                                ),
                              ),
                              _QuickActionChip(
                                icon: Icons.account_balance_wallet_rounded,
                                label: 'Бюджет орнату',
                                onTap: () => onNavigateTab(2),
                              ),
                              _QuickActionChip(
                                icon: Icons.flag_rounded,
                                label: 'Мақсат қосу',
                                onTap: () => onNavigateTab(3),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Шығын шолуы',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const Spacer(),
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const AnalyticsScreen(),
                                    ),
                                  );
                                },
                                child: const Text('Толық талдау'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 180,
                            child: BarChart(
                              BarChartData(
                                maxY:
                                    (analytics.currentMonthIncome >
                                                analytics.currentMonthExpense
                                            ? analytics.currentMonthIncome
                                            : analytics.currentMonthExpense) *
                                        1.4 +
                                    10,
                                borderData: FlBorderData(show: false),
                                gridData: const FlGridData(show: true),
                                titlesData: FlTitlesData(
                                  rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  bottomTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 48,
                                      getTitlesWidget: (value, _) {
                                        return Text(
                                          Formatters.compactCurrency(
                                            value,
                                            settings.currencyCode,
                                          ),
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodySmall,
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                barGroups: [
                                  BarChartGroupData(
                                    x: 0,
                                    barsSpace: 10,
                                    barRods: [
                                      BarChartRodData(
                                        toY: analytics.currentMonthIncome,
                                        width: 34,
                                        color: const Color(0xFF2E7D32),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      BarChartRodData(
                                        toY: analytics.currentMonthExpense,
                                        width: 34,
                                        color: const Color(0xFFC62828),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              duration: const Duration(milliseconds: 320),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: const [
                              _ChartLegend(
                                label: 'Кіріс',
                                color: Color(0xFF2E7D32),
                              ),
                              SizedBox(width: 12),
                              _ChartLegend(
                                label: 'Шығыс',
                                color: Color(0xFFC62828),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        'Соңғы транзакциялар',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => onNavigateTab(1),
                        child: const Text('Барлығы'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ...recentTransactions.map(
                    (transaction) => TransactionTile(
                      transaction: transaction,
                      currencyCode: settings.currencyCode,
                      onTap: () => onNavigateTab(1),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Қайырлы таң';
    if (hour < 18) return 'Қайырлы күн';
    return 'Қайырлы кеш';
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.balance,
    required this.currencyCode,
    required this.income,
    required this.expense,
  });

  final double balance;
  final String currencyCode;
  final double income;
  final double expense;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF0F7EA0), Color(0xFF16A3C9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Жалпы баланс',
            style: TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            Formatters.currency(balance, currencyCode),
            style: const TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _BalanceMetric(
                  label: 'Кіріс',
                  value: Formatters.currency(income, currencyCode),
                  icon: Icons.arrow_downward_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _BalanceMetric(
                  label: 'Шығыс',
                  value: Formatters.currency(expense, currencyCode),
                  icon: Icons.arrow_upward_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BalanceMetric extends StatelessWidget {
  const _BalanceMetric({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      onPressed: onTap,
    );
  }
}

class _ChartLegend extends StatelessWidget {
  const _ChartLegend({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label),
      ],
    );
  }
}
