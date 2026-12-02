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

class FamilyManagementScreen extends StatelessWidget {
  const FamilyManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final members = appState.families;

    return Scaffold(
      appBar: AppBar(title: const Text('مدیریت خانواده')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          AppSpacing.s8,
          AppSpacing.screenPadding,
          AppSpacing.s40,
        ),
        children: [
          Text(
            'هر آزمایش متعلق به یک عضو خانواده است و بین اعضا جدا نگهداری می‌شود.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          for (final member in members)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s10),
              child: _MemberRow(member: member),
            ),
          const SizedBox(height: AppSpacing.s8),
          FilledButton.tonalIcon(
            onPressed: () => _addMember(context),
            icon: const Icon(Icons.person_add_alt_1_rounded, size: 20),
            label: const Text('افزودن عضو خانواده'),
          ),
        ],
      ),
    );
  }

  Future<void> _addMember(BuildContext context) async {
    final name = await promptMemberName(context, initial: '');
    if (name == null || name.trim().isEmpty) return;
    if (!context.mounted) return;
    final appState = context.read<AppState>();
    final member = await appState.addMember(name.trim());
    if (context.mounted) {
      showMessage(context, 'عضو «${member.name}» اضافه شد');
    }
  }
}

/// Prompts for a family member's display name. Returns null on cancel.
Future<String?> promptMemberName(
  BuildContext context, {
  required String initial,
}) async {
  final controller = TextEditingController(text: initial);
  final result = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('نام عضو خانواده'),
      content: TextField(
        controller: controller,
        autofocus: true,
        textAlign: TextAlign.right,
        decoration: const InputDecoration(hintText: 'نام و نام خانوادگی'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('انصراف'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(controller.text),
          child: const Text('ذخیره'),
        ),
      ],
    ),
  );
  controller.dispose();
  return result;
}

class _MemberRow extends StatelessWidget {
  final FamilyMember member;
  const _MemberRow({required this.member});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final count = appState.recordCountOf(member.id);
    final isActive = appState.activeMemberId == member.id;

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          border: Border.all(
            color: isActive ? AppColors.primary : AppColors.outline,
            width: isActive ? 1.4 : 0.8,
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
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          member.name,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.titleSmall.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (isActive) ...[
                        const SizedBox(width: AppSpacing.s8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusPill,
                            ),
                          ),
                          child: Text(
                            'فعال',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${toPersianDigits(count.toString())} آزمایش',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => _edit(context),
              tooltip: 'ویرایش نام',
              icon: const Icon(Icons.edit_outlined, size: 20),
            ),
            IconButton(
              onPressed: () => _delete(context),
              tooltip: 'حذف عضو',
              icon: const Icon(
                Icons.delete_outline_rounded,
                size: 20,
                color: AppColors.critical,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _edit(BuildContext context) async {
    final appState = context.read<AppState>();
    final name = await promptMemberName(context, initial: member.name);
    if (name == null || name.trim().isEmpty) return;
    if (!context.mounted) return;
    await appState.renameMember(member.id, name.trim());
  }

  Future<void> _delete(BuildContext context) async {
    final appState = context.read<AppState>();
    final count = appState.recordCountOf(member.id);
    final warning = count > 0
        ? 'همه ${toPersianDigits(count.toString())} آزمایش ثبت‌شده برای این عضو نیز حذف خواهند شد.'
        : 'خود عضو خانواده حذف خواهد شد.';
    final ok = await confirmDialog(
      context,
      title: 'حذف «${member.name}»؟',
      message: warning,
      confirmLabel: 'حذف',
      destructive: true,
    );
    if (!ok) return;
    await appState.deleteMember(member.id);
    if (context.mounted) {
      showMessage(context, 'عضو خانواده حذف شد');
    }
  }
}
