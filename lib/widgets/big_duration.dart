import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// 大号时长展示：数字用衬线字体，单位小一号。
class BigDuration extends StatelessWidget {
  const BigDuration({
    super.key,
    required this.minutes,
    this.fontSize = 58,
    this.numberColor,
    this.unitColor,
    this.textAlign = TextAlign.start,
  });

  final int minutes;
  final double fontSize;
  final Color? numberColor;
  final Color? unitColor;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final zero = minutes <= 0;
    final numberStyle = AppText.serif(
      size: fontSize,
      weight: FontWeight.w600,
      color: numberColor ??
          (zero ? AppColors.ink.withOpacity(0.25) : AppColors.selfColor),
      height: 1.0,
      letterSpacing: -0.5,
    );
    final unitStyle = AppText.sans(
      size: (fontSize * 0.27).clamp(13.0, 17.0),
      weight: FontWeight.w500,
      color: unitColor ?? AppColors.muted,
      height: 1.0,
    );

    final spans = <InlineSpan>[];
    if (zero) {
      spans.add(TextSpan(text: '0', style: numberStyle));
      spans.add(TextSpan(text: ' 分钟', style: unitStyle));
    } else {
      final hours = minutes ~/ 60;
      final rest = minutes % 60;
      if (hours > 0) {
        spans.add(TextSpan(text: '$hours', style: numberStyle));
        spans.add(TextSpan(text: ' 小时', style: unitStyle));
        if (rest > 0) {
          spans.add(const TextSpan(text: ' '));
          spans.add(TextSpan(text: '$rest', style: numberStyle));
          spans.add(TextSpan(text: ' 分钟', style: unitStyle));
        }
      } else {
        spans.add(TextSpan(text: '$rest', style: numberStyle));
        spans.add(TextSpan(text: ' 分钟', style: unitStyle));
      }
    }

    return Text.rich(
      TextSpan(children: spans),
      textAlign: textAlign,
      maxLines: 1,
      softWrap: false,
    );
  }
}
