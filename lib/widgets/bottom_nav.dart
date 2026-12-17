import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class XianjiNavBar extends StatelessWidget {
  const XianjiNavBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(top: BorderSide(color: AppColors.line)),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: [
              Expanded(
                child: _NavItem(
                  key: const Key('nav_today'),
                  icon: Icons.wb_sunny_rounded,
                  label: '今天',
                  selected: selectedIndex == 0,
                  onTap: () => onSelected(0),
                ),
              ),
              const SizedBox(width: 128),
              Expanded(
                child: _NavItem(
                  key: const Key('nav_review'),
                  icon: Icons.insights_rounded,
                  label: '回望',
                  selected: selectedIndex == 1,
                  onTap: () => onSelected(1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.selfColor : AppColors.muted;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      container: true,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        splashColor: AppColors.selfColor.withOpacity(0.06),
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 3),
            Text(
              label,
              style: AppText.sans(
                size: 11,
                weight: selected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
