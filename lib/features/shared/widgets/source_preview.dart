import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/models/record_source.dart';
import '../../../core/sample_data.dart';

/// Renders a compact representation of the original source document.
class SourcePreview extends StatelessWidget {
  final RecordSource source;
  final double height;

  const SourcePreview({super.key, required this.source, this.height = 150});

  @override
  Widget build(BuildContext context) {
    switch (source.type) {
      case RecordSourceType.photo:
      case RecordSourceType.image:
        return _ImagePreview(source: source, height: height);
      case RecordSourceType.pdf:
        return _FileCard(source: source);
      case RecordSourceType.link:
        return _LinkCard(source: source);
    }
  }
}

class _ImagePreview extends StatefulWidget {
  final RecordSource source;
  final double height;
  const _ImagePreview({required this.source, required this.height});

  @override
  State<_ImagePreview> createState() => _ImagePreviewState();
}

class _ImagePreviewState extends State<_ImagePreview> {
  Uint8List? _bytes;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final path = widget.source.filePath;
    if (path == null) {
      setState(() => _failed = true);
      return;
    }
    if (path.startsWith(kAssetSourcePrefix)) {
      try {
        final bytes = await rootBundle.load(
          path.substring(kAssetSourcePrefix.length),
        );
        if (mounted) setState(() => _bytes = bytes.buffer.asUint8List());
      } catch (_) {
        if (mounted) setState(() => _failed = true);
      }
    } else {
      try {
        final file = File(path);
        if (!await file.exists()) {
          if (mounted) setState(() => _failed = true);
          return;
        }
        final bytes = await file.readAsBytes();
        if (mounted) setState(() => _bytes = bytes);
      } catch (_) {
        if (mounted) setState(() => _failed = true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (_failed) {
      child = _MissingDoc(message: 'فایل اصلی در دسترس نیست');
    } else if (_bytes == null) {
      child = const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2.4),
        ),
      );
    } else {
      child = ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        child: Image.memory(
          _bytes!,
          height: widget.height,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) =>
              const _MissingDoc(message: 'پیش‌نمایش در دسترس نیست'),
        ),
      );
    }
    return SizedBox(height: widget.height, child: child);
  }
}

class _FileCard extends StatelessWidget {
  final RecordSource source;
  const _FileCard({required this.source});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.picture_as_pdf_rounded,
            color: AppColors.critical,
            size: 32,
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  source.fileName ?? 'سند PDF',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  'سند PDF انتخاب‌شده',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LinkCard extends StatelessWidget {
  final RecordSource source;
  const _LinkCard({required this.source});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
      ),
      child: Row(
        children: [
          const Icon(Icons.link_rounded, color: AppColors.pending, size: 28),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('پیوند بیرونی', style: AppTypography.titleSmall),
                const SizedBox(height: 2),
                Text(
                  source.url ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _open(context),
            icon: const Icon(
              Icons.open_in_new_rounded,
              size: 20,
              color: AppColors.primary,
            ),
            tooltip: 'باز کردن پیوند',
          ),
        ],
      ),
    );
  }

  Future<void> _open(BuildContext context) async {
    final url = source.url;
    if (url == null) return;
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    }
  }
}

class _MissingDoc extends StatelessWidget {
  final String message;
  const _MissingDoc({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.image_not_supported_outlined,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(message, style: AppTypography.caption),
          ],
        ),
      ),
    );
  }
}
