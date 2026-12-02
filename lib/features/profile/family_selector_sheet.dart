import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../../core/models/family_member.dart';
import '../../core/state/app_state.dart';
import '../../core/utils/formatters.dart';
import '../shared/widgets/dialogs.dart';
import '../shared/widgets/member_avatar.dart';

/// Opens the family-member selector bottom sheet with an "add member" action.
Future<void> showFamilySelector(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _FamilySelectorSheet(),
  );
}

class _FamilySelectorSheet extends StatelessWidget {
  const _FamilySelectorSheet();

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final members = appState.families;
    final activeId = appState.activeMemberId;

    return FractionallySizedBox(
      heightFactor: 0.7,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s24,
                AppSpacing.s8,
                AppSpacing.s24,
                AppSpacing.s16,
              ),
              child: Text('انتخاب عضو خانواده', style: AppTypography.title),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
                children: [
                  for (final member in members) ...[
                    _MemberTile(
                      member: member,
                      selected: member.id == activeId,
                      recordCount: appState.recordCountOf(member.id),
                      onTap: () {
                        appState.selectMember(member.id);
                        Navigator.of(context).pop();
                      },
                    ),
                    const SizedBox(height: AppSpacing.s8),
                  ],
                  _AddMemberTile(onTap: () => _addMember(context)),
                  const SizedBox(height: AppSpacing.s16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addMember(BuildContext context) async {
    final name = await _promptName(context);
    if (name == null || name.trim().isEmpty) return;
    if (!context.mounted) return;
    final appState = context.read<AppState>();
    final member = await appState.addMember(name.trim());
    if (context.mounted) {
      appState.selectMember(member.id);
      Navigator.of(context).pop();
      showMessage(context, 'عضو خانواده «${member.name}» اضافه شد');
    }
  }

  Future<String?> _promptName(BuildContext context) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('افزودن عضو خانواده'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textAlign: TextAlign.right,
          decoration: const InputDecoration(
            labelText: 'نام و نام خانوادگی',
            hintText: 'مثلاً مریم رضایی',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: const Text('افزودن'),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }
}

class _MemberTile extends StatelessWidget {
  final FamilyMember member;
  final bool selected;
  final int recordCount;
  final VoidCallback onTap;

  const _MemberTile({
    required this.member,
    required this.selected,
    required this.recordCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primaryContainer : AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s12,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.outline,
              width: selected ? 1.4 : 0.8,
            ),
          ),
          child: Row(
            children: [
              MemberAvatar(name: member.name, radius: 20),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.name,
                      style: AppTypography.titleSmall.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${toPersianDigits(recordCount.toString())} آزمایش',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddMemberTile extends StatelessWidget {
  final VoidCallback onTap;
  const _AddMemberTile({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceVariant,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.add_rounded, color: AppColors.primary, size: 22),
              const SizedBox(width: AppSpacing.s8),
              Text(
                'افزودن عضو خانواده',
                style: AppTypography.titleSmall.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
