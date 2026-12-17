import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_scope.dart';
import '../domain/formatters.dart';
import '../domain/stats.dart';
import '../domain/time_category.dart';
import '../theme/app_theme.dart';
import '../widgets/big_duration.dart';

class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key});

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  int _weekOffset = 0;
  int? _selectedDayIndex;

  void _changeWeek(int delta) {
    HapticFeedback.selectionClick();
    setState(() {
      _weekOffset += delta;
      if (_weekOffset > 0) _weekOffset = 0;
      _selectedDayIndex = null;
    });
  }

  void _selectDay(int index) {
    HapticFeedback.selectionClick();
    setState(() => _selectedDayIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context).controller;
    final now = controller.now();
    final thisWeekStart = startOfWeek(now);
    final weekStart = addDays(thisWeekStart, 7 * _weekOffset);
    final stats = controller.weekStats(weekStart);
    final insight = buildWeekInsight(stats);
    final todayIndex = _weekOffset == 0 ? now.weekday - 1 : null;

    final defaultIndex = todayIndex ?? _busiestDayIndex(stats.days);
    final selectedIndex =
        (_selectedDayIndex ?? defaultIndex).clamp(0, stats.days.length - 1);

    final selfRatio = stats.total == 0
        ? null
        : '${(stats.ratioOf(TimeCategory.self) * 100).round()}%';

    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 140),
            children: [
              Text(
                '回望',
                style: AppText.serif(
                  size: 27,
                  weight: FontWeight.w700,
                  letterSpacing: 1.2,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '看看时间把你带去了哪里',
                style: AppText.sans(
                  size: 13,
                  weight: FontWeight.w500,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 18),
              _WeekSwitcher(
                weekStart: weekStart,
                isCurrentWeek: _weekOffset == 0,
                onPrevious: () => _changeWeek(-1),
                onNext: _weekOffset == 0 ? null : () => _changeWeek(1),
              ),
              const SizedBox(height: 16),
              _WeekSummaryCard(
                stats: stats,
                insight: insight,
                selfRatio: selfRatio,
              ),
              const SizedBox(height: 16),
              _WeekChartCard(
                stats: stats,
                todayIndex: todayIndex,
                selectedIndex: selectedIndex,
                onSelectDay: _selectDay,
              ),
              const SizedBox(height: 16),
              _CategoryBreakdownCard(stats: stats),
              const SizedBox(height: 22),
              Center(
                child: Text(
                  '先支付给自己，再支付给世界。',
                  style: AppText.sans(
                    size: 12,
                    color: AppColors.muted,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _busiestDayIndex(List<DayTotals> days) {
    var best = 0;
    for (var i = 1; i < days.length; i++) {
      if (days[i].total > days[best].total) best = i;
    }
    return best;
  }
}

class _WeekSwitcher extends StatelessWidget {
  const _WeekSwitcher({
    required this.weekStart,
    required this.isCurrentWeek,
    required this.onPrevious,
    required this.onNext,
  });

  final DateTime weekStart;
  final bool isCurrentWeek;
  final VoidCallback onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ArrowButton(
          key: const Key('prev_week'),
          icon: Icons.chevron_left_rounded,
          tooltip: '上一周',
          onTap: onPrevious,
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                isCurrentWeek ? '本周' : '这一周',
                style: AppText.sans(size: 15, weight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                formatWeekRange(weekStart),
                style: AppText.sans(
                  size: 12,
                  weight: FontWeight.w500,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ),
        _ArrowButton(
          key: const Key('next_week'),
          icon: Icons.chevron_right_rounded,
          tooltip: '下一周',
          onTap: onNext,
        ),
      ],
    );
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: tooltip,
      container: true,
      excludeSemantics: true,
      child: Tooltip(
        message: tooltip,
        excludeFromSemantics: true,
        child: Material(
          color: AppColors.surface,
          shape: const CircleBorder(side: BorderSide(color: AppColors.line)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 40,
              height: 40,
              child: Icon(
                icon,
                size: 22,
                color: enabled
                    ? AppColors.ink.withOpacity(0.78)
                    : AppColors.muted.withOpacity(0.35),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.14),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: AppText.sans(
          size: 12,
          weight: FontWeight.w500,
          color: Colors.white.withOpacity(0.92),
        ),
      ),
    );
  }
}

class _WeekSummaryCard extends StatelessWidget {
  const _WeekSummaryCard({
    required this.stats,
    required this.insight,
    required this.selfRatio,
  });

  final WeekStats stats;
  final WeekInsight insight;
  final String? selfRatio;

  @override
  Widget build(BuildContext context) {
    final hasRecords = stats.total > 0;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.selfColor,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.selfColor.withOpacity(0.22),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -46,
            top: -52,
            child: IgnorePointer(
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.06),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '这一周给自己的时间',
                  style: AppText.sans(
                    size: 13,
                    weight: FontWeight.w500,
                    color: Colors.white.withOpacity(0.78),
                  ),
                ),
                const SizedBox(height: 14),
                BigDuration(
                  minutes: stats.of(TimeCategory.self),
                  fontSize: 46,
                  numberColor: AppColors.cream,
                  unitColor: Colors.white.withOpacity(0.72),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (hasRecords) _StatPill('占全部记录 ${selfRatio ?? '0%'}'),
                    if (hasRecords)
                      _StatPill('达标 ${stats.goalDays} / ${stats.trackedDays} 天')
                    else
                      const _StatPill('还没有记录'),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  height: 1,
                  color: Colors.white.withOpacity(0.14),
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.eco_rounded,
                        size: 17,
                        color: Colors.white.withOpacity(0.85),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            insight.title,
                            style: AppText.sans(
                              size: 15,
                              weight: FontWeight.w700,
                              color: AppColors.cream,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            insight.detail,
                            style: AppText.sans(
                              size: 12.5,
                              color: Colors.white.withOpacity(0.76),
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekChartCard extends StatelessWidget {
  const _WeekChartCard({
    required this.stats,
    required this.todayIndex,
    required this.selectedIndex,
    required this.onSelectDay,
  });

  final WeekStats stats;
  final int? todayIndex;
  final int selectedIndex;
  final ValueChanged<int> onSelectDay;

  static const double _maxBarHeight = 124;

  @override
  Widget build(BuildContext context) {
    var maxTotal = 60;
    for (final day in stats.days) {
      if (day.total > maxTotal) maxTotal = day.total;
    }

    final selectedDay = stats.days[selectedIndex];
    final dayLabel = todayIndex == selectedIndex
        ? '今天'
        : '周${weekdayLabel(selectedDay.day)}';
    final String summaryText;
    if (selectedDay.total == 0) {
      summaryText = '$dayLabel · 这一天还没有记录';
    } else {
      final parts = <String>[
        for (final category in TimeCategory.values)
          if (selectedDay.of(category) > 0)
            '${category.label} ${formatMinutes(selectedDay.of(category))}',
      ];
      summaryText = '$dayLabel · ${parts.join(' · ')}';
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Row(
              children: [
                Text(
                  '每日分配',
                  style: AppText.sans(size: 15, weight: FontWeight.w700),
                ),
                const Spacer(),
                for (var i = 0; i < TimeCategory.values.length; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  _LegendItem(category: TimeCategory.values[i]),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 166,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < stats.days.length; i++)
                  Expanded(
                    child: _DayBar(
                      key: Key('day_bar_$i'),
                      day: stats.days[i],
                      maxTotal: maxTotal,
                      maxBarHeight: _maxBarHeight,
                      selected: i == selectedIndex,
                      isToday: todayIndex == i,
                      onTap: () => onSelectDay(i),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.bg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              summaryText,
              style: AppText.sans(
                size: 12,
                weight: FontWeight.w500,
                color: AppColors.ink,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.category});

  final TimeCategory category;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: category.chartColor,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          category.label,
          style: AppText.sans(
            size: 11,
            weight: FontWeight.w500,
            color: AppColors.muted,
          ),
        ),
      ],
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({
    super.key,
    required this.day,
    required this.maxTotal,
    required this.maxBarHeight,
    required this.selected,
    required this.isToday,
    required this.onTap,
  });

  final DayTotals day;
  final int maxTotal;
  final double maxBarHeight;
  final bool selected;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final total = day.total;
    final barHeight = total == 0
        ? 4.0
        : (total / maxTotal * maxBarHeight).clamp(8.0, maxBarHeight);

    // 自上而下：其他、工作、自己——把自己稳稳放在底部基线上。
    final stackOrder = [
      TimeCategory.other,
      TimeCategory.work,
      TimeCategory.self,
    ];
    final visible = [
      for (final category in stackOrder)
        if (day.of(category) > 0) category,
    ];

    return Semantics(
      button: true,
      selected: selected,
      container: true,
      excludeSemantics: true,
      label:
          '周${weekdayLabel(day.day)}，共 ${formatMinutes(total)}，自己 ${formatMinutes(day.of(TimeCategory.self))}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            SizedBox(
              height: maxBarHeight,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: 22,
                  height: barHeight,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: total == 0 ? AppColors.track : null,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: total == 0
                      ? null
                      : Column(
                          children: [
                            for (var i = 0; i < visible.length; i++) ...[
                              if (i > 0) const SizedBox(height: 2),
                              Expanded(
                                flex: day.of(visible[i]),
                                child: SizedBox.expand(
                                  child: ColoredBox(
                                    color: visible[i].chartColor,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? AppColors.selfSoft : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Text(
                weekdayLabel(day.day),
                style: AppText.sans(
                  size: 12,
                  weight:
                      selected || isToday ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? AppColors.selfColor
                      : isToday
                          ? AppColors.ink
                          : AppColors.muted,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isToday ? AppColors.selfColor : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryBreakdownCard extends StatelessWidget {
  const _CategoryBreakdownCard({required this.stats});

  final WeekStats stats;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '分类汇总',
            style: AppText.sans(size: 15, weight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          for (final category in TimeCategory.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: category.chartColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        category.label,
                        style: AppText.sans(
                          size: 13,
                          weight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        stats.total == 0
                            ? '还没有记录'
                            : '${formatMinutes(stats.of(category))} · ${(stats.ratioOf(category) * 100).round()}%',
                        style: AppText.sans(
                          size: 12,
                          weight: FontWeight.w500,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: SizedBox(
                      height: 6,
                      child: Stack(
                        children: [
                          const ColoredBox(
                            color: AppColors.track,
                            child: SizedBox.expand(),
                          ),
                          TweenAnimationBuilder<double>(
                            tween: Tween<double>(
                              begin: 0,
                              end: stats.ratioOf(category),
                            ),
                            duration: const Duration(milliseconds: 450),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, _) {
                              return FractionallySizedBox(
                                widthFactor: value,
                                child: SizedBox.expand(
                                  child: ColoredBox(color: category.chartColor),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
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
