import 'package:flutter/widgets.dart';

import 'data/app_controller.dart';
import 'services/reminder_service.dart';

/// 向下提供控制器（同时监听其变化）与提醒服务。
class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required this.reminders,
    required super.child,
  }) : super(notifier: controller);

  final ReminderScheduler reminders;

  AppController get controller => notifier!;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope 未找到：请确认已在根部包裹 AppScope');
    return scope!;
  }
}
