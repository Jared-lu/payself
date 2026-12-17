import 'package:flutter_test/flutter_test.dart';
import 'package:xianji/domain/formatters.dart';
import 'package:xianji/domain/stats.dart';
import 'package:xianji/domain/time_category.dart';
import 'package:xianji/domain/time_entry.dart';

TimeEntry entry(
  String id,
  TimeCategory category,
  int minutes,
  DateTime endedAt, {
  String note = '',
}) {
  return TimeEntry(
    id: id,
    category: category,
    minutes: minutes,
    endedAt: endedAt,
    note: note,
  );
}

void main() {
  group('formatters', () {
    test('formatMinutes', () {
      expect(formatMinutes(0), '0 分钟');
      expect(formatMinutes(15), '15 分钟');
      expect(formatMinutes(60), '1 小时');
      expect(formatMinutes(80), '1 小时 20 分');
      expect(formatMinutes(125), '2 小时 5 分');
    });

    test('formatTimer pads and clamps', () {
      expect(formatTimer(const Duration(seconds: 5)), '00:00:05');
      expect(formatTimer(const Duration(minutes: 12, seconds: 34)), '00:12:34');
      expect(formatTimer(const Duration(hours: 1, minutes: 2, seconds: 3)),
          '01:02:03');
      expect(formatTimer(const Duration(seconds: -5)), '00:00:00');
    });

    test('formatDateHeader and week range', () {
      final wednesday = DateTime(2026, 12, 16, 9, 30);
      expect(weekdayLabel(wednesday), '三');
      expect(formatDateHeader(wednesday), '12月16日 · 周三');
      expect(startOfWeek(wednesday), DateTime(2026, 12, 14));
      expect(formatWeekRange(DateTime(2026, 12, 14)), '12月14日 – 20日');
      expect(formatWeekRange(DateTime(2026, 11, 30)), '11月30日 – 12月6日');
    });

    test('percentOf', () {
      expect(percentOf(1, 3), 33);
      expect(percentOf(0, 0), 0);
      expect(percentOf(60, 60), 100);
    });
  });

  group('day and week statistics', () {
    final day = DateTime(2026, 12, 16, 14); // 周三
    final entries = [
      entry('a', TimeCategory.self, 45, DateTime(2026, 12, 16, 8)),
      entry('b', TimeCategory.work, 120, DateTime(2026, 12, 16, 11)),
      entry('c', TimeCategory.work, 60, DateTime(2026, 12, 16, 18)),
      entry('d', TimeCategory.other, 30, DateTime(2026, 12, 15, 21)),
      entry('e', TimeCategory.self, 60, DateTime(2026, 12, 14, 7)),
      entry('f', TimeCategory.other, 90, DateTime(2026, 12, 13, 12)),
    ];

    test('summarizeDay only counts the same local day', () {
      final summary = summarizeDay(entries, day);
      expect(summary.of(TimeCategory.self), 45);
      expect(summary.of(TimeCategory.work), 180);
      expect(summary.of(TimeCategory.other), 0);
      expect(summary.total, 225);
      expect(summary.ratioOf(TimeCategory.self), closeTo(0.2, 1e-9));
    });

    test('summarizeDay handles empty day', () {
      final summary = summarizeDay(entries, DateTime(2026, 12, 20));
      expect(summary.total, 0);
      expect(summary.ratioOf(TimeCategory.self), 0);
    });

    test('entriesOnDay returns newest first', () {
      final list = entriesOnDay(entries, day);
      expect(list.map((e) => e.id), ['c', 'b', 'a']);
    });

    test('summarizeWeek uses Monday-Sunday and tracks elapsed days', () {
      final stats = summarizeWeek(
        entries,
        day,
        today: day,
        goalMinutes: 60,
      );
      expect(stats.weekStart, DateTime(2026, 12, 14));
      expect(stats.days, hasLength(7));
      expect(stats.trackedDays, 3); // 周一、周二、周三
      expect(stats.of(TimeCategory.self), 105);
      expect(stats.of(TimeCategory.work), 180);
      expect(stats.of(TimeCategory.other), 30);
      expect(stats.total, 315);
      // 周一 60 >= 60 达标；周二 0、周三 45 未达标
      expect(stats.goalDays, 1);
    });

    test('past week counts all seven days as tracked', () {
      final stats = summarizeWeek(
        entries,
        DateTime(2026, 12, 9),
        today: day,
        goalMinutes: 60,
      );
      expect(stats.weekStart, DateTime(2026, 12, 7));
      expect(stats.trackedDays, 7);
      expect(stats.total, 90);
    });

    test('future week has no tracked days', () {
      final stats = summarizeWeek(
        entries,
        DateTime(2026, 12, 23),
        today: day,
        goalMinutes: 60,
      );
      expect(stats.trackedDays, 0);
      expect(stats.goalDays, 0);
    });

    test('goalDays counts a day exactly meeting the goal', () {
      final list = [
        entry('x', TimeCategory.self, 30, DateTime(2026, 12, 14, 8)),
        entry('y', TimeCategory.self, 30, DateTime(2026, 12, 15, 8)),
        entry('z', TimeCategory.self, 30, DateTime(2026, 12, 16, 8)),
      ];
      final stats = summarizeWeek(
        list,
        DateTime(2026, 12, 16),
        today: DateTime(2026, 12, 16),
        goalMinutes: 30,
      );
      expect(stats.goalDays, 3);
    });
  });

  group('week insight', () {
    final today = DateTime(2026, 12, 16, 20);

    WeekStats statsFor(List<TimeEntry> entries, {int goal = 60}) =>
        summarizeWeek(entries, today, today: today, goalMinutes: goal);

    test('empty week', () {
      final insight = buildWeekInsight(statsFor([]));
      expect(insight.title, '这一周，还没有记录');
      expect(insight.selfRank, isNull);
    });

    test('no self time', () {
      final insight = buildWeekInsight(statsFor([
        entry('a', TimeCategory.work, 60, today),
      ]));
      expect(insight.title, '这一周，还没留时间给自己');
    });

    test('self first', () {
      final insight = buildWeekInsight(statsFor([
        entry('a', TimeCategory.self, 90, today),
        entry('b', TimeCategory.work, 60, today),
      ]));
      expect(insight.selfRank, 1);
      expect(insight.title, '这一周，你把自己放在了第一位');
      expect(insight.detail, '给自己的时间占本周记录的 60%。');
    });

    test('self ties for first and still counts as first', () {
      final insight = buildWeekInsight(statsFor([
        entry('a', TimeCategory.self, 60, today),
        entry('b', TimeCategory.work, 60, today),
      ]));
      expect(insight.selfRank, 1);
    });

    test('self second behind work', () {
      final insight = buildWeekInsight(statsFor([
        entry('a', TimeCategory.self, 30, today),
        entry('b', TimeCategory.work, 60, today),
      ]));
      expect(insight.selfRank, 2);
      expect(insight.title, '这一周，你把自己放在了第 2 位');
      expect(insight.detail, '距离第 1 位的「工作」还差 30 分钟。');
    });

    test('self third behind work and other', () {
      final insight = buildWeekInsight(statsFor([
        entry('a', TimeCategory.self, 15, today),
        entry('b', TimeCategory.work, 60, today),
        entry('c', TimeCategory.other, 40, today),
      ]));
      expect(insight.selfRank, 3);
      expect(insight.title, '这一周，你把自己放在了第 3 位');
      expect(insight.detail, '距离第 2 位的「其他」还差 25 分钟。');
    });
  });

  test('TimeEntry JSON round trip and validation', () {
    final original = TimeEntry(
      id: 'e1',
      category: TimeCategory.self,
      minutes: 45,
      endedAt: DateTime(2026, 12, 16, 14, 30),
      note: '读书',
    );
    final parsed = TimeEntry.tryFromJson(original.toJson());
    expect(parsed, isNotNull);
    expect(parsed!.id, 'e1');
    expect(parsed.category, TimeCategory.self);
    expect(parsed.minutes, 45);
    expect(parsed.endedAt, original.endedAt);
    expect(parsed.note, '读书');

    expect(TimeEntry.tryFromJson({'id': 'x'}), isNull);
    expect(
      TimeEntry.tryFromJson({
        'id': 'x',
        'category': 'self',
        'minutes': 0,
        'endedAt': DateTime(2026).toIso8601String(),
      }),
      isNull,
    );
  });
}
