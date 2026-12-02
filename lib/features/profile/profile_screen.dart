import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../../core/state/app_state.dart';
import '../../core/utils/formatters.dart';
import '../shared/widgets/member_avatar.dart';
import 'family_management_screen.dart';
import 'family_selector_sheet.dart';

/// Profile screen for the currently selected family member.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final member = appState.activeMember;
    final count = member == null ? 0 : appState.recordCountOf(member.id);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.s16,
            AppSpacing.screenPadding,
            AppSpacing.s40,
          ),
          children: [
            Row(
              children: [
                Text(
                  'HILVA',
                  style: AppTypography.wordmark.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                const Spacer(),
              ],
            ),
            const SizedBox(height: AppSpacing.s24),
            Center(
              child: Column(
                children: [
                  MemberAvatar(name: member?.name ?? '؟', radius: 40),
                  const SizedBox(height: AppSpacing.s12),
                  Text(
                    member?.name ?? 'بدون عضو فعال',
                    style: AppTypography.headline,
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  Text(
                    '${toPersianDigits(count.toString())} آزمایش ثبت‌شده',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s32),
            _SectionCard(
              title: 'خانواده',
              children: [
                _SettingRow(
                  icon: Icons.people_alt_rounded,
                  label: 'مدیریت اعضای خانواده',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const FamilyManagementScreen(),
                    ),
                  ),
                ),
                _SettingRow(
                  icon: Icons.swap_horiz_rounded,
                  label: 'تغییر عضو فعال',
                  onTap: () => showFamilySelector(context),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s16),
            _SectionCard(
              title: 'تنظیمات',
              children: [
                _SettingRow(
                  icon: Icons.storage_rounded,
                  label: 'ذخیره‌سازی محلی',
                  onTap: () => _showStorageInfo(context),
                ),
                _SettingRow(
                  icon: Icons.info_outline_rounded,
                  label: 'درباره HILVA',
                  onTap: () => _showAbout(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showStorageInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ذخیره‌سازی محلی'),
        content: const Text(
          'داده‌ها تنها روی این دستگاه و در حافظه برنامه نگهداری می‌شوند و به هیچ سروری ارسال نمی‌شوند. این یک ذخیره‌سازی ساده و محلی است، نه فضای ذخیره‌سازی رمزنگاری‌شده پزشکی یا سیستم پشتیبان‌گیری کامل.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('متوجه شدم'),
          ),
        ],
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('درباره HILVA'),
        content: const Text(
          'HILVA یک نمونه اولیه (Prototype) برای سازمان‌دهی و مرور سوابق آزمایشگاهی است. داده‌های نمونه در اولین اجرا بارگذاری می‌شوند و کاملاً ساختگی هستند. این برنامه تشخیص پزشکی ارائه نمی‌دهد.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('بستن'),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.s8),
          child: Text(title, style: AppTypography.label),
        ),
        Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
              border: Border.all(color: AppColors.outline),
            ),
            child: Column(
              children: [
                for (int i = 0; i < children.length; i++) ...[
                  if (i > 0) const Divider(indent: 56, endIndent: 16),
                  children[i],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SettingRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _SettingRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s14,
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 22),
            const SizedBox(width: AppSpacing.s14),
            Expanded(
              child: Text(
                label,
                style: AppTypography.body.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_left_rounded,
              color: AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}
