import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xianji/app.dart';
import 'package:xianji/data/app_controller.dart';
import 'package:xianji/data/local_store.dart';
import 'package:xianji/domain/time_category.dart';
import 'package:xianji/services/reminder_service.dart';
import 'package:xianji/widgets/allocation_bar.dart';

class FakeReminderScheduler implements ReminderScheduler {
  bool supported = true;
  bool permissionGranted = true;
  int requestCount = 0;
  int? scheduledHour;
  int? scheduledMinute;
  bool cancelled = false;

  @override
  bool get isSupported => supported;

  @override
  Future<void> init() async {}

  @override
  Future<bool> requestPermission() async {
    requestCount++;
    return permissionGranted;
  }

  @override
  Future<void> scheduleDaily({required int hour, required int minute}) async {
    scheduledHour = hour;
    scheduledMinute = minute;
  }

  @override
  Future<void> cancel() async {
    cancelled = true;
  }

  @override
  Future<void> rescheduleIfNeeded({
    required bool enabled,
    required int hour,
    required int minute,
  }) async {
    if (enabled) {
      await scheduleDaily(hour: hour, minute: minute);
    } else {
      await cancel();
    }
  }
}

class Harness {
  Harness(this.controller, this.reminders);

  final AppController controller;
  final FakeReminderScheduler reminders;
}

Future<Harness> pumpApp(
  WidgetTester tester, {
  DateTime Function()? clock,
  FakeReminderScheduler? reminders,
  Map<String, Object> initial = const {},
  Size size = const Size(390, 844),
}) async {
  SharedPreferences.setMockInitialValues(initial);
  final prefs = await SharedPreferences.getInstance();
  final controller = AppController(
    LocalStore(prefs),
    now: clock ?? () => DateTime(2026, 12, 16, 14, 30),
  );
  final fake = reminders ?? FakeReminderScheduler();

  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(XianjiApp(controller: controller, reminders: fake));
  await tester.pumpAndSettle();
  return Harness(controller, fake);
}

void main() {
  testWidgets('记一笔：默认自己、默认 30 分钟，支持备注并同步到回望', (tester) async {
    final h = await pumpApp(tester);

    expect(find.text('先己'), findsOneWidget);
    expect(find.text('今天 · 给自己的时间'), findsOneWidget);
    expect(find.text('今天还没有记录'), findsOneWidget);

    await tester.tap(find.byKey(const Key('add_entry_fab')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('save_entry_button')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('note_field')), '读书');
    await tester.tap(find.byKey(const Key('save_entry_button')));
    await tester.pumpAndSettle();

    expect(h.controller.entries, hasLength(1));
    expect(h.controller.entries.single.category, TimeCategory.self);
    expect(h.controller.entries.single.minutes, 30);
    expect(h.controller.entries.single.note, '读书');
    expect(find.text('读书'), findsOneWidget);
    expect(find.text('已记下 30 分钟 · 自己'), findsOneWidget);

    await tester.tap(find.byKey(const Key('add_entry_fab')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('category_work')));
    await tester.tap(find.byKey(const Key('preset_45')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('save_entry_button')));
    await tester.pumpAndSettle();

    expect(h.controller.todaySummary.of(TimeCategory.work), 45);
    expect(find.text('已记下 45 分钟 · 工作'), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav_review')));
    await tester.pumpAndSettle();
    expect(find.text('看看时间把你带去了哪里'), findsOneWidget);
    expect(find.text('这一周，你把自己放在了第 2 位'), findsOneWidget);
    expect(find.text('距离第 1 位的「工作」还差 15 分钟。'), findsOneWidget);
  });

  testWidgets('自定义分钟数会校验范围', (tester) async {
    final h = await pumpApp(tester);
    await tester.tap(find.byKey(const Key('add_entry_fab')));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.byKey(const Key('custom_minutes_field')), '999');
    await tester.tap(find.byKey(const Key('save_entry_button')));
    await tester.pumpAndSettle();
    expect(find.text('请输入 1–720 之间的分钟数'), findsOneWidget);
    expect(h.controller.entries, isEmpty);

    await tester.enterText(find.byKey(const Key('custom_minutes_field')), '72');
    await tester.tap(find.byKey(const Key('save_entry_button')));
    await tester.pumpAndSettle();
    expect(h.controller.entries.single.minutes, 72);
  });

  testWidgets('编辑记录、删除记录并撤销', (tester) async {
    final h = await pumpApp(tester);
    final entry = h.controller.addEntry(
      category: TimeCategory.self,
      minutes: 20,
      note: '跑步',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key('entry_${entry.id}')));
    await tester.pumpAndSettle();
    expect(find.text('编辑记录'), findsOneWidget);

    await tester.tap(find.byKey(const Key('preset_60')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('save_entry_button')));
    await tester.pumpAndSettle();
    expect(h.controller.entries.single.minutes, 60);
    expect(find.text('已更新记录'), findsOneWidget);

    await tester.tap(find.byKey(Key('entry_${entry.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete_entry_button')));
    await tester.pumpAndSettle();
    expect(find.text('删除这条记录？'), findsOneWidget);

    await tester.tap(find.text('删除'));
    await tester.pumpAndSettle();
    expect(h.controller.entries, isEmpty);
    expect(find.text('已删除这条记录'), findsOneWidget);

    await tester.tap(find.text('撤销'));
    await tester.pumpAndSettle();
    expect(h.controller.entries.single.id, entry.id);
  });

  testWidgets('计时开始、累计与停止入账', (tester) async {
    var clock = DateTime(2026, 12, 16, 14, 30);
    final h = await pumpApp(tester, clock: () => clock);

    await tester.tap(find.byKey(const Key('timer_self')));
    await tester.pump();
    expect(find.text('正在累计 · 自己'), findsOneWidget);

    clock = clock.add(const Duration(minutes: 5));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('00:05:00'), findsOneWidget);

    await tester.tap(find.byKey(const Key('timer_bar_stop')));
    await tester.pumpAndSettle();

    expect(h.controller.entries.single.minutes, 5);
    expect(h.controller.entries.single.category, TimeCategory.self);
    expect(find.text('已记下 5 分钟 · 自己'), findsOneWidget);
    expect(find.text('正在累计 · 自己'), findsNothing);
  });

  testWidgets('设置：调整目标、开启与关闭提醒、返回首页', (tester) async {
    final h = await pumpApp(tester);
    await tester.tap(find.byKey(const Key('settings_button')));
    await tester.pumpAndSettle();
    expect(find.text('设置'), findsOneWidget);

    await tester.tap(find.byKey(const Key('goal_45')));
    await tester.pumpAndSettle();
    expect(h.controller.goalMinutes, 45);

    await tester.tap(find.byKey(const Key('reminder_switch')));
    await tester.pumpAndSettle();
    expect(h.controller.settings.reminderEnabled, isTrue);
    expect(h.reminders.requestCount, 1);
    expect(h.reminders.scheduledHour, 21);
    expect(h.reminders.scheduledMinute, 0);
    expect(find.byKey(const Key('reminder_time_button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('reminder_switch')));
    await tester.pumpAndSettle();
    expect(h.controller.settings.reminderEnabled, isFalse);
    expect(h.reminders.cancelled, isTrue);
    expect(find.byKey(const Key('reminder_time_button')), findsNothing);

    await tester.tap(find.byKey(const Key('settings_back')));
    await tester.pumpAndSettle();
    expect(find.text('小目标 45 分钟'), findsOneWidget);
  });

  testWidgets('没有通知权限时提醒保持关闭并给出提示', (tester) async {
    final fake = FakeReminderScheduler()..permissionGranted = false;
    final h = await pumpApp(tester, reminders: fake);
    await tester.tap(find.byKey(const Key('settings_button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('reminder_switch')));
    await tester.pumpAndSettle();
    expect(h.controller.settings.reminderEnabled, isFalse);
    expect(fake.scheduledHour, isNull);
    expect(find.textContaining('没有通知权限'), findsOneWidget);
  });

  testWidgets('清空全部记录需要确认', (tester) async {
    final h = await pumpApp(tester);
    h.controller.addEntry(category: TimeCategory.self, minutes: 30);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('settings_button')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('clear_data_button')));
    await tester.tap(find.byKey(const Key('clear_data_button')));
    await tester.pumpAndSettle();
    expect(find.text('清空全部记录？'), findsOneWidget);

    await tester.tap(find.text('清空'));
    await tester.pumpAndSettle();
    expect(h.controller.entries, isEmpty);
    expect(find.text('已清空全部记录'), findsOneWidget);
  });

  testWidgets('跨天后刷新，首页切换到新的一天', (tester) async {
    var clock = DateTime(2026, 12, 16, 23, 50);
    final h = await pumpApp(tester, clock: () => clock);
    h.controller.addEntry(category: TimeCategory.self, minutes: 30);
    await tester.pumpAndSettle();
    expect(find.text('12月16日 · 周三'), findsOneWidget);

    clock = DateTime(2026, 12, 17, 0, 5);
    h.controller.refresh();
    await tester.pumpAndSettle();
    expect(find.text('12月17日 · 周四'), findsOneWidget);
    expect(find.text('今天还没有记录'), findsOneWidget);
  });

  testWidgets('分配条与周图表的有色段都有可见尺寸', (tester) async {
    final h = await pumpApp(tester);
    h.controller.addEntry(
      category: TimeCategory.self,
      minutes: 30,
      endedAt: DateTime(2026, 12, 16, 9),
    );
    h.controller.addEntry(
      category: TimeCategory.work,
      minutes: 60,
      endedAt: DateTime(2026, 12, 16, 10),
    );
    await tester.pumpAndSettle();

    final segments = find.descendant(
      of: find.byType(AllocationBar),
      matching: find.byType(ColoredBox),
    );
    // 第 1 个是轨道底色，后两个是「自己」与「工作」的色段。
    expect(segments, findsNWidgets(3));
    for (var i = 1; i < 3; i++) {
      final size = tester.getSize(segments.at(i));
      expect(size.width, greaterThan(0));
      expect(size.height, greaterThan(0));
    }

    await tester.tap(find.byKey(const Key('nav_review')));
    await tester.pumpAndSettle();
    final barBoxes = find.descendant(
      of: find.byKey(const Key('day_bar_2')),
      matching: find.byType(ColoredBox),
    );
    expect(barBoxes, findsNWidgets(2));
    for (var i = 0; i < 2; i++) {
      final size = tester.getSize(barBoxes.at(i));
      expect(size.width, greaterThan(0));
      expect(size.height, greaterThan(0));
    }
  });

  testWidgets('360×800 窄屏下首页、记一笔、回望、设置均不溢出', (tester) async {
    final h = await pumpApp(tester, size: const Size(360, 800));
    h.controller.addEntry(
      category: TimeCategory.self,
      minutes: 90,
      note: '一段比较长的备注用来确认不会把卡片撑破',
    );
    h.controller.addEntry(
      category: TimeCategory.work,
      minutes: 180,
      note: '写周报',
    );
    h.controller.addEntry(
      category: TimeCategory.other,
      minutes: 45,
      note: '整理房间',
    );
    await tester.pumpAndSettle();
    expect(find.text('一段比较长的备注用来确认不会把卡片撑破'), findsOneWidget);

    await tester.tap(find.byKey(const Key('add_entry_fab')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('save_entry_button')), findsOneWidget);
    await tester.tapAt(const Offset(10, 40));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('nav_review')));
    await tester.pumpAndSettle();
    expect(find.text('这一周，你把自己放在了第 2 位'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('分类汇总'), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav_today')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings_button')));
    await tester.pumpAndSettle();
    expect(find.text('每日提醒'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('关于先己'), findsNothing);
    expect(find.text('先己'), findsWidgets);
  });

  testWidgets('回望：周洞察、点选某天、切换上一周', (tester) async {
    final clock = DateTime(2026, 12, 16, 20); // 周三
    final h = await pumpApp(tester, clock: () => clock);
    h.controller.addEntry(
      category: TimeCategory.self,
      minutes: 60,
      endedAt: DateTime(2026, 12, 14, 9), // 周一
    );
    h.controller.addEntry(
      category: TimeCategory.work,
      minutes: 120,
      endedAt: DateTime(2026, 12, 15, 9), // 周二
    );
    h.controller.addEntry(
      category: TimeCategory.self,
      minutes: 30,
      endedAt: DateTime(2026, 12, 16, 9), // 周三（今天）
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('nav_review')));
    await tester.pumpAndSettle();
    expect(find.text('这一周，你把自己放在了第 2 位'), findsOneWidget);
    expect(find.text('今天 · 自己 30 分钟'), findsOneWidget);

    await tester.tap(find.byKey(const Key('day_bar_1')));
    await tester.pumpAndSettle();
    expect(find.text('周二 · 工作 2 小时'), findsOneWidget);

    await tester.tap(find.byKey(const Key('prev_week')));
    await tester.pumpAndSettle();
    expect(find.text('这一周，还没有记录'), findsOneWidget);

    await tester.tap(find.byKey(const Key('next_week')));
    await tester.pumpAndSettle();
    expect(find.text('本周'), findsOneWidget);
  });
}
