import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/lifestyle_controller.dart';
import '../widgets/app_card.dart';
import '../widgets/score_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<LifestyleController>();
    final log = controller.todayLog;
    final settings = controller.settings;
    final waterProgress =
        settings.waterTargetMl == 0
            ? 0.0
            : (log.waterTotalMl / settings.waterTargetMl).clamp(0.0, 1.0);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppCard(
          child: Row(
            children: [
              ScoreRing(score: log.healthScore),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _scoreMessage(log.healthScore),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(controller.latestSuggestion),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      key: const ValueKey('today_add_water_250'),
                      onPressed: () => controller.addWater(250),
                      icon: const Icon(Icons.water_drop),
                      label: const Text('+250 ml'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          title: 'Hydration',
          icon: Icons.water_drop_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LinearProgressIndicator(value: waterProgress),
              const SizedBox(height: 8),
              Text('${log.waterTotalMl} / ${settings.waterTargetMl} ml'),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => controller.addWater(250),
                    icon: const Icon(Icons.add),
                    label: const Text('250 ml'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => controller.addWater(500),
                    icon: const Icon(Icons.add),
                    label: const Text('500 ml'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          title: 'Today checklist',
          icon: Icons.checklist,
          child: Column(
            children: [
              _ChecklistRow(
                label: 'Wake time',
                detail: log.wakeTime?.formatLabel() ?? 'Not logged',
                done: log.wakeTime != null,
              ),
              _ChecklistRow(
                label: 'Breakfast',
                detail:
                    controller.todayMeals.any((meal) => meal.isBreakfast)
                        ? 'Logged'
                        : 'Missing',
                done: controller.todayMeals.any((meal) => meal.isBreakfast),
              ),
              _ChecklistRow(
                label: 'Water target',
                detail: '${log.waterTotalMl} ml',
                done: log.waterTotalMl >= settings.waterTargetMl,
              ),
              _ChecklistRow(
                label: 'Exercise',
                detail: '${log.exerciseMinutes} min',
                done: log.exerciseMinutes >= settings.exerciseGoalMinutes,
              ),
              _ChecklistRow(
                label: 'Study/work',
                detail: '${log.studyMinutes} min',
                done: log.studyMinutes >= settings.studyGoalMinutes,
              ),
              _ChecklistRow(
                label: 'Sleep time',
                detail: log.sleepTime?.formatLabel() ?? 'Not logged',
                done: log.sleepTime != null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          title: 'Score breakdown',
          icon: Icons.speed_outlined,
          child: Column(
            children: [
              _BreakdownRow(
                label: 'Sleep',
                value: controller.todayBreakdown.sleep,
                total: 20,
              ),
              _BreakdownRow(
                label: 'Meals',
                value: controller.todayBreakdown.meals,
                total: 25,
              ),
              _BreakdownRow(
                label: 'Hydration',
                value: controller.todayBreakdown.hydration,
                total: 20,
              ),
              _BreakdownRow(
                label: 'Exercise',
                value: controller.todayBreakdown.exercise,
                total: 15,
              ),
              _BreakdownRow(
                label: 'Study/work',
                value: controller.todayBreakdown.study,
                total: 10,
              ),
              _BreakdownRow(
                label: 'Mood + energy',
                value: controller.todayBreakdown.checkIn,
                total: 10,
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _scoreMessage(int score) {
    if (score >= 80) {
      return 'Strong routine today';
    }
    if (score >= 55) {
      return 'Steady, with room to improve';
    }
    return 'Small fixes can lift today';
  }
}

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({
    required this.label,
    required this.detail,
    required this.done,
  });

  final String label;
  final String detail;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        done ? Icons.check_circle : Icons.radio_button_unchecked,
        color:
            done
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outline,
      ),
      title: Text(label),
      trailing: Text(detail),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.label,
    required this.value,
    required this.total,
  });

  final String label;
  final int value;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 96, child: Text(label)),
          Expanded(
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : value / total,
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 48,
            child: Text(
              '$value/$total',
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
        ],
      ),
    );
  }
}
