import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../../core/models/lab_record.dart';
import '../../core/state/app_state.dart';
import '../../core/utils/formatters.dart';
import '../details/test_details_screen.dart';
import '../shared/widgets/active_member_chip.dart';
import '../shared/widgets/empty_state.dart';
import '../timeline/timeline_record_card.dart';

/// Searchable, filterable archive of the selected person's laboratory tests.
/// Design follows the approved seasonal Timeline: the same pastel record card
/// and page header rhythm, but as a flat searchable list — no seasonal journey.
class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key});

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

enum _SortOrder { newest, oldest }

class _RecordsScreenState extends State<RecordsScreen> {
  final TextEditingController _searchC = TextEditingController();
  _SortOrder _sort = _SortOrder.newest;
  String? _labFilter;
  bool _hasSearched = false;

  @override
  void dispose() {
    _searchC.dispose();
    super.dispose();
  }

  List<LabRecord> _applyFilters(List<LabRecord> records) {
    var list = List<LabRecord>.of(records);
    final query = _searchC.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      list = list.where((r) {
        final searchable = <String>[
          r.title,
          r.laboratory,
          r.doctor,
          r.notes,
          ...r.results.map((res) => '${res.name} ${res.value} ${res.unit}'),
        ].join(' ').toLowerCase();
        return searchable.contains(query);
      }).toList();
    }
    if (_labFilter != null) {
      list = list.where((r) => r.laboratory == _labFilter).toList();
    }
    list.sort(
      (a, b) => _sort == _SortOrder.newest
          ? b.testDate.compareTo(a.testDate)
          : a.testDate.compareTo(b.testDate),
    );
    return list;
  }

  List<String> _labsOf(List<LabRecord> records) {
    final labs = <String>{};
    for (final r in records) {
      if (r.laboratory.isNotEmpty) labs.add(r.laboratory);
    }
    final sorted = labs.toList()..sort();
    return sorted;
  }

  void _clearFilters() {
    setState(() {
      _searchC.clear();
      _labFilter = null;
      _sort = _SortOrder.newest;
      _hasSearched = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final all = appState.activeRecords;
    final member = appState.activeMember;
    final labs = _labsOf(all);
    final filtered = _applyFilters(all);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                AppSpacing.s12,
                AppSpacing.screenPadding,
                0,
              ),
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
                      const ActiveMemberChip(compact: true),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s20),
                  Text('بایگانی آزمایش‌ها', style: AppTypography.headline),
                  const SizedBox(height: AppSpacing.s6),
                  Text(
                    member == null
                        ? 'جستجو و فیلتر آزمایش‌ها'
                        : 'پرونده «${member.name}» · جستجو، فیلتر آزمایشگاه و مرتب‌سازی',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textPrimary.withValues(alpha: 0.78),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  TextField(
                    controller: _searchC,
                    onChanged: (_) => setState(() => _hasSearched = true),
                    textAlign: TextAlign.right,
                    decoration: InputDecoration(
                      hintText: 'جست‌وجو در آزمایش‌ها...',
                      prefixIcon: _hasSearched
                          ? IconButton(
                              onPressed: _clearFilters,
                              icon: const Icon(Icons.close_rounded, size: 20),
                            )
                          : null,
                      suffixIcon: const Icon(Icons.search_rounded, size: 22),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: AppSpacing.s4),
                        _ArchiveChip(
                          label: 'جدیدترین',
                          selected: _sort == _SortOrder.newest,
                          onTap: () =>
                              setState(() => _sort = _SortOrder.newest),
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        _ArchiveChip(
                          label: 'قدیمی‌ترین',
                          selected: _sort == _SortOrder.oldest,
                          onTap: () =>
                              setState(() => _sort = _SortOrder.oldest),
                        ),
                        for (final lab in labs) ...[
                          const SizedBox(width: AppSpacing.s8),
                          _ArchiveChip(
                            label: lab,
                            selected: _labFilter == lab,
                            onTap: () => setState(() {
                              _labFilter = _labFilter == lab ? null : lab;
                            }),
                          ),
                        ],
                        const SizedBox(width: AppSpacing.s4),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s12),
            Expanded(child: _buildResults(context, all, filtered)),
          ],
        ),
      ),
    );
  }

  Widget _buildResults(
    BuildContext context,
    List<LabRecord> all,
    List<LabRecord> filtered,
  ) {
    if (all.isEmpty) {
      return const EmptyState(
        icon: Icons.folder_off_outlined,
        title: 'هنوز آزمایشی ثبت نشده است',
        subtitle: 'از دکمه «افزودن آزمایش» استفاده کنید.',
      );
    }
    if (filtered.isEmpty) {
      return EmptyState(
        icon: Icons.search_off_rounded,
        title: 'موردی یافت نشد',
        subtitle: 'عبارت یا فیلتر دیگری را امتحان کنید.',
        actionLabel: 'پاک‌کردن فیلترها',
        onAction: _clearFilters,
      );
    }
    final count = filtered.length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.s4,
        AppSpacing.screenPadding,
        AppSpacing.s32,
      ),
      children: [
        Text(
          '${toPersianDigits(count.toString())} آزمایش یافت شد',
          style: AppTypography.caption.copyWith(color: AppColors.textTertiary),
        ),
        const SizedBox(height: AppSpacing.s10),
        for (final record in filtered)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s12),
            child: TimelineRecordCard(
              record: record,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TestDetailsScreen(recordId: record.id),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Pill-shaped filter chip in the Archive's minimal pastel style: teal fill
/// when selected, soft surface with a hairline outline when not.
class _ArchiveChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ArchiveChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.surfaceVariant,
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s14,
            vertical: AppSpacing.s8,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            border: selected
                ? null
                : Border.all(color: AppColors.outline, width: 1),
          ),
          child: Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: selected ? AppColors.onPrimary : AppColors.textSecondary,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
