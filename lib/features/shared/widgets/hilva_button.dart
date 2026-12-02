import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';

/// HILVA button variants.
enum HilvaButtonVariant { primary, secondary, danger }

class HilvaButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final HilvaButtonVariant variant;
  final IconData? icon;
  final bool loading;
  final bool expanded;

  const HilvaButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = HilvaButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.expanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (variant) {
      HilvaButtonVariant.primary => (AppColors.primary, AppColors.onPrimary),
      HilvaButtonVariant.secondary => (
        AppColors.primaryContainer,
        AppColors.onPrimaryContainer,
      ),
      HilvaButtonVariant.danger => (
        AppColors.criticalContainer,
        AppColors.onCriticalContainer,
      ),
    };

    final child = loading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2.2, color: fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 19),
                const SizedBox(width: AppSpacing.s8),
              ],
              Text(label),
            ],
          );

    return FilledButton(
      onPressed: (loading || onPressed == null) ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        disabledBackgroundColor: bg.withValues(alpha: 0.5),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s20,
          vertical: AppSpacing.s14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        ),
      ),
      child: expanded
          ? SizedBox(
              width: double.infinity,
              child: Center(child: child),
            )
          : child,
    );
  }
}
