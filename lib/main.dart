import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/app_controller.dart';
import 'data/local_store.dart';
import 'services/reminder_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.surface,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  final prefs = await SharedPreferences.getInstance();
  final controller = AppController(LocalStore(prefs));
  final reminders = ReminderService();
  await reminders.init();
  final settings = controller.settings;
  await reminders.rescheduleIfNeeded(
    enabled: settings.reminderEnabled,
    hour: settings.reminderHour,
    minute: settings.reminderMinute,
  );

  runApp(XianjiApp(controller: controller, reminders: reminders));
}
