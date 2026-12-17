import '../domain/time_category.dart';

class AppSettings {
  const AppSettings({
    this.dailyGoalMinutes = 60,
    this.reminderEnabled = false,
    this.reminderHour = 21,
    this.reminderMinute = 0,
  });

  final int dailyGoalMinutes;
  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;

  AppSettings copyWith({
    int? dailyGoalMinutes,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
  }) {
    return AppSettings(
      dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
    );
  }

  Map<String, dynamic> toJson() => {
        'dailyGoalMinutes': dailyGoalMinutes,
        'reminderEnabled': reminderEnabled,
        'reminderHour': reminderHour,
        'reminderMinute': reminderMinute,
      };

  factory AppSettings.fromJson(Object? raw) {
    const fallback = AppSettings();
    if (raw is! Map) return fallback;
    final goal = raw['dailyGoalMinutes'];
    final enabled = raw['reminderEnabled'];
    final hour = raw['reminderHour'];
    final minute = raw['reminderMinute'];
    return AppSettings(
      dailyGoalMinutes: goal is int && goal >= 5 && goal <= 720
          ? goal
          : fallback.dailyGoalMinutes,
      reminderEnabled: enabled is bool ? enabled : fallback.reminderEnabled,
      reminderHour:
          hour is int && hour >= 0 && hour <= 23 ? hour : fallback.reminderHour,
      reminderMinute: minute is int && minute >= 0 && minute <= 59
          ? minute
          : fallback.reminderMinute,
    );
  }
}

class ActiveTimer {
  const ActiveTimer({required this.category, required this.startedAt});

  final TimeCategory category;
  final DateTime startedAt;

  Map<String, dynamic> toJson() => {
        'category': category.storageKey,
        'startedAt': startedAt.toIso8601String(),
      };

  static ActiveTimer? tryFromJson(Object? raw) {
    if (raw is! Map) return null;
    final startedAtRaw = raw['startedAt'];
    final startedAt =
        startedAtRaw is String ? DateTime.tryParse(startedAtRaw) : null;
    if (startedAt == null) return null;
    return ActiveTimer(
      category: timeCategoryFromName(raw['category']),
      startedAt: startedAt.toLocal(),
    );
  }
}
