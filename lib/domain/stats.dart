import 'formatters.dart';
import 'time_category.dart';
import 'time_entry.dart';

DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

DateTime addDays(DateTime dt, int days) =>
    DateTime(dt.year, dt.month, dt.day + days);

/// 自然周从周一开始。
DateTime startOfWeek(DateTime dt) {
  final day = dateOnly(dt);
  return addDays(day, -(day.weekday - 1));
}

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

class DayTotals {
  const DayTotals({required this.day, required this.minutes});

  final DateTime day;
  final Map<TimeCategory, int> minutes;

  int of(TimeCategory category) => minutes[category] ?? 0;

  int get total {
    var sum = 0;
    for (final category in TimeCategory.values) {
      sum += of(category);
    }
    return sum;
  }

  double ratioOf(TimeCategory category) =>
      total == 0 ? 0 : of(category) / total;
}

DayTotals summarizeDay(Iterable<TimeEntry> entries, DateTime day) {
  final totals = <TimeCategory, int>{
    for (final category in TimeCategory.values) category: 0,
  };
  for (final entry in entries) {
    if (isSameDay(entry.endedAt, day)) {
      totals[entry.category] = totals[entry.category]! + entry.minutes;
    }
  }
  return DayTotals(day: dateOnly(day), minutes: totals);
}

List<TimeEntry> entriesOnDay(Iterable<TimeEntry> entries, DateTime day) {
  final result = entries.where((e) => isSameDay(e.endedAt, day)).toList()
    ..sort((a, b) => b.endedAt.compareTo(a.endedAt));
  return result;
}

class WeekStats {
  const WeekStats({
    required this.weekStart,
    required this.days,
    required this.goalMinutes,
    required this.trackedDays,
  });

  final DateTime weekStart;
  final List<DayTotals> days;
  final int goalMinutes;

  /// 本周已经过去、可以参与目标统计的天数（历史周为 7，本周为周一到今天）。
  final int trackedDays;

  int of(TimeCategory category) {
    var sum = 0;
    for (final day in days) {
      sum += day.of(category);
    }
    return sum;
  }

  int get total {
    var sum = 0;
    for (final day in days) {
      sum += day.total;
    }
    return sum;
  }

  double ratioOf(TimeCategory category) =>
      total == 0 ? 0 : of(category) / total;

  int get goalDays {
    var count = 0;
    for (var i = 0; i < trackedDays && i < days.length; i++) {
      if (days[i].of(TimeCategory.self) >= goalMinutes) count++;
    }
    return count;
  }
}

WeekStats summarizeWeek(
  Iterable<TimeEntry> entries,
  DateTime anyDayInWeek, {
  required DateTime today,
  required int goalMinutes,
}) {
  final weekStart = startOfWeek(anyDayInWeek);
  final todayDate = dateOnly(today);
  final currentWeekStart = startOfWeek(todayDate);

  var trackedDays = 7;
  if (weekStart == currentWeekStart) {
    trackedDays = todayDate.weekday;
  } else if (weekStart.isAfter(currentWeekStart)) {
    trackedDays = 0;
  }

  final days = List<DayTotals>.generate(
    7,
    (index) => summarizeDay(entries, addDays(weekStart, index)),
  );

  return WeekStats(
    weekStart: weekStart,
    days: days,
    goalMinutes: goalMinutes,
    trackedDays: trackedDays,
  );
}

class WeekInsight {
  const WeekInsight({
    required this.title,
    required this.detail,
    this.selfRank,
  });

  final String title;
  final String detail;
  final int? selfRank;
}

WeekInsight buildWeekInsight(WeekStats stats) {
  if (stats.total == 0) {
    return const WeekInsight(
      title: '这一周，还没有记录',
      detail: '从一笔 15 分钟开始，把时间先留给自己。',
    );
  }

  final selfMinutes = stats.of(TimeCategory.self);
  if (selfMinutes == 0) {
    return const WeekInsight(
      title: '这一周，还没留时间给自己',
      detail: '不用多，下一笔先记 15 分钟。',
    );
  }

  final ordered = [...TimeCategory.values]..sort((a, b) {
      final cmp = stats.of(b).compareTo(stats.of(a));
      if (cmp != 0) return cmp;
      // 并列时把「自己」排在前面，同分也算并列第一。
      return a.index.compareTo(b.index);
    });

  final rank = ordered.indexOf(TimeCategory.self) + 1;
  final ratio = (stats.ratioOf(TimeCategory.self) * 100).round();

  if (rank == 1) {
    return WeekInsight(
      title: '这一周，你把自己放在了第一位',
      detail: '给自己的时间占本周记录的 $ratio%。',
      selfRank: 1,
    );
  }

  final above = ordered[rank - 2];
  final diff = stats.of(above) - selfMinutes;
  return WeekInsight(
    title: '这一周，你把自己放在了第 $rank 位',
    detail: '距离第 ${rank - 1} 位的「${above.label}」还差 ${formatMinutes(diff)}。',
    selfRank: rank,
  );
}
