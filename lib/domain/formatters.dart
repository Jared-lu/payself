String formatMinutes(int minutes) {
  if (minutes <= 0) return '0 分钟';
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  if (hours == 0) return '$rest 分钟';
  if (rest == 0) return '$hours 小时';
  return '$hours 小时 $rest 分';
}

/// 用于大号数字展示的紧凑写法，例如 80 -> "1 小时 20 分钟"。
String formatMinutesLong(int minutes) {
  if (minutes <= 0) return '0 分钟';
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  if (hours == 0) return '$rest 分钟';
  if (rest == 0) return '$hours 小时';
  return '$hours 小时 $rest 分钟';
}

String formatClock(DateTime time) {
  final h = time.hour.toString().padLeft(2, '0');
  final m = time.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

String formatHourMinute(int hour, int minute) =>
    '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

String formatTimer(Duration duration) {
  final totalSeconds = duration.inSeconds < 0 ? 0 : duration.inSeconds;
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(hours)}:${two(minutes)}:${two(seconds)}';
}

const List<String> _weekdayNames = ['一', '二', '三', '四', '五', '六', '日'];

String weekdayLabel(DateTime date) => _weekdayNames[date.weekday - 1];

String formatDateHeader(DateTime date) =>
    '${date.month}月${date.day}日 · 周${weekdayLabel(date)}';

String formatMonthDay(DateTime date) => '${date.month}月${date.day}日';

String formatWeekRange(DateTime weekStart) {
  final start = DateTime(weekStart.year, weekStart.month, weekStart.day);
  final end = DateTime(start.year, start.month, start.day + 6);
  if (start.year != end.year) {
    return '${start.year}年${start.month}月${start.day}日 – ${end.year}年${end.month}月${end.day}日';
  }
  if (start.month != end.month) {
    return '${start.month}月${start.day}日 – ${end.month}月${end.day}日';
  }
  return '${start.month}月${start.day}日 – ${end.day}日';
}

/// 用于首页目标文案，例如 "1 小时"、"45 分钟"。
String formatGoal(int minutes) => formatMinutes(minutes);

int percentOf(int part, int total) {
  if (total <= 0) return 0;
  return (part * 100 / total).round();
}
