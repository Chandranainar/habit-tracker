import 'package:flutter/material.dart';

import 'data/sqlite_lifestyle_repository.dart';
import 'services/notification_service.dart';
import 'state/lifestyle_controller.dart';
import 'ui/app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = LifestyleController(
    repository: SQLiteLifestyleRepository(),
    notificationService: NotificationService(),
  );
  await controller.initialize();
  runApp(LifestyleCoachApp(controller: controller));
}

class LifestyleCoachApp extends StatelessWidget {
  const LifestyleCoachApp({required this.controller, super.key});

  final LifestyleController controller;

  @override
  Widget build(BuildContext context) {
    return AppShell(controller: controller);
  }
}
