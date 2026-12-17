import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/time_entry.dart';
import 'models.dart';

/// 基于 SharedPreferences 的本地存储。全部数据以 JSON 存在设备本地。
class LocalStore {
  LocalStore(this._prefs);

  final SharedPreferences _prefs;

  static const String entriesKey = 'xianji.entries.v1';
  static const String settingsKey = 'xianji.settings.v1';
  static const String timerKey = 'xianji.timer.v1';

  List<TimeEntry> loadEntries() {
    final raw = _prefs.getString(entriesKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final entries = <TimeEntry>[];
      for (final item in decoded) {
        final entry = TimeEntry.tryFromJson(item);
        if (entry != null) entries.add(entry);
      }
      return entries;
    } catch (_) {
      return [];
    }
  }

  Future<void> saveEntries(List<TimeEntry> entries) {
    return _prefs.setString(
      entriesKey,
      jsonEncode(entries.map((e) => e.toJson()).toList()),
    );
  }

  AppSettings loadSettings() {
    final raw = _prefs.getString(settingsKey);
    if (raw == null || raw.isEmpty) return const AppSettings();
    try {
      return AppSettings.fromJson(jsonDecode(raw));
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) {
    return _prefs.setString(settingsKey, jsonEncode(settings.toJson()));
  }

  ActiveTimer? loadTimer() {
    final raw = _prefs.getString(timerKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return ActiveTimer.tryFromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  Future<void> saveTimer(ActiveTimer? timer) {
    if (timer == null) return _prefs.remove(timerKey);
    return _prefs.setString(timerKey, jsonEncode(timer.toJson()));
  }
}
