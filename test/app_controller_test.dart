import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xianji/data/app_controller.dart';
import 'package:xianji/data/local_store.dart';
import 'package:xianji/domain/time_category.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;
  late LocalStore store;
  late DateTime now;

  Future<void> setUpStore([Map<String, Object> initial = const {}]) async {
    SharedPreferences.setMockInitialValues(initial);
    prefs = await SharedPreferences.getInstance();
    store = LocalStore(prefs);
    now = DateTime(2026, 12, 16, 9, 0);
  }

  AppController buildController() => AppController(store, now: () => now);

  setUp(() async {
    await setUpStore();
  });

  test('add, edit, delete and undo entries', () async {
    final controller = buildController();
    final entry = controller.addEntry(
      category: TimeCategory.self,
      minutes: 45,
      note: '  读书  ',
    );
    expect(entry.note, '读书');
    expect(entry.minutes, 45);
    expect(controller.todaySummary.of(TimeCategory.self), 45);

    controller.updateEntry(
      entry.copyWith(category: TimeCategory.work, minutes: 999, note: ' 写周报 '),
    );
    expect(controller.entries.single.category, TimeCategory.work);
    expect(controller.entries.single.minutes, 720);
    expect(controller.entries.single.note, '写周报');

    controller.deleteEntry(entry.id);
    expect(controller.entries, isEmpty);

    controller.insertEntry(entry);
    expect(controller.entries.single.id, entry.id);

    // 重复插入同一个 id 不会产生两条记录
    controller.insertEntry(entry);
    expect(controller.entries, hasLength(1));
  });

  test('entries default to today and sort newest first', () async {
    final controller = buildController();
    now = DateTime(2026, 12, 16, 9, 0);
    final first = controller.addEntry(category: TimeCategory.self, minutes: 15);
    now = DateTime(2026, 12, 16, 10, 0);
    final second =
        controller.addEntry(category: TimeCategory.work, minutes: 30);
    expect(controller.entries.map((e) => e.id), [second.id, first.id]);
    expect(controller.todayEntries, hasLength(2));

    now = DateTime(2026, 12, 17, 8, 0);
    expect(controller.todayEntries, isEmpty);
  });

  test('data survives controller restart', () async {
    final controller = buildController();
    controller.addEntry(category: TimeCategory.self, minutes: 30, note: '健身');
    controller.setDailyGoal(90);
    controller.setReminderEnabled(true);
    controller.setReminderTime(7, 45);
    await pumpEventQueue();

    final restored = buildController();
    expect(restored.entries.single.note, '健身');
    expect(restored.settings.dailyGoalMinutes, 90);
    expect(restored.settings.reminderEnabled, isTrue);
    expect(restored.settings.reminderHour, 7);
    expect(restored.settings.reminderMinute, 45);
  });

  test('corrupted storage falls back safely', () async {
    await setUpStore({
      LocalStore.entriesKey: 'not-json',
      LocalStore.settingsKey: '{"dailyGoalMinutes":"bad"}',
      LocalStore.timerKey: '{oops',
    });
    final controller = buildController();
    expect(controller.entries, isEmpty);
    expect(controller.settings.dailyGoalMinutes, 60);
    expect(controller.activeTimer, isNull);
  });

  test('timer rounds up to minutes and records entry', () async {
    final controller = buildController();
    controller.startTimer(TimeCategory.self);
    expect(controller.isTimerRunning(TimeCategory.self), isTrue);

    now = now.add(const Duration(minutes: 12, seconds: 34));
    expect(controller.timerElapsed(), const Duration(minutes: 12, seconds: 34));

    final entry = controller.stopTimer();
    expect(entry, isNotNull);
    expect(entry!.category, TimeCategory.self);
    expect(entry.minutes, 13);
    expect(entry.endedAt, now);
    expect(controller.activeTimer, isNull);
    expect(controller.todaySummary.of(TimeCategory.self), 13);
  });

  test('timer shorter than a second still records one minute', () async {
    final controller = buildController();
    controller.startTimer(TimeCategory.work);
    final entry = controller.stopTimer();
    expect(entry!.minutes, 1);
  });

  test('running timer survives restart', () async {
    final controller = buildController();
    controller.startTimer(TimeCategory.self);
    await pumpEventQueue();

    now = now.add(const Duration(minutes: 5));
    final restored = buildController();
    expect(restored.activeTimer, isNotNull);
    expect(restored.activeTimer!.category, TimeCategory.self);
    expect(restored.timerElapsed(), const Duration(minutes: 5));

    final entry = restored.stopTimer();
    expect(entry!.minutes, 5);
  });

  test('starting another timer saves the previous one first', () async {
    final controller = buildController();
    controller.startTimer(TimeCategory.self);
    now = now.add(const Duration(minutes: 10));
    final previous = controller.startTimer(TimeCategory.work);
    expect(previous, isNotNull);
    expect(previous!.category, TimeCategory.self);
    expect(previous.minutes, 10);
    expect(controller.isTimerRunning(TimeCategory.work), isTrue);
    expect(controller.entries, hasLength(1));
  });

  test('goal and reminder values are clamped', () async {
    final controller = buildController();
    controller.setDailyGoal(1);
    expect(controller.goalMinutes, 5);
    controller.setDailyGoal(2000);
    expect(controller.goalMinutes, 720);
    controller.setReminderTime(30, -5);
    expect(controller.settings.reminderHour, 23);
    expect(controller.settings.reminderMinute, 0);
  });

  test('clearAllEntries keeps settings', () async {
    final controller = buildController();
    controller.setDailyGoal(45);
    controller.addEntry(category: TimeCategory.self, minutes: 20);
    controller.startTimer(TimeCategory.work);
    controller.clearAllEntries();

    expect(controller.entries, isEmpty);
    expect(controller.activeTimer, isNull);
    expect(controller.goalMinutes, 45);

    await pumpEventQueue();
    final restored = buildController();
    expect(restored.entries, isEmpty);
    expect(restored.activeTimer, isNull);
    expect(restored.goalMinutes, 45);
  });
}
