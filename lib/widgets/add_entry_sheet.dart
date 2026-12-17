import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_scope.dart';
import '../domain/formatters.dart';
import '../domain/time_category.dart';
import '../domain/time_entry.dart';
import '../theme/app_theme.dart';

const List<int> _presetMinutes = [15, 30, 45, 60, 90, 120];

Future<void> showAddEntrySheet(
  BuildContext context, {
  TimeEntry? entry,
  TimeCategory? initialCategory,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppColors.ink.withOpacity(0.32),
    builder: (_) => AddEntrySheet(
      entry: entry,
      initialCategory: initialCategory,
    ),
  );
}

class AddEntrySheet extends StatefulWidget {
  const AddEntrySheet({super.key, this.entry, this.initialCategory});

  final TimeEntry? entry;
  final TimeCategory? initialCategory;

  @override
  State<AddEntrySheet> createState() => _AddEntrySheetState();
}

class _AddEntrySheetState extends State<AddEntrySheet> {
  late TimeCategory _category;
  late int _minutes;
  late final TextEditingController _minutesController;
  late final TextEditingController _noteController;
  String? _error;

  bool get _isEditing => widget.entry != null;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    _category = entry?.category ?? widget.initialCategory ?? TimeCategory.self;
    _minutes = entry?.minutes ?? 30;
    _minutesController = TextEditingController(text: '$_minutes');
    _noteController = TextEditingController(text: entry?.note ?? '');
  }

  @override
  void dispose() {
    _minutesController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _selectCategory(TimeCategory category) {
    if (_category == category) return;
    HapticFeedback.selectionClick();
    setState(() => _category = category);
  }

  void _selectPreset(int minutes) {
    HapticFeedback.selectionClick();
    _minutesController.value = TextEditingValue(
      text: '$minutes',
      selection: TextSelection.collapsed(offset: '$minutes'.length),
    );
    setState(() {
      _minutes = minutes;
      _error = null;
    });
  }

  void _onMinutesChanged(String value) {
    final parsed = int.tryParse(value.trim());
    setState(() {
      _minutes = parsed ?? 0;
      _error = null;
    });
  }

  void _save() {
    final parsed = int.tryParse(_minutesController.text.trim());
    if (parsed == null || parsed < 1 || parsed > 720) {
      setState(() => _error = '请输入 1–720 之间的分钟数');
      return;
    }

    HapticFeedback.lightImpact();
    final controller = AppScope.of(context).controller;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    if (_isEditing) {
      final updated = widget.entry!.copyWith(
        category: _category,
        minutes: parsed,
        note: _noteController.text.trim(),
      );
      controller.updateEntry(updated);
      navigator.pop();
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('已更新记录'),
          duration: Duration(seconds: 2),
        ),
      );
    } else {
      final created = controller.addEntry(
        category: _category,
        minutes: parsed,
        note: _noteController.text,
      );
      navigator.pop();
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            '已记下 ${formatMinutes(created.minutes)} · ${created.category.label}',
          ),
          duration: const Duration(seconds: 3),
          action: SnackBarAction(
            label: '撤销',
            onPressed: () => controller.deleteEntry(created.id),
          ),
        ),
      );
    }
  }

  Future<void> _confirmDelete() async {
    final original = widget.entry;
    if (original == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('删除这条记录？'),
        content: const Text('删除后仍可立即撤销。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              '取消',
              style: AppText.sans(
                  size: 14, weight: FontWeight.w600, color: AppColors.muted),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              '删除',
              style: AppText.sans(
                  size: 14, weight: FontWeight.w700, color: AppColors.work),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final controller = AppScope.of(context).controller;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    controller.deleteEntry(original.id);
    navigator.pop();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: const Text('已删除这条记录'),
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: '撤销',
          onPressed: () => controller.insertEntry(original),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final category = _category;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.line,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _isEditing ? '编辑记录' : '记一笔',
                        style: AppText.serif(size: 24, weight: FontWeight.w700),
                      ),
                    ),
                    _RoundIconButton(
                      icon: Icons.close_rounded,
                      tooltip: '关闭',
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const _SectionLabel('这笔时间花在哪'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (var i = 0; i < TimeCategory.values.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: _CategoryTile(
                          category: TimeCategory.values[i],
                          selected: _category == TimeCategory.values[i],
                          onTap: () => _selectCategory(TimeCategory.values[i]),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 20),
                const _SectionLabel('时长'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final minutes in _presetMinutes)
                      _PresetChip(
                        label: _presetLabel(minutes),
                        selected: _minutes == minutes,
                        color: category.color,
                        softColor: category.softColor,
                        onTap: () => _selectPreset(minutes),
                        key: Key('preset_$minutes'),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('custom_minutes_field'),
                  controller: _minutesController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  maxLength: 3,
                  onChanged: _onMinutesChanged,
                  style: AppText.sans(size: 15, weight: FontWeight.w600),
                  decoration: _inputDecoration(
                    hint: '自定义分钟数',
                    suffix: '分钟',
                    focusColor: category.color,
                  ).copyWith(counterText: ''),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    _error!,
                    style: AppText.sans(
                      size: 12,
                      weight: FontWeight.w500,
                      color: AppColors.work,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                const _SectionLabel('备注（可选）'),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('note_field'),
                  controller: _noteController,
                  maxLength: 28,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _save(),
                  style: AppText.sans(size: 15),
                  decoration: _inputDecoration(
                    hint: '比如：读书、健身、写周报',
                    focusColor: category.color,
                  ).copyWith(counterText: ''),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                    key: const Key('save_entry_button'),
                    onPressed: _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: category.color,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      textStyle: AppText.sans(
                        size: 16,
                        weight: FontWeight.w600,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_rounded, size: 20),
                        const SizedBox(width: 6),
                        Text(_isEditing ? '保存修改' : '记下这笔时间'),
                      ],
                    ),
                  ),
                ),
                if (_isEditing) ...[
                  const SizedBox(height: 6),
                  Center(
                    child: TextButton(
                      key: const Key('delete_entry_button'),
                      onPressed: _confirmDelete,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.work,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.delete_outline_rounded, size: 18),
                          const SizedBox(width: 4),
                          Text(
                            '删除这条记录',
                            style: AppText.sans(
                              size: 13,
                              weight: FontWeight.w600,
                              color: AppColors.work,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required Color focusColor,
    String? suffix,
  }) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.line),
    );
    return InputDecoration(
      hintText: hint,
      hintStyle:
          AppText.sans(size: 14, color: AppColors.muted.withOpacity(0.75)),
      suffixText: suffix,
      suffixStyle: AppText.sans(size: 13, color: AppColors.muted),
      filled: true,
      fillColor: AppColors.bg,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: border,
      enabledBorder: border,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: focusColor, width: 1.5),
      ),
    );
  }
}

String _presetLabel(int minutes) {
  if (minutes == 60) return '1 小时';
  if (minutes == 90) return '1.5 小时';
  if (minutes == 120) return '2 小时';
  return '$minutes 分钟';
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppText.sans(
        size: 12,
        weight: FontWeight.w600,
        color: AppColors.muted,
        letterSpacing: 0.3,
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      container: true,
      excludeSemantics: true,
      child: Tooltip(
        message: tooltip,
        excludeFromSemantics: true,
        child: Material(
          color: AppColors.bg,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: 36,
              height: 36,
              child: Icon(icon, size: 19, color: AppColors.muted),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final TimeCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '分类：${category.label}',
      container: true,
      excludeSemantics: true,
      child: GestureDetector(
        key: Key('category_${category.name}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          height: 72,
          decoration: BoxDecoration(
            color: selected ? category.softColor : AppColors.bg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? category.color : AppColors.line,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(category.icon, size: 21, color: category.color),
              const SizedBox(height: 5),
              Text(
                category.label,
                style: AppText.sans(
                  size: 14,
                  weight: FontWeight.w600,
                  color: selected ? category.color : AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    super.key,
    required this.label,
    required this.selected,
    required this.color,
    required this.softColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final Color softColor;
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? softColor : AppColors.bg,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: selected ? color : AppColors.line,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Text(
            label,
            style: AppText.sans(
              size: 13,
              weight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? color : AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}
