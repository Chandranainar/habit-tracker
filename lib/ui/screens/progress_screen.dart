import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../services/date_keys.dart';
import '../../state/lifestyle_controller.dart';
import '../widgets/app_card.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<LifestyleController>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppCard(
          title: '7-day health score',
          icon: Icons.bar_chart,
          child: SizedBox(
            height: 220,
            child: BarChart(
              BarChartData(
                maxY: 100,
                minY: 0,
                barGroups: [
                  for (var i = 0; i < controller.weekLogs.length; i++)
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: controller.weekLogs[i].healthScore.toDouble(),
                          width: 16,
                          color: Theme.of(context).colorScheme.primary,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ],
                    ),
                ],
                gridData: const FlGridData(show: true),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 34,
                      interval: 25,
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= controller.weekLogs.length) {
                          return const SizedBox.shrink();
                        }
                        final date = parseDateKey(
                          controller.weekLogs[index].dateKey,
                        );
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(DateFormat.E().format(date)),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          title: 'Weekly totals',
          icon: Icons.summarize_outlined,
          child: Column(
            children: [
              _MetricRow(
                icon: Icons.water_drop_outlined,
                label: 'Average water',
                value:
                    '${_average(controller.weekLogs.map((log) => log.waterTotalMl))} ml',
              ),
              _MetricRow(
                icon: Icons.directions_walk,
                label: 'Exercise minutes',
                value:
                    '${controller.weekLogs.fold<int>(0, (sum, log) => sum + log.exerciseMinutes)} min',
              ),
              _MetricRow(
                icon: Icons.menu_book_outlined,
                label: 'Study/work minutes',
                value:
                    '${controller.weekLogs.fold<int>(0, (sum, log) => sum + log.studyMinutes)} min',
              ),
              _MetricRow(
                icon: Icons.restaurant_outlined,
                label: 'Heavy dinners',
                value:
                    '${controller.weekMeals.where((meal) => meal.mealType == 'dinner' && meal.isHeavy).length}',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          title: 'Sleep log',
          icon: Icons.bedtime_outlined,
          child: Column(
            children: [
              for (final log in controller.weekLogs.reversed)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    DateFormat('EEE, MMM d').format(parseDateKey(log.dateKey)),
                  ),
                  subtitle: Text(
                    'Sleep ${log.sleepTime?.formatLabel() ?? '-'} • Wake ${log.wakeTime?.formatLabel() ?? '-'}',
                  ),
                  trailing: Text('${log.healthScore}/100'),
                ),
            ],
          ),
        ),
      ],
    );
  }

  int _average(Iterable<int> values) {
    final list = values.toList();
    if (list.isEmpty) {
      return 0;
    }
    return (list.fold<int>(0, (sum, value) => sum + value) / list.length)
        .round();
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label),
      trailing: Text(value),
    );
  }
}
