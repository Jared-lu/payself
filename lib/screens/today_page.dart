import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_scope.dart';
import '../data/app_controller.dart';
import '../domain/formatters.dart';
import '../domain/stats.dart';
import '../domain/time_category.dart';
import '../domain/time_entry.dart';
import '../theme/app_theme.dart';
import '../widgets/add_entry_sheet.dart';
import '../widgets/allocation_bar.dart';
import '../widgets/big_duration.dart';
import '../widgets/entry_card.dart';
import '../widgets/timer_bar.dart';
import 'settings_page.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context).controller;
    final now = controller.now();
    final summary = controller.todaySummary;
    final entries = controller.todayEntries;
    final activeTimer = controller.activeTimer;

    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 140),
            children: [
              _TodayHeader(now: now),
              const SizedBox(height: 16),
              if (activeTimer != null) ...[
                TimerBar(
                  timer: activeTimer,
                  elapsed: controller.timerElapsed,
                  onStop: () => _stopTimer(context, controller),
                ),
                const SizedBox(height: 12),
              ],
              _SelfHero(summary: summary, goalMinutes: controller.goalMinutes),
              const SizedBox(height: 16),
              _AllocationCard(
                summary: summary,
                controller: controller,
                onTimerTap: (category) =>
                    _toggleTimer(context, controller, category),
              ),
              const SizedBox(height: 24),
              _RecordsSection(entries: entries),
            ],
          ),
        ),
      ),
    );
  }
}

void _stopTimer(BuildContext context, AppController controller) {
  final entry = controller.stopTimer();
  if (entry == null) return;
  HapticFeedback.lightImpact();
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        '已记下 ${formatMinutes(entry.minutes)} · ${entry.category.label}',
      ),
      duration: const Duration(seconds: 3),
      action: SnackBarAction(
        label: '撤销',
        onPressed: () => controller.deleteEntry(entry.id),
      ),
    ),
  );
}

void _toggleTimer(
  BuildContext context,
  AppController controller,
  TimeCategory category,
) {
  HapticFeedback.selectionClick();
  if (controller.isTimerRunning(category)) {
    _stopTimer(context, controller);
    return;
  }
  final previous = controller.startTimer(category);
  if (previous != null) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          '已先记下 ${formatMinutes(previous.minutes)} · ${previous.category.label}',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

class _TodayHeader extends StatelessWidget {
  const _TodayHeader({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    '先己',
                    style: AppText.serif(
                      size: 27,
                      weight: FontWeight.w700,
                      letterSpacing: 1.5,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.only(top: 3),
                    decoration: const BoxDecoration(
                      color: AppColors.selfColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                formatDateHeader(now),
                style: AppText.sans(
                  size: 13,
                  weight: FontWeight.w500,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ),
        Semantics(
          button: true,
          label: '设置',
          container: true,
          excludeSemantics: true,
          child: Tooltip(
            message: '设置',
            excludeFromSemantics: true,
            child: Material(
              color: AppColors.surface,
              shape: const CircleBorder(
                side: BorderSide(color: AppColors.line),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: const Key('settings_button'),
                customBorder: const CircleBorder(),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SettingsPage(),
                    ),
                  );
                },
                child: const SizedBox(
                  width: 42,
                  height: 42,
                  child: Icon(
                    Icons.settings_outlined,
                    size: 19,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SelfHero extends StatelessWidget {
  const _SelfHero({required this.summary, required this.goalMinutes});

  final DayTotals summary;
  final int goalMinutes;

  @override
  Widget build(BuildContext context) {
    final selfMinutes = summary.of(TimeCategory.self);
    final done = selfMinutes >= goalMinutes;
    final remaining = (goalMinutes - selfMinutes).clamp(0, goalMinutes);
    final progress = (selfMinutes / goalMinutes).clamp(0.0, 1.0);

    final String caption;
    if (selfMinutes == 0) {
      caption = '今天还没留时间给自己，从 15 分钟开始就好。';
    } else if (!done) {
      caption = '再留 ${formatMinutes(remaining)}，就达成今天的小目标。';
    } else {
      caption = '今天的小目标已达成，你把自己排在了前面。';
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFEFEBE1)),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withOpacity(0.05),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.selfSoft,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.selfColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '今天 · 给自己的时间',
                      style: AppText.sans(
                        size: 12,
                        weight: FontWeight.w600,
                        color: AppColors.selfColor,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (done)
                Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: AppColors.selfColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 17,
                    color: Colors.white,
                  ),
                )
              else
                Text(
                  '小目标 ${formatGoal(goalMinutes)}',
                  style: AppText.sans(
                    size: 12,
                    weight: FontWeight.w500,
                    color: AppColors.muted,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          BigDuration(minutes: selfMinutes),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: SizedBox(
              height: 8,
              child: Stack(
                children: [
                  const ColoredBox(
                    color: AppColors.track,
                    child: SizedBox.expand(),
                  ),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: progress),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      return FractionallySizedBox(
                        widthFactor: value,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.selfColor,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            caption,
            style: AppText.sans(
              size: 13,
              weight: done ? FontWeight.w500 : FontWeight.w400,
              color: done ? AppColors.selfColor : AppColors.muted,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _AllocationCard extends StatelessWidget {
  const _AllocationCard({
    required this.summary,
    required this.controller,
    required this.onTimerTap,
  });

  final DayTotals summary;
  final AppController controller;
  final ValueChanged<TimeCategory> onTimerTap;

  @override
  Widget build(BuildContext context) {
    final total = summary.total;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 12, 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                Text(
                  '今天的时间去向',
                  style: AppText.sans(size: 15, weight: FontWeight.w700),
                ),
                const Spacer(),
                Text(
                  total == 0 ? '还没有记录' : '共 ${formatMinutes(total)}',
                  style: AppText.sans(size: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: AllocationBar(minutes: summary.minutes),
          ),
          const SizedBox(height: 10),
          for (final category in TimeCategory.values)
            _CategoryRow(
              category: category,
              minutes: summary.of(category),
              total: total,
              running: controller.isTimerRunning(category),
              onTapRow: () => showAddEntrySheet(
                context,
                initialCategory: category,
              ),
              onTapTimer: () => onTimerTap(category),
            ),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.minutes,
    required this.total,
    required this.running,
    required this.onTapRow,
    required this.onTapTimer,
  });

  final TimeCategory category;
  final int minutes;
  final int total;
  final bool running;
  final VoidCallback onTapRow;
  final VoidCallback onTapTimer;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTapRow,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: category.softColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(category.icon, size: 19, color: category.color),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.label,
                      style: AppText.sans(size: 15, weight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      category.hint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.sans(size: 11, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatMinutes(minutes),
                    style: AppText.sans(
                      size: 14,
                      weight: FontWeight.w600,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    total == 0 ? '—' : '${percentOf(minutes, total)}%',
                    style: AppText.sans(
                      size: 11,
                      color: AppColors.muted,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                container: true,
                excludeSemantics: true,
                label:
                    running ? '停止${category.label}计时' : '开始${category.label}计时',
                child: Tooltip(
                  message: running ? '停止计时' : '开始计时',
                  excludeFromSemantics: true,
                  child: GestureDetector(
                    key: Key('timer_${category.name}'),
                    behavior: HitTestBehavior.opaque,
                    onTap: onTapTimer,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: running ? category.color : category.softColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        running ? Icons.stop_rounded : Icons.play_arrow_rounded,
                        size: 20,
                        color: running ? Colors.white : category.color,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecordsSection extends StatelessWidget {
  const _RecordsSection({required this.entries});

  final List<TimeEntry> entries;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '今日记录',
              style: AppText.sans(size: 17, weight: FontWeight.w700),
            ),
            const Spacer(),
            if (entries.isNotEmpty)
              Text(
                '${entries.length} 笔',
                style: AppText.sans(size: 12, color: AppColors.muted),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (entries.isEmpty)
          const _EmptyRecords()
        else
          for (var i = 0; i < entries.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            EntryCard(
              entry: entries[i],
              onTap: () => showAddEntrySheet(context, entry: entries[i]),
            ),
          ],
      ],
    );
  }
}

class _EmptyRecords extends StatelessWidget {
  const _EmptyRecords();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: AppColors.selfSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.spa_rounded,
              size: 20,
              color: AppColors.selfColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '今天还没有记录',
                  style: AppText.sans(size: 14, weight: FontWeight.w600),
                ),
                const SizedBox(height: 3),
                Text(
                  '点下方「记一笔」快速记录，或点分类右侧的 ▶ 开始计时。',
                  style: AppText.sans(
                    size: 12,
                    color: AppColors.muted,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
