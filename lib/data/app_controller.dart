import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../domain/stats.dart';
import '../domain/time_category.dart';
import '../domain/time_entry.dart';
import 'local_store.dart';
import 'models.dart';

/// 应用状态的唯一来源：记录、设置、计时器与所有派生统计。
class AppController extends ChangeNotifier {
  AppController(this._store, {DateTime Function()? now})
      : _now = now ?? DateTime.now {
    _entries = _store.loadEntries();
    _sortEntries();
    _settings = _store.loadSettings();
    _timer = _store.loadTimer();
  }

  final LocalStore _store;
  final DateTime Function() _now;

  late List<TimeEntry> _entries;
  late AppSettings _settings;
  ActiveTimer? _timer;
  int _idCounter = 0;

  DateTime now() => _now();

  /// 跨天或从后台回到前台时，通知界面按当前时间重新计算。
  void refresh() {
    notifyListeners();
  }

  List<TimeEntry> get entries => UnmodifiableListView(_entries);

  AppSettings get settings => _settings;

  int get goalMinutes => _settings.dailyGoalMinutes;

  ActiveTimer? get activeTimer => _timer;

  bool isTimerRunning(TimeCategory category) =>
      _timer != null && _timer!.category == category;

  DayTotals get todaySummary => summarizeDay(_entries, now());

  List<TimeEntry> get todayEntries => entriesOnDay(_entries, now());

  List<TimeEntry> entriesOn(DateTime day) => entriesOnDay(_entries, day);

  WeekStats weekStats(DateTime anyDayInWeek) => summarizeWeek(
        _entries,
        anyDayInWeek,
        today: now(),
        goalMinutes: goalMinutes,
      );

  Duration timerElapsed() {
    final timer = _timer;
    if (timer == null) return Duration.zero;
    final elapsed = now().difference(timer.startedAt);
    return elapsed.isNegative ? Duration.zero : elapsed;
  }

  TimeEntry addEntry({
    required TimeCategory category,
    required int minutes,
    String note = '',
    DateTime? endedAt,
  }) {
    final timestamp = endedAt ?? now();
    final entry = TimeEntry(
      id: _newId(timestamp),
      category: category,
      minutes: minutes.clamp(1, 720),
      endedAt: timestamp,
      note: note.trim(),
    );
    insertEntry(entry);
    return entry;
  }

  void insertEntry(TimeEntry entry) {
    if (_entries.any((e) => e.id == entry.id)) return;
    _entries.add(entry);
    _sortEntries();
    _persistEntries();
    notifyListeners();
  }

  void updateEntry(TimeEntry updated) {
    final index = _entries.indexWhere((e) => e.id == updated.id);
    if (index == -1) return;
    _entries[index] = updated.copyWith(
      minutes: updated.minutes.clamp(1, 720),
      note: updated.note.trim(),
    );
    _sortEntries();
    _persistEntries();
    notifyListeners();
  }

  void deleteEntry(String id) {
    final before = _entries.length;
    _entries.removeWhere((e) => e.id == id);
    if (_entries.length == before) return;
    _persistEntries();
    notifyListeners();
  }

  /// 开始计时。若已有计时器在运行，会先把上一段记下来并返回它。
  TimeEntry? startTimer(TimeCategory category) {
    final previous = _timer == null ? null : stopTimer();
    _timer = ActiveTimer(category: category, startedAt: now());
    _persistTimer();
    notifyListeners();
    return previous;
  }

  /// 停止计时并把这段时间记入对应分类。
  TimeEntry? stopTimer() {
    final timer = _timer;
    if (timer == null) return null;
    final end = now();
    final seconds = end.difference(timer.startedAt).inSeconds;
    final minutes = seconds <= 0 ? 1 : (seconds / 60).ceil().clamp(1, 720);
    _timer = null;
    _persistTimer();
    final entry = addEntry(
      category: timer.category,
      minutes: minutes,
      endedAt: end,
    );
    return entry;
  }

  void setDailyGoal(int minutes) {
    final value = minutes.clamp(5, 720);
    if (value == _settings.dailyGoalMinutes) return;
    _settings = _settings.copyWith(dailyGoalMinutes: value);
    _persistSettings();
    notifyListeners();
  }

  void setReminderEnabled(bool enabled) {
    if (enabled == _settings.reminderEnabled) return;
    _settings = _settings.copyWith(reminderEnabled: enabled);
    _persistSettings();
    notifyListeners();
  }

  void setReminderTime(int hour, int minute) {
    final h = hour.clamp(0, 23);
    final m = minute.clamp(0, 59);
    if (h == _settings.reminderHour && m == _settings.reminderMinute) return;
    _settings = _settings.copyWith(reminderHour: h, reminderMinute: m);
    _persistSettings();
    notifyListeners();
  }

  void clearAllEntries() {
    _entries = [];
    _timer = null;
    _persistEntries();
    _persistTimer();
    notifyListeners();
  }

  String _newId(DateTime timestamp) {
    _idCounter++;
    return '${timestamp.microsecondsSinceEpoch}-$_idCounter';
  }

  void _sortEntries() {
    _entries.sort((a, b) => b.endedAt.compareTo(a.endedAt));
  }

  void _persistEntries() {
    unawaited(_store.saveEntries(List<TimeEntry>.of(_entries)));
  }

  void _persistSettings() {
    unawaited(_store.saveSettings(_settings));
  }

  void _persistTimer() {
    unawaited(_store.saveTimer(_timer));
  }
}
