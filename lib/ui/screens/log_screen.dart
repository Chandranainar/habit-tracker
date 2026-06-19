import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/clock_time.dart';
import '../../models/daily_log.dart';
import '../../state/lifestyle_controller.dart';
import '../widgets/app_card.dart';

class LogScreen extends StatefulWidget {
  const LogScreen({super.key});

  @override
  State<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends State<LogScreen> {
  final _exerciseController = TextEditingController();
  final _studyController = TextEditingController();
  final _mealController = TextEditingController();
  ClockTime? _wakeTime;
  ClockTime? _sleepTime;
  var _mood = 3;
  var _energy = 3;
  var _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) {
      return;
    }
    final log = context.read<LifestyleController>().todayLog;
    _wakeTime = log.wakeTime;
    _sleepTime = log.sleepTime;
    _exerciseController.text = log.exerciseMinutes.toString();
    _studyController.text = log.studyMinutes.toString();
    _mood = log.mood ?? 3;
    _energy = log.energy ?? 3;
    _loaded = true;
  }

  @override
  void dispose() {
    _exerciseController.dispose();
    _studyController.dispose();
    _mealController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<LifestyleController>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppCard(
          title: 'Routine',
          icon: Icons.bedtime_outlined,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed:
                          () => _pickTime(
                            current: _wakeTime ?? controller.settings.wakeTime,
                            onPicked:
                                (value) => setState(() => _wakeTime = value),
                          ),
                      icon: const Icon(Icons.wb_sunny_outlined),
                      label: Text(_wakeTime?.formatLabel() ?? 'Wake time'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed:
                          () => _pickTime(
                            current:
                                _sleepTime ?? controller.settings.sleepTime,
                            onPicked:
                                (value) => setState(() => _sleepTime = value),
                          ),
                      icon: const Icon(Icons.nightlight_outlined),
                      label: Text(_sleepTime?.formatLabel() ?? 'Sleep time'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _exerciseController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Exercise minutes',
                        prefixIcon: Icon(Icons.directions_walk),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _studyController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Study/work minutes',
                        prefixIcon: Icon(Icons.menu_book_outlined),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _SliderRow(
                label: 'Mood',
                icon: Icons.mood_outlined,
                value: _mood,
                onChanged: (value) => setState(() => _mood = value),
              ),
              _SliderRow(
                label: 'Energy',
                icon: Icons.bolt_outlined,
                value: _energy,
                onChanged: (value) => setState(() => _energy = value),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _saveDailyDetails(controller),
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Save daily log'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          title: 'Water',
          icon: Icons.water_drop_outlined,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: () => controller.addWater(250),
                icon: const Icon(Icons.add),
                label: const Text('250 ml'),
              ),
              FilledButton.tonalIcon(
                onPressed: () => controller.addWater(500),
                icon: const Icon(Icons.add),
                label: const Text('500 ml'),
              ),
              Chip(
                avatar: const Icon(Icons.local_drink_outlined, size: 18),
                label: Text('${controller.todayLog.waterTotalMl} ml today'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          title: 'Meal',
          icon: Icons.restaurant_outlined,
          child: Column(
            children: [
              TextField(
                controller: _mealController,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _saveMeal(controller),
                decoration: const InputDecoration(
                  labelText: 'Example: 3 parotta at night',
                  prefixIcon: Icon(Icons.restaurant_menu),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _saveMeal(controller),
                  icon: const Icon(Icons.auto_awesome_outlined),
                  label: const Text('Analyze and save meal'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          title: 'Today meals',
          icon: Icons.receipt_long_outlined,
          child:
              controller.todayMeals.isEmpty
                  ? const Text('No meals logged yet.')
                  : Column(
                    children: [
                      for (final meal in controller.todayMeals.reversed)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(meal.rawText),
                          subtitle: Text('${meal.mealType} • ${meal.advice}'),
                          trailing: _HeavinessChip(heaviness: meal.heaviness),
                        ),
                    ],
                  ),
        ),
      ],
    );
  }

  Future<void> _pickTime({
    required ClockTime current,
    required ValueChanged<ClockTime> onPicked,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
    );
    if (picked != null) {
      onPicked(ClockTime(picked.hour, picked.minute));
    }
  }

  Future<void> _saveDailyDetails(LifestyleController controller) async {
    final log = DailyLog(
      dateKey: controller.todayKey,
      wakeTime: _wakeTime,
      sleepTime: _sleepTime,
      waterTotalMl: controller.todayLog.waterTotalMl,
      exerciseMinutes: int.tryParse(_exerciseController.text.trim()) ?? 0,
      studyMinutes: int.tryParse(_studyController.text.trim()) ?? 0,
      mood: _mood,
      energy: _energy,
      healthScore: controller.todayLog.healthScore,
    );
    await controller.saveDailyDetails(log: log);
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Daily log saved')));
    }
  }

  Future<void> _saveMeal(LifestyleController controller) async {
    final text = _mealController.text.trim();
    if (text.isEmpty) {
      return;
    }
    final meal = await controller.addMeal(text);
    _mealController.clear();
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(meal.advice)));
    }
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 8),
        SizedBox(width: 58, child: Text(label)),
        Expanded(
          child: Slider(
            value: value.toDouble(),
            min: 1,
            max: 5,
            divisions: 4,
            label: '$value',
            onChanged: (next) => onChanged(next.round()),
          ),
        ),
        SizedBox(width: 24, child: Text('$value')),
      ],
    );
  }
}

class _HeavinessChip extends StatelessWidget {
  const _HeavinessChip({required this.heaviness});

  final int heaviness;

  @override
  Widget build(BuildContext context) {
    final label = switch (heaviness) {
      0 => 'light',
      1 => 'normal',
      2 => 'heavy',
      _ => 'very heavy',
    };
    return Chip(label: Text(label));
  }
}
