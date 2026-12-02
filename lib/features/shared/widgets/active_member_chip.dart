import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/state/app_state.dart';
import '../../profile/family_selector_sheet.dart';
import 'member_avatar.dart';

/// A tappable chip showing the active family member. Opens the family selector.
class ActiveMemberChip extends StatelessWidget {
  final bool compact;
  const ActiveMemberChip({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final member = appState.activeMember;

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      child: InkWell(
        onTap: () => showFamilySelector(context),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        child: Container(
          padding: EdgeInsets.fromLTRB(
            compact ? AppSpacing.s10 : AppSpacing.s14,
            AppSpacing.s6,
            compact ? AppSpacing.s10 : AppSpacing.s14,
            AppSpacing.s6,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            border: Border.all(color: AppColors.outline),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              MemberAvatar(
                name: member?.name ?? '؟',
                radius: compact ? 12 : 14,
              ),
              if (!compact) ...[
                const SizedBox(width: AppSpacing.s8),
                Text(
                  member?.name ?? 'بدون عضو',
                  style: AppTypography.titleSmall.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
              const SizedBox(width: AppSpacing.s4),
              const Icon(
                Icons.expand_more_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
