import 'dart:async';

import 'package:flutter/material.dart';

import '../data/models.dart';
import '../domain/formatters.dart';
import '../domain/time_category.dart';
import '../theme/app_theme.dart';

/// 首页上的实时计时条。独立按秒刷新，避免整页重绘。
class TimerBar extends StatefulWidget {
  const TimerBar({
    super.key,
    required this.timer,
    required this.elapsed,
    required this.onStop,
  });

  final ActiveTimer timer;
  final Duration Function() elapsed;
  final VoidCallback onStop;

  @override
  State<TimerBar> createState() => _TimerBarState();
}

class _TimerBarState extends State<TimerBar> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final category = widget.timer.category;
    final elapsed = widget.elapsed();
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      decoration: BoxDecoration(
        color: category.color,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: category.color.withOpacity(0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              shape: BoxShape.circle,
            ),
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '正在累计 · ${category.label}',
                  style: AppText.sans(
                    size: 12,
                    weight: FontWeight.w500,
                    color: Colors.white.withOpacity(0.78),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  formatTimer(elapsed),
                  style: AppText.sans(
                    size: 20,
                    weight: FontWeight.w600,
                    color: Colors.white,
                    height: 1.2,
                    letterSpacing: 1.2,
                  ).copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          Semantics(
            button: true,
            label: '停止计时',
            container: true,
            excludeSemantics: true,
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(99),
              child: InkWell(
                key: const Key('timer_bar_stop'),
                borderRadius: BorderRadius.circular(99),
                onTap: widget.onStop,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.stop_rounded, size: 16, color: category.color),
                      const SizedBox(width: 4),
                      Text(
                        '停止',
                        style: AppText.sans(
                          size: 13,
                          weight: FontWeight.w700,
                          color: category.color,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
