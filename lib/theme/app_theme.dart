import 'package:flutter/material.dart';

import '../domain/time_category.dart';

class AppColors {
  AppColors._();

  static const Color bg = Color(0xFFF6F4EE);
  static const Color surface = Color(0xFFFFFEFA);
  static const Color ink = Color(0xFF1E2A24);
  static const Color muted = Color(0xFF7C857F);
  static const Color line = Color(0xFFE9E5DB);
  static const Color track = Color(0xFFEDEAE1);

  // 界面文字/控件用色（与白色、浅底对比度均达标）
  static const Color selfColor = Color(0xFF117A5C);
  static const Color selfSoft = Color(0xFFE3F1EC);
  static const Color work = Color(0xFFB35A2E);
  static const Color workSoft = Color(0xFFF7E9E1);
  static const Color other = Color(0xFF466BB5);
  static const Color otherSoft = Color(0xFFE9EEF9);

  // 图表标记用色：已通过色盲区分度与对比度校验（浅底 #FFFEFA）。
  static const Color chartSelf = Color(0xFF117A5C);
  static const Color chartWork = Color(0xFFD97A4A);
  static const Color chartOther = Color(0xFF527AC8);

  static const Color gold = Color(0xFFC59A4B);
  static const Color cream = Color(0xFFF7F2E7);
}

extension TimeCategoryStyle on TimeCategory {
  Color get color {
    switch (this) {
      case TimeCategory.self:
        return AppColors.selfColor;
      case TimeCategory.work:
        return AppColors.work;
      case TimeCategory.other:
        return AppColors.other;
    }
  }

  Color get softColor {
    switch (this) {
      case TimeCategory.self:
        return AppColors.selfSoft;
      case TimeCategory.work:
        return AppColors.workSoft;
      case TimeCategory.other:
        return AppColors.otherSoft;
    }
  }

  Color get chartColor {
    switch (this) {
      case TimeCategory.self:
        return AppColors.chartSelf;
      case TimeCategory.work:
        return AppColors.chartWork;
      case TimeCategory.other:
        return AppColors.chartOther;
    }
  }

  IconData get icon {
    switch (this) {
      case TimeCategory.self:
        return Icons.spa_rounded;
      case TimeCategory.work:
        return Icons.work_outline_rounded;
      case TimeCategory.other:
        return Icons.more_horiz_rounded;
    }
  }
}

class AppText {
  AppText._();

  static const String sansFamily = 'NotoSansSC';
  static const String serifFamily = 'NotoSerifSC';

  /// 子集字体只包含界面用字；用户输入的内容由系统字体兜底。
  static const List<String> fallback = [
    'Noto Sans SC',
    'Noto Serif SC',
    'PingFang SC',
    'Microsoft YaHei',
    'sans-serif',
  ];

  static TextStyle serif({
    double size = 24,
    FontWeight weight = FontWeight.w700,
    Color color = AppColors.ink,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: serifFamily,
      fontFamilyFallback: fallback,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle sans({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.ink,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: sansFamily,
      fontFamilyFallback: fallback,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: AppText.sansFamily,
    fontFamilyFallback: AppText.fallback,
  );

  final colorScheme = ColorScheme.fromSeed(
    seedColor: AppColors.selfColor,
    brightness: Brightness.light,
  ).copyWith(
    primary: AppColors.selfColor,
    onPrimary: Colors.white,
    secondary: AppColors.work,
    onSecondary: Colors.white,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
    error: AppColors.work,
    outline: AppColors.line,
    outlineVariant: AppColors.line,
    surfaceContainerHighest: AppColors.bg,
  );

  final textTheme = base.textTheme
      .apply(
        bodyColor: AppColors.ink,
        displayColor: AppColors.ink,
        fontFamily: AppText.sansFamily,
        fontFamilyFallback: AppText.fallback,
      )
      .copyWith(
        bodyLarge: AppText.sans(size: 15, height: 1.5),
        bodyMedium: AppText.sans(size: 14, height: 1.5),
        bodySmall: AppText.sans(size: 12, color: AppColors.muted, height: 1.45),
        labelLarge: AppText.sans(size: 14, weight: FontWeight.w600),
      );

  return base.copyWith(
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AppColors.bg,
    textTheme: textTheme,
    splashFactory: InkRipple.splashFactory,
    splashColor: AppColors.ink.withOpacity(0.04),
    highlightColor: Colors.transparent,
    dividerTheme: const DividerThemeData(
      color: AppColors.line,
      thickness: 1,
      space: 1,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      elevation: 0,
      insetPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentTextStyle: AppText.sans(
        size: 13,
        weight: FontWeight.w500,
        color: Colors.white,
      ),
      actionTextColor: const Color(0xFFF1D39B),
    ),
    dialogTheme: DialogTheme(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titleTextStyle: AppText.sans(
        size: 17,
        weight: FontWeight.w700,
        color: AppColors.ink,
      ),
      contentTextStyle: AppText.sans(
        size: 14,
        color: AppColors.muted,
        height: 1.5,
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.transparent,
      modalBackgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      dialBackgroundColor: AppColors.bg,
      hourMinuteColor: AppColors.selfSoft,
      hourMinuteTextColor: AppColors.ink,
      dayPeriodColor: AppColors.selfSoft,
      dayPeriodTextColor: AppColors.ink,
      helpTextStyle: AppText.sans(size: 12, color: AppColors.muted),
      cancelButtonStyle: TextButton.styleFrom(foregroundColor: AppColors.muted),
      confirmButtonStyle:
          TextButton.styleFrom(foregroundColor: AppColors.selfColor),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return Colors.white;
        return Colors.white;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.selfColor;
        return const Color(0xFFD9D5CB);
      }),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: AppColors.selfColor,
      selectionColor: AppColors.selfColor.withOpacity(0.18),
      selectionHandleColor: AppColors.selfColor,
    ),
  );
}
