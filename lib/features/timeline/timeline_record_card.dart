import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../../core/models/lab_record.dart';
import '../../core/models/record_source.dart';
import '../../core/utils/formatters.dart';
import '../shared/widgets/record_card.dart' show testIconFor;

/// Minimal, pastel laboratory-test card for the Timeline screen: a colored icon
/// tile, a prominent test name, lab/date line, and a readable result summary.
class TimelineRecordCard extends StatelessWidget {
  final LabRecord record;
  final VoidCallback onTap;

  const TimelineRecordCard({
    super.key,
    required this.record,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final icon = testIconFor(record.title);
    final (tileColor, iconColor) = pastelFor(icon, record.id);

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
            border: Border.all(color: AppColors.outline, width: 1),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: tileColor,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, size: 23, color: iconColor),
              ),
              const SizedBox(width: AppSpacing.s14),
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
                    const SizedBox(height: 3),
                    Text(
                      _metaLine(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s10),
                    _Summary(record: record, accent: iconColor),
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

class _Summary extends StatelessWidget {
  final LabRecord record;
  final Color accent;
  const _Summary({required this.record, required this.accent});

  @override
  Widget build(BuildContext context) {
    if (record.results.isEmpty) {
      return Text(
        'بدون نتیجه ثبت شده',
        style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
      );
    }
    final first = record.results.first;
    final countLabel = record.results.length > 1
        ? ' · ${toPersianDigits(record.results.length.toString())} نتیجه'
        : '';
    return Row(
      children: [
        Icon(Icons.circle, size: 6, color: accent),
        const SizedBox(width: AppSpacing.s6),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${first.name} ',
                  style: AppTypography.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                TextSpan(
                  text: '${first.value} ${first.unit}',
                  style: AppTypography.body.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (countLabel.isNotEmpty)
                  TextSpan(
                    text: countLabel,
                    style: AppTypography.body.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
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

/// Picks a pastel tile + icon foreground color for a test, keyed by its icon
/// category with a deterministic fallback rotation for unknown tests.
(Color, Color) pastelFor(IconData icon, String id) {
  switch (icon) {
    case Icons.water_drop_rounded:
      return (AppColors.accentMint, AppColors.onAccentMint);
    case Icons.bloodtype_rounded:
      return (AppColors.accentBlue, AppColors.onAccentBlue);
    case Icons.oil_barrel_rounded:
      return (AppColors.accentLavender, AppColors.onAccentLavender);
    case Icons.medical_information_rounded:
      return (AppColors.accentPeach, AppColors.onAccentPeach);
    case Icons.spa_rounded:
      return (AppColors.accentMint, AppColors.onAccentMint);
    case Icons.water_rounded:
      return (AppColors.accentBlue, AppColors.onAccentBlue);
    default:
      final pick = id.hashCode.abs() % 4;
      return switch (pick) {
        0 => (AppColors.accentMint, AppColors.onAccentMint),
        1 => (AppColors.accentBlue, AppColors.onAccentBlue),
        2 => (AppColors.accentLavender, AppColors.onAccentLavender),
        _ => (AppColors.accentPeach, AppColors.onAccentPeach),
      };
  }
}
