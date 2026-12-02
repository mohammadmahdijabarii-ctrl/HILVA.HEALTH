import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../../core/models/record_source.dart';
import '../../core/storage/source_file_manager.dart';
import '../review/review_test_screen.dart';
import '../shared/widgets/dialogs.dart';

/// Opens the Add Test sheet offering the four input methods.
Future<void> showAddTestSheet(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const AddTestSheet(),
  );
}

class AddTestSheet extends StatelessWidget {
  const AddTestSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s20,
          AppSpacing.s8,
          AppSpacing.s20,
          AppSpacing.s24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('افزودن آزمایش', style: AppTypography.headline),
            const SizedBox(height: AppSpacing.s6),
            Text(
              'منبع سند آزمایش را انتخاب کنید.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.s20),
            _AddOption(
              icon: Icons.photo_camera_rounded,
              iconColor: AppColors.primary,
              title: 'عکس گرفتن',
              subtitle: 'با دوربین گوشی',
              onTap: () => _pick(context, AddMethod.photo),
            ),
            const SizedBox(height: AppSpacing.s10),
            _AddOption(
              icon: Icons.photo_library_rounded,
              iconColor: AppColors.secondary,
              title: 'انتخاب عکس',
              subtitle: 'از گالری دستگاه',
              onTap: () => _pick(context, AddMethod.gallery),
            ),
            const SizedBox(height: AppSpacing.s10),
            _AddOption(
              icon: Icons.picture_as_pdf_rounded,
              iconColor: AppColors.critical,
              title: 'انتخاب PDF',
              subtitle: 'سند آزمایش به‌صورت فایل',
              onTap: () => _pick(context, AddMethod.pdf),
            ),
            const SizedBox(height: AppSpacing.s10),
            _AddOption(
              icon: Icons.link_rounded,
              iconColor: AppColors.pending,
              title: 'افزودن پیوند آزمایش',
              subtitle: 'ثبت یک نشانی وب (URL)',
              onTap: () => _pick(context, AddMethod.link),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pick(BuildContext context, AddMethod method) async {
    switch (method) {
      case AddMethod.photo:
        await _pickImage(context, camera: true);
      case AddMethod.gallery:
        await _pickImage(context, camera: false);
      case AddMethod.pdf:
        await _pickPdf(context);
      case AddMethod.link:
        await _enterLink(context);
    }
  }

  Future<void> _pickImage(BuildContext context, {required bool camera}) async {
    final picker = ImagePicker();
    final XFile? image;
    try {
      image = await picker.pickImage(
        source: camera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 2400,
        imageQuality: 88,
      );
    } catch (_) {
      if (context.mounted) {
        showMessage(context, 'باز کردن دوربین/گالری ممکن نشد');
      }
      return;
    }
    if (image == null || !context.mounted) return;
    final source = await _makeSource(
      context,
      originalPath: image.path,
      fileName: image.name,
      type: camera ? RecordSourceType.photo : RecordSourceType.image,
    );
    if (source != null && context.mounted) _openReview(context, source);
  }

  Future<void> _pickPdf(BuildContext context) async {
    final FilePickerResult? result;
    try {
      result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
    } catch (_) {
      if (context.mounted) {
        showMessage(context, 'انتخاب فایل ممکن نشد');
      }
      return;
    }
    if (result == null || result.files.isEmpty || !context.mounted) return;
    final file = result.files.single;
    final path = file.path;
    if (path == null) {
      showMessage(context, 'فایل‌های تنها با مسیر پشتیبانی می‌شوند');
      return;
    }
    final source = await _makeSource(
      context,
      originalPath: path,
      fileName: file.name,
      type: RecordSourceType.pdf,
    );
    if (source != null && context.mounted) _openReview(context, source);
  }

  Future<RecordSource?> _makeSource(
    BuildContext context, {
    required String originalPath,
    required String fileName,
    required RecordSourceType type,
  }) async {
    final copied = await SourceFileManager().copyIntoAppDir(
      originalPath,
      fileName,
    );
    final finalPath = copied ?? originalPath;
    return RecordSource(type: type, filePath: finalPath, fileName: fileName);
  }

  Future<void> _enterLink(BuildContext context) async {
    final controller = TextEditingController();
    final url = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('افزودن پیوند آزمایش'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.url,
          textAlign: TextAlign.right,
          decoration: const InputDecoration(
            labelText: 'نشانی وب (URL)',
            hintText: 'https://...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: const Text('ادامه'),
          ),
        ],
      ),
    );
    if (url == null || url.trim().isEmpty) return;
    if (!_isValidUrl(url.trim())) {
      if (context.mounted) showMessage(context, 'نشانی واردشده معتبر نیست');
      return;
    }
    if (!context.mounted) return;
    final source = RecordSource(type: RecordSourceType.link, url: url.trim());
    _openReview(context, source);
  }

  bool _isValidUrl(String value) {
    final uri = Uri.tryParse(value);
    if (uri == null) return false;
    return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
  }

  void _openReview(BuildContext context, RecordSource source) {
    // Close the sheet first so the next screen starts clean.
    Navigator.of(context).pop();
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => ReviewTestScreen(source: source)));
  }
}

enum AddMethod { photo, gallery, pdf, link }

class _AddOption extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _AddOption({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceVariant,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s12,
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: AppSpacing.s14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.titleSmall.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_left_rounded,
                color: AppColors.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
