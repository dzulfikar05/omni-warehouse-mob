import 'package:flutter/material.dart' hide Text;
import '../../core/localization/app_text.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';

class OmniBottomNav extends StatelessWidget {
  const OmniBottomNav({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final selectedIndex = shell.currentIndex;

    return Scaffold(
      body: shell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(
            top: BorderSide(color: Color(0xFFE2E8F0), width: 1),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A).withValues(alpha: 0.06),
              blurRadius: 14,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 68,
            child: Row(
              children: [
                _BottomNavItem(
                  label: 'Dashboard',
                  icon: Icons.grid_view_rounded,
                  selected: selectedIndex == 0,
                  onTap: () => _goBranch(0),
                ),
                _BottomNavItem(
                  label: 'Inbound',
                  icon: Icons.inbox_rounded,
                  selected: selectedIndex == 1,
                  onTap: () => _goBranch(1),
                ),
                _BottomNavItem(
                  label: 'Outbound',
                  icon: Icons.outbox_rounded,
                  selected: selectedIndex == 3,
                  onTap: () => _goBranch(3),
                ),
                _BottomNavItem(
                  label: 'Lainnya',
                  icon: Icons.widgets_rounded,
                  selected: selectedIndex == 4 || selectedIndex == 2,
                  onTap: () => _goBranch(4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _goBranch(int index) {
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textMuted;

    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 68,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 22, color: color),
                  const SizedBox(height: 3),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontSize: 10,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
