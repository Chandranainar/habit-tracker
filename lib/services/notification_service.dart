import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as timezone_data;
import 'package:timezone/timezone.dart' as tz;

import 'reminder_planner.dart';

class NotificationService {
  NotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  Future<void> initialize() async {
    timezone_data.initializeTimeZones();
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const settings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(settings);
    await requestPermission();
  }

  Future<void> requestPermission() async {
    final android =
        _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
    await android?.requestNotificationsPermission();
  }

  Future<void> scheduleWaterReminders(List<ScheduledReminder> reminders) async {
    await cancelWaterReminders();
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'water_reminders',
        'Water reminders',
        channelDescription: 'Hydration reminders during active hours',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
    );

    for (final reminder in reminders) {
      await _plugin.zonedSchedule(
        reminder.id,
        'Time for water',
        'Drink a glass of water and log it in LifeStyle Coach.',
        tz.TZDateTime.from(reminder.time, tz.local),
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: 'water',
      );
    }
  }

  Future<void> cancelWaterReminders() async {
    for (var i = 0; i < ReminderPlanner.maxWaterReminders; i++) {
      await _plugin.cancel(ReminderPlanner.firstWaterReminderId + i);
    }
  }
}
