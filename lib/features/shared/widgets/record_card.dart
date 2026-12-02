import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/models/lab_record.dart';
import '../../../core/models/record_source.dart';
import '../../../core/utils/formatters.dart';

/// Hybrid laboratory-test card: title, lab/date, a concise result summary and
/// an attachment indicator. Detailed results live on the details screen.
class RecordCard extends StatelessWidget {
  final LabRecord record;
  final VoidCallback onTap;

  const RecordCard({super.key, required this.record, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
            border: Border.all(color: AppColors.outline, width: 0.8),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _IconTile(icon: testIconFor(record.title)),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            record.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleSmall.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (record.source != null) ...[
                          const SizedBox(width: AppSpacing.s8),
                          _AttachmentIcon(source: record.source!),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      _metaLine(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    _SummaryLine(record: record),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _metaLine() {
    final parts = <String>[];
    if (record.laboratory.isNotEmpty) parts.add(record.laboratory);
    parts.add(formatJalaliDate(record.testDate));
    return parts.join('  ·  ');
  }
}

class _IconTile extends StatelessWidget {
  final IconData icon;
  const _IconTile({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: const BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.all(Radius.circular(13)),
      ),
      child: Icon(icon, size: 22, color: AppColors.primary),
    );
  }
}

class _AttachmentIcon extends StatelessWidget {
  final RecordSource source;
  const _AttachmentIcon({required this.source});

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (source.type) {
      RecordSourceType.photo => (
        Icons.photo_camera_rounded,
        AppColors.secondary,
      ),
      RecordSourceType.image => (Icons.image_rounded, AppColors.primary),
      RecordSourceType.pdf => (
        Icons.picture_as_pdf_rounded,
        AppColors.critical,
      ),
      RecordSourceType.link => (Icons.link_rounded, AppColors.pending),
    };
    return Tooltip(
      message: source.type == RecordSourceType.link
          ? 'پیوند بیرونی'
          : 'مستند اصلی',
      child: Icon(icon, size: 17, color: color),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  final LabRecord record;
  const _SummaryLine({required this.record});

  @override
  Widget build(BuildContext context) {
    if (record.results.isEmpty) {
      return Text(
        'بدون نتیجه ثبت شده',
        style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary),
      );
    }
    final first = record.results.first;
    final countLabel = record.results.length > 1
        ? ' · ${toPersianDigits(record.results.length.toString())} نتیجه'
        : '';
    return Text(
      '${first.name} ${first.value} ${first.unit}$countLabel',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
    );
  }
}

/// Picks a relevant icon for a test title (keyword based, with a safe fallback).
IconData testIconFor(String title) {
  if (title.contains('قند') ||
      title.contains('گلوکز') ||
      title.contains('انسولین')) {
    return Icons.water_drop_rounded;
  }
  if (title.contains('خون کامل') ||
      title.contains('CBC') ||
      title.contains('هماتولوژی')) {
    return Icons.bloodtype_rounded;
  }
  if (title.contains('چربی') || title.contains('لیپید')) {
    return Icons.oil_barrel_rounded;
  }
  if (title.contains('تیروئید')) {
    return Icons.medical_information_rounded;
  }
  if (title.contains('وییتامین') || title.contains('آهن')) {
    return Icons.spa_rounded;
  }
  if (title.contains('کلیه') || title.contains('کراتینین')) {
    return Icons.water_rounded;
  }
  return Icons.biotech_rounded;
}
