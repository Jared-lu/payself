import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_scope.dart';
import 'data/app_controller.dart';
import 'screens/home_shell.dart';
import 'services/reminder_service.dart';
import 'theme/app_theme.dart';

class XianjiApp extends StatelessWidget {
  const XianjiApp({
    super.key,
    required this.controller,
    required this.reminders,
  });

  final AppController controller;
  final ReminderScheduler reminders;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: controller,
      reminders: reminders,
      child: MaterialApp(
        title: '先己',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        locale: const Locale('zh', 'CN'),
        supportedLocales: const [Locale('zh', 'CN'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const HomeShell(),
      ),
    );
  }
}
