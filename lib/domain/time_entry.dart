import 'time_category.dart';

/// 一条时间记录。时长以整数分钟存储，endedAt 为发生时间（本地时间）。
class TimeEntry {
  const TimeEntry({
    required this.id,
    required this.category,
    required this.minutes,
    required this.endedAt,
    this.note = '',
  });

  final String id;
  final TimeCategory category;
  final int minutes;
  final DateTime endedAt;
  final String note;

  TimeEntry copyWith({
    String? id,
    TimeCategory? category,
    int? minutes,
    DateTime? endedAt,
    String? note,
  }) {
    return TimeEntry(
      id: id ?? this.id,
      category: category ?? this.category,
      minutes: minutes ?? this.minutes,
      endedAt: endedAt ?? this.endedAt,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category.storageKey,
        'minutes': minutes,
        'endedAt': endedAt.toIso8601String(),
        'note': note,
      };

  static TimeEntry? tryFromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final minutes = raw['minutes'];
    final endedAtRaw = raw['endedAt'];
    if (id is! String || id.isEmpty) return null;
    if (minutes is! int || minutes < 1 || minutes > 720) return null;
    final endedAt = endedAtRaw is String ? DateTime.tryParse(endedAtRaw) : null;
    if (endedAt == null) return null;
    final note = raw['note'];
    return TimeEntry(
      id: id,
      category: timeCategoryFromName(raw['category']),
      minutes: minutes,
      endedAt: endedAt.toLocal(),
      note: note is String ? note : '',
    );
  }
}
