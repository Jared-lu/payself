import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// 提醒能力的接口，方便在测试中替换为假实现。
abstract class ReminderScheduler {
  bool get isSupported;

  Future<void> init();

  Future<bool> requestPermission();

  Future<void> scheduleDaily({required int hour, required int minute});

  Future<void> cancel();

  Future<void> rescheduleIfNeeded({
    required bool enabled,
    required int hour,
    required int minute,
  });
}

/// 本地每日提醒：不依赖服务器，每天在设定时间发一条通知。
class ReminderService implements ReminderScheduler {
  ReminderService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const int reminderId = 1001;
  static const String channelId = 'xianji_daily_reminder';
  static const String channelName = '每日提醒';
  static const String channelDescription = '每天一次，提醒你先把时间留给自己';

  @override
  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<void> init() async {
    if (!isSupported || _initialized) return;
    try {
      tz_data.initializeTimeZones();
      await _configureLocalTimeZone();

      const settings = InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_xianji'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      );
      await _plugin.initialize(settings);
      _initialized = true;
    } catch (error) {
      debugPrint('先己：初始化提醒失败（$error）');
    }
  }

  Future<void> _configureLocalTimeZone() async {
    try {
      final name = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(name));
    } catch (_) {
      final offset = DateTime.now().timeZoneOffset;
      final hours = offset.inHours;
      final isWholeHour = offset.inMinutes == hours * 60;
      if (isWholeHour && hours >= -12 && hours <= 14) {
        // Etc/GMT 的符号与常识相反：UTC+8 对应 Etc/GMT-8。
        final zone = hours == 0
            ? 'Etc/UTC'
            : 'Etc/GMT${hours > 0 ? '-' : '+'}${hours.abs()}';
        try {
          tz.setLocalLocation(tz.getLocation(zone));
          return;
        } catch (_) {}
      }
      tz.setLocalLocation(tz.UTC);
    }
  }

  @override
  Future<bool> requestPermission() async {
    if (!isSupported) return false;
    if (!_initialized) await init();
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        final granted = await android?.requestNotificationsPermission();
        return granted ?? true;
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final ios = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        final granted = await ios?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? true;
      }
      return false;
    } catch (error) {
      debugPrint('先己：申请通知权限失败（$error）');
      return false;
    }
  }

  @override
  Future<void> scheduleDaily({required int hour, required int minute}) async {
    if (!isSupported) return;
    if (!_initialized) await init();
    try {
      await _plugin.cancel(reminderId);
      final now = tz.TZDateTime.now(tz.local);
      var scheduled = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );
      if (!scheduled.isAfter(now)) {
        scheduled = tz.TZDateTime(
          tz.local,
          now.year,
          now.month,
          now.day + 1,
          hour,
          minute,
        );
      }

      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: channelDescription,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          icon: 'ic_stat_xianji',
          color: Color(0xFF117A5C),
        ),
        iOS: DarwinNotificationDetails(),
      );

      await _plugin.zonedSchedule(
        reminderId,
        '先己',
        '今天，留时间给自己了吗？哪怕只有 15 分钟。',
        scheduled,
        details,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (error) {
      debugPrint('先己：安排每日提醒失败（$error）');
    }
  }

  @override
  Future<void> cancel() async {
    if (!isSupported) return;
    try {
      await _plugin.cancel(reminderId);
    } catch (error) {
      debugPrint('先己：取消每日提醒失败（$error）');
    }
  }

  @override
  Future<void> rescheduleIfNeeded({
    required bool enabled,
    required int hour,
    required int minute,
  }) async {
    if (!isSupported) return;
    if (enabled) {
      await scheduleDaily(hour: hour, minute: minute);
    } else {
      await cancel();
    }
  }
}
