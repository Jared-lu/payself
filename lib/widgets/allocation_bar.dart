import 'package:flutter/material.dart';

import '../domain/time_category.dart';
import '../theme/app_theme.dart';

/// 三段式时间分配比例条。
class AllocationBar extends StatelessWidget {
  const AllocationBar({super.key, required this.minutes, this.height = 12});

  final Map<TimeCategory, int> minutes;
  final double height;

  @override
  Widget build(BuildContext context) {
    final segments = <TimeCategory>[
      for (final category in TimeCategory.values)
        if ((minutes[category] ?? 0) > 0) category,
    ];

    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Container(
          color: AppColors.track,
          child: segments.isEmpty
              ? const SizedBox.expand()
              : Row(
                  children: [
                    for (var i = 0; i < segments.length; i++) ...[
                      if (i > 0) const SizedBox(width: 3),
                      Expanded(
                        flex: minutes[segments[i]]!,
                        child: SizedBox.expand(
                          child: ColoredBox(color: segments[i].chartColor),
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}
