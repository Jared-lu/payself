import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_scope.dart';
import '../data/app_controller.dart';
import '../data/models.dart';
import '../domain/formatters.dart';
import '../services/reminder_service.dart';
import '../theme/app_theme.dart';

const List<int> _goalOptions = [15, 30, 45, 60, 90, 120];

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final controller = scope.controller;
    final settings = controller.settings;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
              children: [
                const _SettingsHeader(),
                const SizedBox(height: 18),
                _GoalCard(
                  currentGoal: settings.dailyGoalMinutes,
                  onSelect: (minutes) {
                    HapticFeedback.selectionClick();
                    controller.setDailyGoal(minutes);
                  },
                ),
                const SizedBox(height: 14),
                _ReminderCard(
                  settings: settings,
                  controller: controller,
                  reminders: scope.reminders,
                ),
                const SizedBox(height: 14),
                _DataCard(controller: controller),
                const SizedBox(height: 14),
                const _AboutCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsHeader extends StatelessWidget {
  const _SettingsHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Semantics(
          button: true,
          label: '返回',
          container: true,
          excludeSemantics: true,
          child: Material(
            color: AppColors.surface,
            shape: const CircleBorder(side: BorderSide(color: AppColors.line)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: const Key('settings_back'),
              customBorder: const CircleBorder(),
              onTap: () => Navigator.of(context).maybePop(),
              child: const SizedBox(
                width: 40,
                height: 40,
                child: Icon(Icons.arrow_back_rounded, size: 20),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          '设置',
          style: AppText.serif(
            size: 24,
            weight: FontWeight.w700,
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
      ),
      child: child,
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({
    required this.icon,
    required this.foreground,
    required this.background,
  });

  final IconData icon;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Icon(icon, size: 19, color: foreground),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.currentGoal, required this.onSelect});

  final int currentGoal;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return _SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _IconBadge(
                icon: Icons.flag_outlined,
                foreground: AppColors.selfColor,
                background: AppColors.selfSoft,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '每日小目标',
                      style: AppText.sans(size: 15, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '先留一点时间给自己，再留给世界。',
                      style: AppText.sans(size: 12, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final minutes in _goalOptions)
                _GoalChip(
                  key: Key('goal_$minutes'),
                  label: formatGoal(minutes),
                  selected: minutes == currentGoal,
                  onTap: () => onSelect(minutes),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '只统计「自己」分类的时间，达到即算当天达标。',
            style: AppText.sans(
              size: 11.5,
              color: AppColors.muted,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalChip extends StatelessWidget {
  const _GoalChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      container: true,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? AppColors.selfColor : AppColors.bg,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: selected ? AppColors.selfColor : AppColors.line,
            ),
          ),
          child: Text(
            label,
            style: AppText.sans(
              size: 13,
              weight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? Colors.white : AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _ReminderCard extends StatefulWidget {
  const _ReminderCard({
    required this.settings,
    required this.controller,
    required this.reminders,
  });

  final AppSettings settings;
  final AppController controller;
  final ReminderScheduler reminders;

  @override
  State<_ReminderCard> createState() => _ReminderCardState();
}

class _ReminderCardState extends State<_ReminderCard> {
  bool _busy = false;

  Future<void> _onToggle(bool value) async {
    final reminders = widget.reminders;
    final controller = widget.controller;
    if (value && !reminders.isSupported) {
      _toast('每日提醒会在 Android 设备上生效，当前预览环境不支持系统通知。');
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    if (!value) {
      controller.setReminderEnabled(false);
      await reminders.cancel();
      if (!mounted) return;
      setState(() => _busy = false);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('已关闭每日提醒'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() => _busy = true);
    final granted = await reminders.requestPermission();
    if (!mounted) return;
    if (!granted) {
      setState(() => _busy = false);
      _toast('没有通知权限，提醒未开启。可在系统设置中允许「先己」发送通知。');
      return;
    }
    final current = controller.settings;
    controller.setReminderEnabled(true);
    await reminders.scheduleDaily(
      hour: current.reminderHour,
      minute: current.reminderMinute,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          '已开启每日提醒 · ${formatHourMinute(current.reminderHour, current.reminderMinute)}',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _pickTime() async {
    final reminders = widget.reminders;
    final controller = widget.controller;
    final current = controller.settings;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: current.reminderHour,
        minute: current.reminderMinute,
      ),
      helpText: '选择提醒时间',
      cancelText: '取消',
      confirmText: '确定',
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );
    if (picked == null) return;
    controller.setReminderTime(picked.hour, picked.minute);
    if (controller.settings.reminderEnabled && reminders.isSupported) {
      await reminders.scheduleDaily(hour: picked.hour, minute: picked.minute);
    }
  }

  void _toast(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;
    return _SettingsCard(
      child: Column(
        children: [
          Row(
            children: [
              const _IconBadge(
                icon: Icons.notifications_none_rounded,
                foreground: AppColors.selfColor,
                background: AppColors.selfSoft,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '每日提醒',
                      style: AppText.sans(size: 15, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '一次轻轻的提醒，不制造焦虑。',
                      style: AppText.sans(size: 12, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              Switch(
                key: const Key('reminder_switch'),
                value: settings.reminderEnabled,
                onChanged: _busy ? null : _onToggle,
              ),
            ],
          ),
          if (settings.reminderEnabled) ...[
            const SizedBox(height: 14),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  '提醒时间',
                  style: AppText.sans(size: 13, weight: FontWeight.w600),
                ),
                const Spacer(),
                Semantics(
                  button: true,
                  container: true,
                  excludeSemantics: true,
                  label:
                      '提醒时间 ${formatHourMinute(settings.reminderHour, settings.reminderMinute)}，点击修改',
                  child: Material(
                    color: AppColors.bg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(99),
                      side: const BorderSide(color: AppColors.line),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: const Key('reminder_time_button'),
                      onTap: _pickTime,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.schedule_rounded,
                              size: 15,
                              color: AppColors.muted,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              formatHourMinute(
                                settings.reminderHour,
                                settings.reminderMinute,
                              ),
                              style: AppText.sans(
                                size: 13,
                                weight: FontWeight.w700,
                                color: AppColors.selfColor,
                              ),
                            ),
                            const SizedBox(width: 2),
                            const Icon(
                              Icons.expand_more_rounded,
                              size: 16,
                              color: AppColors.muted,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _DataCard extends StatelessWidget {
  const _DataCard({required this.controller});

  final AppController controller;

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('清空全部记录？'),
        content: const Text('这会删除所有时间记录和正在运行的计时，设置会保留。此操作无法撤销。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              '取消',
              style: AppText.sans(
                size: 14,
                weight: FontWeight.w600,
                color: AppColors.muted,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              '清空',
              style: AppText.sans(
                size: 14,
                weight: FontWeight.w700,
                color: AppColors.work,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    controller.clearAllEntries();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      const SnackBar(
        content: Text('已清空全部记录'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _SettingsCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _IconBadge(
                icon: Icons.lock_outline_rounded,
                foreground: AppColors.other,
                background: AppColors.otherSoft,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '数据与隐私',
                      style: AppText.sans(size: 15, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '所有记录只保存在这台设备上，不需要账号，也不会上传。',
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
          const SizedBox(height: 14),
          const Divider(),
          Semantics(
            button: true,
            label: '清空全部记录',
            container: true,
            excludeSemantics: true,
            child: InkWell(
              key: const Key('clear_data_button'),
              borderRadius: BorderRadius.circular(12),
              onTap: () => _confirmClear(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  children: [
                    Text(
                      '清空全部记录',
                      style: AppText.sans(
                        size: 14,
                        weight: FontWeight.w600,
                        color: AppColors.work,
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 19,
                      color: AppColors.muted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutCard extends StatelessWidget {
  const _AboutCard();

  @override
  Widget build(BuildContext context) {
    return _SettingsCard(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.selfColor,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              '己',
              style: AppText.serif(
                size: 30,
                weight: FontWeight.w700,
                color: AppColors.cream,
                height: 1.0,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '先己',
            style: AppText.serif(
              size: 21,
              weight: FontWeight.w700,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '版本 1.0.0',
            style: AppText.sans(size: 11, color: AppColors.muted),
          ),
          const SizedBox(height: 14),
          Text(
            '你如何度过今天，就如何度过一生。',
            textAlign: TextAlign.center,
            style: AppText.sans(
              size: 13,
              weight: FontWeight.w500,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '理念来自「先支付给自己」。每天留一点时间给自己。',
            textAlign: TextAlign.center,
            style: AppText.sans(
              size: 12,
              color: AppColors.muted,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
