import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../../core/models/lab_record.dart';
import '../../core/state/app_state.dart';
import '../../core/utils/seasons.dart';
import '../details/test_details_screen.dart';
import '../shared/widgets/active_member_chip.dart';
import '../shared/widgets/empty_state.dart';
import 'timeline_season_section.dart';

/// The Timeline shows the selected person's tests as a connected journey
/// through the four Jalali seasons, newest year first.
class TimelineScreen extends StatelessWidget {
  const TimelineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final records = appState.activeRecords;
    final member = appState.activeMember;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                AppSpacing.s12,
                AppSpacing.screenPadding,
                0,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                        const ActiveMemberChip(),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s24),
                    Text(
                      'تاریخچه آزمایش‌ها',
                      style: AppTypography.headline.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s6),
                    Text(
                      member == null
                          ? 'یک عضو خانواده انتخاب کنید.'
                          : 'پرونده «${member.name}» · مسیر چهار فصل سال',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s20),
                  ],
                ),
              ),
            ),
            if (records.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.history_rounded,
                  title: 'هنوز آزمایشی ثبت نشده است',
                  subtitle: 'با دکمه «افزودن آزمایش» اولین سند را ثبت کنید.',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenPadding,
                  0,
                  AppSpacing.screenPadding,
                  AppSpacing.s40,
                ),
                sliver: SliverToBoxAdapter(
                  child: _buildSeasonJourney(context, records),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeasonJourney(BuildContext context, List<LabRecord> records) {
    final grouped = groupRecordsBySeason(records);
    final keys = displaySeasonKeys(grouped);
    final current = currentSeasonKey();

    final sections = <Widget>[
      for (final key in keys)
        TimelineSeasonSection(
          key: ValueKey(key),
          seasonKey: key,
          records: grouped[key] ?? const [],
          isCurrent: key == current,
          onTapRecord: (id) => _openDetails(context, id),
        ),
    ];

    // The journey Stack sits inside the section Rows, which are RTL: each
    // section's rail (holding the pastel marker) is the FIRST child, so it
    // lands on the RIGHT edge. Position the connector line on the right to
    // stay centered on the markers. Rail width is 26 → marker center is at
    // 13 from the right edge; line width 2.5 → right offset 11.75.
    return Stack(
      children: [
        Positioned(
          right: 11.75,
          top: 0,
          bottom: 0,
          child: Container(width: 2.5, color: AppColors.outlineStrong),
        ),
        Column(children: sections),
      ],
    );
  }

  void _openDetails(BuildContext context, String id) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => TestDetailsScreen(recordId: id)));
  }
}
