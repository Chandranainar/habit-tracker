import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifestyle_coach/data/memory_lifestyle_repository.dart';
import 'package:lifestyle_coach/main.dart';
import 'package:lifestyle_coach/services/notification_service.dart';
import 'package:lifestyle_coach/services/reminder_planner.dart';
import 'package:lifestyle_coach/state/lifestyle_controller.dart';

void main() {
  testWidgets('today dashboard updates after adding water', (tester) async {
    final controller = await _testController();
    await tester.pumpWidget(LifestyleCoachApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Today checklist'), findsOneWidget);
    expect(find.text('0 / 2500 ml'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('today_add_water_250')));
    await tester.pumpAndSettle();

    expect(find.text('250 / 2500 ml'), findsOneWidget);
  });

  testWidgets('food coach shows local advice for heavy dinner', (tester) async {
    final controller = await _testController();
    await tester.pumpWidget(LifestyleCoachApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_food')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('food_coach_input')),
      '3 parotta at night',
    );
    await tester.tap(find.byKey(const ValueKey('food_coach_save')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Parotta is fine occasionally'), findsWidgets);
  });

  testWidgets('settings save updates water target', (tester) async {
    final controller = await _testController();
    await tester.pumpWidget(LifestyleCoachApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_settings')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('settings_water_target')),
      '3000',
    );
    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings_save')));
    await tester.pumpAndSettle();

    expect(controller.settings.waterTargetMl, 3000);
  });
}

Future<LifestyleController> _testController() async {
  final controller = LifestyleController(
    repository: MemoryLifestyleRepository(),
    notificationService: _TestNotificationService(),
    now: () => DateTime(2026, 6, 18, 8),
  );
  await controller.initialize();
  return controller;
}

class _TestNotificationService extends NotificationService {
  List<ScheduledReminder> scheduled = const [];
  var cancelled = false;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> requestPermission() async {}

  @override
  Future<void> scheduleWaterReminders(List<ScheduledReminder> reminders) async {
    scheduled = reminders;
  }

  @override
  Future<void> cancelWaterReminders() async {
    cancelled = true;
  }
}
