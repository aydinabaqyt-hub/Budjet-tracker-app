import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/category_catalog.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../../settings/providers/settings_provider.dart';
import '../providers/analytics_providers.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analytics = ref.watch(analyticsSnapshotProvider);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Талдау және инсайттар')),
      body: analytics.hasData
          ? ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Шығындар санаттар бойынша',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          height: 220,
                          child: PieChart(
                            PieChartData(
                              sectionsSpace: 2,
                              centerSpaceRadius: 42,
                              sections: _buildPieSections(
                                analytics.expenseByCategory,
                                settings.currencyCode,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: analytics.expenseByCategory.entries
                              .map((entry) {
                                final category = CategoryCatalog.byId(
                                  entry.key,
                                );
                                return Chip(
                                  avatar: CircleAvatar(
                                    backgroundColor: category.color,
                                  ),
                                  label: Text(
                                    '${category.label}: ${Formatters.currency(entry.value, settings.currencyCode)}',
                                  ),
                                );
                              })
                              .toList(growable: false),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Кіріс пен шығыс динамикасы',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          height: 260,
                          child: BarChart(
                            BarChartData(
                              maxY: _maxY(analytics),
                              gridData: const FlGridData(show: true),
                              borderData: FlBorderData(show: false),
                              barGroups: List.generate(
                                analytics.monthlyFlow.length,
                                (index) {
                                  final point = analytics.monthlyFlow[index];
                                  return BarChartGroupData(
                                    x: index,
                                    barsSpace: 4,
                                    barRods: [
                                      BarChartRodData(
                                        toY: point.income,
                                        width: 8,
                                        borderRadius: BorderRadius.circular(4),
                                        color: const Color(0xFF2E7D32),
                                      ),
                                      BarChartRodData(
                                        toY: point.expense,
                                        width: 8,
                                        borderRadius: BorderRadius.circular(4),
                                        color: const Color(0xFFC62828),
                                      ),
                                    ],
                                  );
                                },
                              ),
                              titlesData: FlTitlesData(
                                rightTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                topTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 52,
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
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (value, _) {
                                      final point =
                                          analytics.monthlyFlow[value.toInt()];
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Text(
                                          _shortMonth(point.month),
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodySmall,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                            duration: const Duration(milliseconds: 380),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _InsightCard(
                  title: 'Ең көп шығын санаты',
                  description: analytics.topCategoryId == null
                      ? 'Осы ай бойынша шығын дерегі әлі жоқ.'
                      : 'Осы айда ең көп шығын: ${CategoryCatalog.byId(analytics.topCategoryId!).label}.',
                  icon: Icons.local_fire_department_rounded,
                ),
                const SizedBox(height: 10),
                _InsightCard(
                  title: 'Орташа күндік шығын',
                  description:
                      '${Formatters.currency(analytics.avgDailyExpense, settings.currencyCode)} осы айда тәулігіне.',
                  icon: Icons.calendar_today_rounded,
                ),
                const SizedBox(height: 10),
                _InsightCard(
                  title: 'Ең ірі шығын',
                  description: analytics.biggestExpense == null
                      ? 'Шығыс транзакциялары әлі жоқ.'
                      : '${analytics.biggestExpense!.title} (${Formatters.currency(analytics.biggestExpense!.amount, settings.currencyCode)}).',
                  icon: Icons.warning_amber_rounded,
                ),
                const SizedBox(height: 10),
                _InsightCard(
                  title: 'Айлық өзгеріс',
                  description:
                      'Шығындар өткен аймен салыстырғанда ${analytics.expenseChangePercent.toStringAsFixed(1)}% өзгерді.',
                  icon: Icons.compare_arrows_rounded,
                ),
              ],
            )
          : const EmptyStateWidget(
              icon: Icons.insights_rounded,
              title: 'Әзірге талдау қолжетімсіз',
              message: 'Талдауды көру үшін бірнеше транзакция қосыңыз.',
            ),
    );
  }

  List<PieChartSectionData> _buildPieSections(
    Map<String, double> expenseByCategory,
    String currencyCode,
  ) {
    final total = expenseByCategory.values.fold<double>(0, (a, b) => a + b);

    if (total == 0) {
      return [];
    }

    return expenseByCategory.entries
        .map((entry) {
          final category = CategoryCatalog.byId(entry.key);
          final value = entry.value;
          final percent = (value / total) * 100;

          return PieChartSectionData(
            color: category.color,
            value: value,
            radius: 76,
            title: '${percent.toStringAsFixed(0)}%',
            titleStyle: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
            badgeWidget: Tooltip(
              message:
                  '${category.label}: ${Formatters.currency(value, currencyCode)}',
              child: const SizedBox.shrink(),
            ),
          );
        })
        .toList(growable: false);
  }

  double _maxY(AnalyticsSnapshot analytics) {
    final values = analytics.monthlyFlow
        .expand((point) => [point.income, point.expense])
        .toList(growable: false);

    final max = values.isEmpty
        ? 1000.0
        : values.reduce((a, b) => a > b ? a : b) * 1.25;
    return max < 100 ? 100 : max;
  }

  String _shortMonth(DateTime month) {
    const labels = [
      'Қаң',
      'Ақп',
      'Нау',
      'Сәу',
      'Мам',
      'Мау',
      'Шіл',
      'Там',
      'Қыр',
      'Қаз',
      'Қар',
      'Жел',
    ];

    return labels[month.month - 1];
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({
    required this.title,
    required this.description,
    required this.icon,
  });

  final String title;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: Theme.of(
            context,
          ).colorScheme.primaryContainer.withValues(alpha: 0.5),
          child: Icon(icon),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(description),
      ),
    );
  }
}
