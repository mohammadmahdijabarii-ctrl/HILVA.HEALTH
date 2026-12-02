import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../add_test/add_test_sheet.dart';
import '../profile/profile_screen.dart';
import '../records/records_screen.dart';
import '../timeline/timeline_screen.dart';

/// Root scaffold with the bottom tab navigation and the prominent Add Test
/// action. Home is intentionally out of scope for this prototype.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _onNavTap(int index) {
    if (index == 3) {
      showAddTestSheet(context);
      return;
    }
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [TimelineScreen(), RecordsScreen(), ProfileScreen()],
      ),
      bottomNavigationBar: _ShellBar(currentIndex: _index, onTap: _onNavTap),
    );
  }
}

class _ShellBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _ShellBar({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.outline, width: 0.8)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s8,
            AppSpacing.s8,
            AppSpacing.s8,
            AppSpacing.s6,
          ),
          child: Row(
            children: [
              _ShellItem(
                label: 'تاریخچه',
                icon: Icons.timeline_rounded,
                selected: currentIndex == 0,
                onTap: () => onTap(0),
              ),
              _ShellItem(
                label: 'بایگانی',
                icon: Icons.folder_copy_outlined,
                selectedIcon: Icons.folder_copy_rounded,
                selected: currentIndex == 1,
                onTap: () => onTap(1),
              ),
              _AddItem(onTap: () => onTap(3)),
              _ShellItem(
                label: 'پروفایل',
                icon: Icons.person_outline_rounded,
                selectedIcon: Icons.person_rounded,
                selected: currentIndex == 2,
                onTap: () => onTap(2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShellItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final IconData? selectedIcon;
  final bool selected;
  final VoidCallback onTap;

  const _ShellItem({
    required this.label,
    required this.icon,
    this.selectedIcon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textTertiary;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        child: Semantics(
          button: true,
          selected: selected,
          label: label,
          child: AnimatedContainer(
            duration: AppSpacing.durationFast,
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s12,
              vertical: AppSpacing.s6,
            ),
            decoration: BoxDecoration(
              color: selected ? AppColors.primarySoft : Colors.transparent,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  selected ? (selectedIcon ?? icon) : icon,
                  size: 23,
                  color: color,
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: AppTypography.navLabel.copyWith(color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddItem extends StatelessWidget {
  final VoidCallback onTap;
  const _AddItem({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s6),
      child: Semantics(
        button: true,
        label: 'افزودن آزمایش',
        child: Material(
          color: AppColors.primary,
          shape: const CircleBorder(),
          elevation: 3,
          shadowColor: AppColors.primary.withValues(alpha: 0.35),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 52,
              height: 52,
              child: Icon(
                Icons.add_rounded,
                color: AppColors.onPrimary,
                size: 30,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
