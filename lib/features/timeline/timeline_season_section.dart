import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../../core/models/lab_record.dart' show LabRecord;
import '../../core/utils/formatters.dart';
import '../../core/utils/seasons.dart';
import 'timeline_record_card.dart';

/// Pastel + icon identity for a season.
(Color, Color, IconData) _seasonVisuals(JalaliSeason season) {
  return switch (season) {
    JalaliSeason.spring => (
      AppColors.accentMint,
      AppColors.onAccentMint,
      Icons.spa_rounded,
    ),
    JalaliSeason.summer => (
      AppColors.accentBlue,
      AppColors.onAccentBlue,
      Icons.wb_sunny_rounded,
    ),
    JalaliSeason.autumn => (
      AppColors.accentPeach,
      AppColors.onAccentPeach,
      Icons.eco_rounded,
    ),
    JalaliSeason.winter => (
      AppColors.accentLavender,
      AppColors.onAccentLavender,
      Icons.ac_unit_rounded,
    ),
  };
}

/// One collapsible season on the Timeline: a connected rail marker on the left
/// and a card with the season header + (optionally expanded) records.
class TimelineSeasonSection extends StatefulWidget {
  final SeasonKey seasonKey;
  final List<LabRecord> records;
  final bool isCurrent;
  final void Function(String recordId) onTapRecord;

  const TimelineSeasonSection({
    super.key,
    required this.seasonKey,
    required this.records,
    required this.isCurrent,
    required this.onTapRecord,
  });

  @override
  State<TimelineSeasonSection> createState() => _TimelineSeasonSectionState();
}

class _TimelineSeasonSectionState extends State<TimelineSeasonSection> {
  late bool _expanded = widget.isCurrent;

  void _toggle() => setState(() => _expanded = !_expanded);

  @override
  Widget build(BuildContext context) {
    final (accent, onAccent, icon) = _seasonVisuals(widget.seasonKey.season);
    final hasRecords = widget.records.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Rail(accent: accent, onAccent: onAccent, icon: icon),
          const SizedBox(width: AppSpacing.s12),
          Expanded(child: _buildCard(context, accent, onAccent, hasRecords)),
        ],
      ),
    );
  }

  Widget _buildCard(
    BuildContext context,
    Color accent,
    Color onAccent,
    bool hasRecords,
  ) {
    final isCurrent = widget.isCurrent;
    final cardTint = Color.alphaBlend(
      accent.withValues(alpha: isCurrent ? 0.14 : 0.07),
      AppColors.surface,
    );
    final borderColor = isCurrent
        ? Color.alphaBlend(onAccent.withValues(alpha: 0.4), AppColors.outline)
        : AppColors.outline;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: cardTint,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(
            season: widget.seasonKey.season,
            year: widget.seasonKey.year,
            isCurrent: isCurrent,
            isExpanded: _expanded,
            recordCount: widget.records.length,
            onTap: _toggle,
            accent: accent,
            onAccent: onAccent,
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity),
            secondChild: hasRecords
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.s14,
                      0,
                      AppSpacing.s14,
                      AppSpacing.s14,
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < widget.records.length; i++) ...[
                          if (i > 0) const SizedBox(height: AppSpacing.s10),
                          TimelineRecordCard(
                            record: widget.records[i],
                            onTap: () =>
                                widget.onTapRecord(widget.records[i].id),
                          ),
                        ],
                      ],
                    ),
                  )
                : _SeasonEmpty(
                    season: widget.seasonKey.season.label,
                    accent: accent,
                    onAccent: onAccent,
                  ),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: AppSpacing.durationCalm,
            firstCurve: Curves.easeOut,
            secondCurve: Curves.easeOut,
          ),
        ],
      ),
    );
  }
}

/// The vertical rail holding the pastel marker dot. The long connector line is
/// drawn once by the enclosing timeline [Stack]; this only places the dot.
class _Rail extends StatelessWidget {
  final Color accent;
  final Color onAccent;
  final IconData icon;

  const _Rail({
    required this.accent,
    required this.onAccent,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 26,
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: accent,
              shape: BoxShape.circle,
              border: Border.all(color: onAccent.withValues(alpha: 0.35)),
            ),
            child: Icon(icon, size: 14, color: onAccent),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final JalaliSeason season;
  final int year;
  final bool isCurrent;
  final bool isExpanded;
  final int recordCount;
  final VoidCallback onTap;
  final Color accent;
  final Color onAccent;

  const _Header({
    required this.season,
    required this.year,
    required this.isCurrent,
    required this.isExpanded,
    required this.recordCount,
    required this.onTap,
    required this.accent,
    required this.onAccent,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s14,
          AppSpacing.s12,
          AppSpacing.s14,
          AppSpacing.s12,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        season.label,
                        style: AppTypography.titleMedium.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Color.alphaBlend(
                            accent.withValues(alpha: 0.5),
                            AppColors.surface,
                          ),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusPill,
                          ),
                        ),
                        child: Text(
                          toPersianDigits(year.toString()),
                          style: AppTypography.label.copyWith(
                            color: onAccent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (isCurrent) ...[
                        const SizedBox(width: AppSpacing.s6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusPill,
                            ),
                          ),
                          child: Text(
                            'الان',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s6),
                  Text(
                    season.monthNames.join(' · '),
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: Color.alphaBlend(
                      accent.withValues(alpha: isExpanded ? 0.4 : 0.2),
                      AppColors.surface,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isExpanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    size: 20,
                    color: onAccent,
                  ),
                ),
                if (recordCount > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${toPersianDigits(recordCount.toString())} آزمایش',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SeasonEmpty extends StatelessWidget {
  final String season;
  final Color accent;
  final Color onAccent;

  const _SeasonEmpty({
    required this.season,
    required this.accent,
    required this.onAccent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.s14,
        0,
        AppSpacing.s14,
        AppSpacing.s14,
      ),
      padding: const EdgeInsets.all(AppSpacing.s14),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          accent.withValues(alpha: 0.5),
          AppColors.surface,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        border: Border.all(
          color: Color.alphaBlend(
            onAccent.withValues(alpha: 0.25),
            AppColors.outline,
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Color.alphaBlend(
                accent.withValues(alpha: 0.7),
                AppColors.surface,
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.inbox_rounded, size: 20, color: onAccent),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'در فصل $season آزمایشی ثبت نشده است',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'با دکمه «افزودن آزمایش» اولین سند را ثبت کنید.',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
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
