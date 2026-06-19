import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_settings.dart';
import '../../models/clock_time.dart';
import '../../state/lifestyle_controller.dart';
import '../widgets/app_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _waterController = TextEditingController();
  final _intervalController = TextEditingController();
  final _exerciseController = TextEditingController();
  final _studyController = TextEditingController();
  ClockTime _wakeTime = ClockTime.wakeDefault;
  ClockTime _sleepTime = ClockTime.sleepDefault;
  ClockTime _reminderEndTime = ClockTime.reminderEndDefault;
  var _remindersEnabled = true;
  var _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) {
      return;
    }
    final settings = context.read<LifestyleController>().settings;
    _wakeTime = settings.wakeTime;
    _sleepTime = settings.sleepTime;
    _reminderEndTime = settings.reminderEndTime;
    _remindersEnabled = settings.remindersEnabled;
    _waterController.text = settings.waterTargetMl.toString();
    _intervalController.text = settings.reminderIntervalMinutes.toString();
    _exerciseController.text = settings.exerciseGoalMinutes.toString();
    _studyController.text = settings.studyGoalMinutes.toString();
    _loaded = true;
  }

  @override
  void dispose() {
    _waterController.dispose();
    _intervalController.dispose();
    _exerciseController.dispose();
    _studyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<LifestyleController>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppCard(
          title: 'Routine defaults',
          icon: Icons.schedule_outlined,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed:
                          () => _pickTime(
                            current: _wakeTime,
                            onPicked:
                                (value) => setState(() => _wakeTime = value),
                          ),
                      icon: const Icon(Icons.wb_sunny_outlined),
                      label: Text('Wake ${_wakeTime.formatLabel()}'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed:
                          () => _pickTime(
                            current: _sleepTime,
                            onPicked:
                                (value) => setState(() => _sleepTime = value),
                          ),
                      icon: const Icon(Icons.nightlight_outlined),
                      label: Text('Sleep ${_sleepTime.formatLabel()}'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _exerciseController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Exercise goal minutes',
                  prefixIcon: Icon(Icons.directions_walk),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _studyController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Study/work goal minutes',
                  prefixIcon: Icon(Icons.menu_book_outlined),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          title: 'Water reminders',
          icon: Icons.notifications_active_outlined,
          child: Column(
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Enable reminders'),
                value: _remindersEnabled,
                onChanged: (value) => setState(() => _remindersEnabled = value),
              ),
              TextField(
                key: const ValueKey('settings_water_target'),
                controller: _waterController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Daily water target ml',
                  prefixIcon: Icon(Icons.water_drop_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _intervalController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Reminder interval minutes',
                  prefixIcon: Icon(Icons.timer_outlined),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed:
                      () => _pickTime(
                        current: _reminderEndTime,
                        onPicked:
                            (value) => setState(() => _reminderEndTime = value),
                      ),
                  icon: const Icon(Icons.do_not_disturb_on_outlined),
                  label: Text(
                    'Stop reminders at ${_reminderEndTime.formatLabel()}',
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            key: const ValueKey('settings_save'),
            onPressed: () => _save(controller),
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save settings'),
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          title: 'Privacy',
          icon: Icons.lock_outline,
          child: const Text(
            'All lifestyle data is stored offline on this phone. Version 1 does not use login, cloud sync, or API AI.',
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

  Future<void> _save(LifestyleController controller) async {
    final settings = AppSettings(
      wakeTime: _wakeTime,
      sleepTime: _sleepTime,
      waterTargetMl: _boundedInt(_waterController.text, 2500, 500, 6000),
      reminderIntervalMinutes: _boundedInt(
        _intervalController.text,
        90,
        30,
        240,
      ),
      reminderEndTime: _reminderEndTime,
      exerciseGoalMinutes: _boundedInt(_exerciseController.text, 30, 0, 180),
      studyGoalMinutes: _boundedInt(_studyController.text, 120, 0, 720),
      remindersEnabled: _remindersEnabled,
    );
    await controller.saveSettings(settings);
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Settings saved')));
    }
  }

  int _boundedInt(String text, int fallback, int min, int max) {
    final value = int.tryParse(text.trim()) ?? fallback;
    return value.clamp(min, max);
  }
}
