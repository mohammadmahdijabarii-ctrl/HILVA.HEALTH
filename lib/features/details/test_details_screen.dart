import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../../app/theme/result_tone.dart';
import '../../core/models/lab_record.dart';
import '../../core/models/lab_result.dart';
import '../../core/models/record_source.dart';
import '../../core/state/app_state.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/result_categories.dart';
import '../../core/utils/source_loader.dart';
import '../review/review_test_screen.dart';
import '../shared/widgets/dialogs.dart';
import '../shared/widgets/record_card.dart' show testIconFor;
import '../timeline/timeline_record_card.dart' show pastelFor;

/// Professional laboratory test details screen.
class TestDetailsScreen extends StatefulWidget {
  final String recordId;
  const TestDetailsScreen({super.key, required this.recordId});

  @override
  State<TestDetailsScreen> createState() => _TestDetailsScreenState();
}

class _TestDetailsScreenState extends State<TestDetailsScreen> {
  Future<void> _edit(LabRecord record) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ReviewTestScreen(existing: record)),
    );
  }

  Future<void> _delete(LabRecord record) async {
    final ok = await confirmDialog(
      context,
      title: 'حذف آزمایش؟',
      message: '«${record.title}» به‌همراه نتایج و مستند آن حذف خواهد شد.',
      confirmLabel: 'حذف',
      destructive: true,
    );
    if (!ok || !mounted) return;
    await context.read<AppState>().deleteRecord(record.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final record = appState.recordById(widget.recordId);
    if (record == null) {
      return const Scaffold(body: SizedBox.shrink());
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(record.title),
        actions: [
          IconButton(
            onPressed: () => _edit(record),
            tooltip: 'ویرایش',
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            onPressed: () => _delete(record),
            tooltip: 'حذف',
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.critical,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          AppSpacing.s8,
          AppSpacing.screenPadding,
          AppSpacing.s40,
        ),
        children: [
          _SummaryCard(record: record),
          const SizedBox(height: AppSpacing.s24),
          if (record.results.isEmpty) ...[
            Text('نتایج آزمایش', style: AppTypography.label),
            const SizedBox(height: AppSpacing.s10),
            Container(
              padding: const EdgeInsets.all(AppSpacing.s16),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
              ),
              child: Text(
                'نتیجه‌ای ثبت نشده است.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ] else ...[
            Row(
              children: [
                Text('نتایج آزمایش', style: AppTypography.label),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                  child: Text(
                    '${toPersianDigits(record.results.length.toString())} نتیجه',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s10),
            _CategoryList(results: record.results),
          ],
          _ExtraSection(record: record),
          if (record.source != null) ...[
            const SizedBox(height: AppSpacing.s24),
            Text('مستند اصلی', style: AppTypography.label),
            const SizedBox(height: AppSpacing.s10),
            _SourceSection(source: record.source!),
          ],
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final LabRecord record;
  const _SummaryCard({required this.record});

  @override
  Widget build(BuildContext context) {
    final icon = testIconFor(record.title);
    final (tileColor, iconColor) = pastelFor(icon, record.id);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: tileColor,
                  borderRadius: BorderRadius.all(Radius.circular(13)),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.title,
                      style: AppTypography.title.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatJalaliFull(record.testDate),
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (record.laboratory.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s16),
            const Divider(),
            const SizedBox(height: AppSpacing.s12),
            _MetaRow(
              icon: Icons.business_rounded,
              label: 'آزمایشگاه',
              value: record.laboratory,
            ),
          ],
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _MetaRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textTertiary),
          const SizedBox(width: AppSpacing.s10),
          Text(label, style: AppTypography.bodySmall),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.left,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Groups a record's results into collapsible category cards. The first
/// category containing results is expanded by default; the rest are collapsed.
class _CategoryList extends StatefulWidget {
  final List<LabResult> results;
  const _CategoryList({required this.results});

  @override
  State<_CategoryList> createState() => _CategoryListState();
}

class _CategoryListState extends State<_CategoryList> {
  final Set<ResultCategory> _expanded = {};

  @override
  void initState() {
    super.initState();
    // Default: expand the first non-empty category, collapse the others.
    final grouped = groupByCategory(widget.results);
    final categories = orderedCategories(grouped);
    if (categories.isNotEmpty) _expanded.add(categories.first);
  }

  void _toggle(ResultCategory category) {
    setState(() {
      if (!_expanded.remove(category)) _expanded.add(category);
    });
  }

  @override
  Widget build(BuildContext context) {
    final grouped = groupByCategory(widget.results);
    final categories = orderedCategories(grouped);
    return Column(
      children: [
        for (final category in categories) ...[
          _CategoryCard(
            category: category,
            results: grouped[category]!,
            expanded: _expanded.contains(category),
            onToggle: () => _toggle(category),
          ),
          const SizedBox(height: AppSpacing.s10),
        ],
      ],
    );
  }
}

/// A single collapsible category card: Persian label + count + chevron, with
/// the category's result tiles revealed when expanded.
class _CategoryCard extends StatelessWidget {
  final ResultCategory category;
  final List<LabResult> results;
  final bool expanded;
  final VoidCallback onToggle;

  const _CategoryCard({
    required this.category,
    required this.results,
    required this.expanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.cardPadding,
            vertical: AppSpacing.s12,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
            border: Border.all(color: AppColors.outline, width: 1),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(
                    Icons.folder_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.s10),
                  Expanded(
                    child: Text(
                      category.label,
                      style: AppTypography.titleSmall.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    toPersianDigits(results.length.toString()),
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s6),
                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textTertiary,
                  ),
                ],
              ),
              AnimatedSize(
                duration: AppSpacing.durationFast,
                curve: Curves.easeOutCubic,
                child: expanded
                    ? Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.s12),
                        child: Column(
                          children: [
                            for (final result in results) ...[
                              _ResultTile(result: result),
                              const SizedBox(height: AppSpacing.s10),
                            ],
                          ],
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultTile extends StatefulWidget {
  final LabResult result;
  const _ResultTile({required this.result});

  @override
  State<_ResultTile> createState() => _ResultTileState();
}

class _ResultTileState extends State<_ResultTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final tone = classifyResult(result);

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      child: InkWell(
        onTap: () => setState(() => _expanded = !_expanded),
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
            border: Border.all(
              color: tone == ResultTone.outOfRange
                  ? AppColors.warning
                  : AppColors.outline,
            ),
            color: tone == ResultTone.outOfRange
                ? AppColors.warningContainer
                : AppColors.surface,
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      result.name,
                      style: AppTypography.titleSmall.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  if (tone == ResultTone.outOfRange)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warning,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusPill,
                        ),
                      ),
                      child: Text(
                        'خارج از محدوده',
                        style: AppTypography.caption.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.s8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    result.value,
                    style: AppTypography.metricValue.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (result.unit.isNotEmpty) ...[
                    const SizedBox(width: 4),
                    Text(result.unit, style: AppTypography.bodySmall),
                  ],
                  const Spacer(),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textTertiary,
                  ),
                ],
              ),
              AnimatedSize(
                duration: AppSpacing.durationFast,
                curve: Curves.easeOutCubic,
                child: _expanded
                    ? Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.s12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (result.referenceRange.isNotEmpty)
                              _DetailLine(
                                label: 'محدوده مرجع: ',
                                value: result.referenceRange,
                              ),
                            if (tone == ResultTone.outOfRange)
                              _DetailLine(
                                label: '',
                                value: outOfRangeLabel(),
                                highlight: true,
                              ),
                            _DetailLine(
                              label: '',
                              value: 'این برچسب فقط بر پایه محدوده مرجع درج شده و تشخیص پزشکی نیست.',
                            ),
                          ],
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;
  const _DetailLine({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s4),
      child: Text.rich(
        TextSpan(
          children: [
            if (label.isNotEmpty)
              TextSpan(text: label, style: AppTypography.bodySmall),
            TextSpan(
              text: value,
              style: AppTypography.bodySmall.copyWith(
                color: highlight
                    ? AppColors.onWarningContainer
                    : AppColors.textSecondary,
                fontWeight: highlight ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExtraSection extends StatelessWidget {
  final LabRecord record;
  const _ExtraSection({required this.record});

  @override
  Widget build(BuildContext context) {
    final hasDoctor = record.doctor.isNotEmpty;
    final hasNotes = record.notes.isNotEmpty;
    if (!hasDoctor && !hasNotes) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('اطلاعات تکمیلی', style: AppTypography.label),
          const SizedBox(height: AppSpacing.s10),
          Container(
            padding: const EdgeInsets.all(AppSpacing.s16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
              border: Border.all(color: AppColors.outline),
            ),
            child: Column(
              children: [
                if (hasDoctor)
                  _MetaRow(
                    icon: Icons.local_hospital_rounded,
                    label: 'پزشک',
                    value: record.doctor,
                  ),
                if (hasNotes)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.s6),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        record.notes,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.s10),
                const Divider(),
                const SizedBox(height: AppSpacing.s10),
                _MetaRow(
                  icon: Icons.schedule_rounded,
                  label: 'ثبت شده در',
                  value: formatJalaliDate(record.createdAt),
                ),
                _MetaRow(
                  icon: Icons.info_outline_rounded,
                  label: 'منبع',
                  value: _sourceTypeLabel(record.source),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _sourceTypeLabel(RecordSource? source) {
    if (source == null) return 'ثبت دستی';
    return switch (source.type) {
      RecordSourceType.photo => 'عکس دوربین',
      RecordSourceType.image => 'عکس گالری',
      RecordSourceType.pdf => 'سند PDF',
      RecordSourceType.link => 'پیوند بیرونی',
    };
  }
}

class _SourceSection extends StatelessWidget {
  final RecordSource source;
  const _SourceSection({required this.source});

  @override
  Widget build(BuildContext context) {
    final icon = switch (source.type) {
      RecordSourceType.photo ||
      RecordSourceType.image => Icons.assignment_rounded,
      RecordSourceType.pdf => Icons.picture_as_pdf_rounded,
      RecordSourceType.link => Icons.open_in_new_rounded,
    };

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _open(context),
        icon: Icon(icon, size: 18),
        label: const Text('مشاهده اصل آزمایش'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.outlineStrong),
          backgroundColor: AppColors.surface,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          ),
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context) async {
    switch (source.type) {
      case RecordSourceType.photo:
      case RecordSourceType.image:
        await _openFull(context);
        break;
      case RecordSourceType.link:
        await _openLink(context);
        break;
      case RecordSourceType.pdf:
        if (context.mounted) {
          showMessage(
            context,
            'نمایش کامل PDF در این نسخه نمایشی پشتیبانی نمی‌شود؛ فایل انتخاب‌شده ثبت شده است.',
          );
        }
        break;
    }
  }

  Future<void> _openFull(BuildContext context) async {
    final bytes = await loadSourceBytes(source);
    if (bytes == null) {
      if (context.mounted) showMessage(context, 'فایل اصلی در دسترس نیست');
      return;
    }
    if (!context.mounted) return;
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => _FullImagePage(bytes: bytes)));
  }

  Future<void> _openLink(BuildContext context) async {
    final url = source.url;
    if (url == null) return;
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    }
  }
}

class _FullImagePage extends StatelessWidget {
  final Uint8List bytes;
  const _FullImagePage({required this.bytes});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('مشاهده سند'),
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.8,
          maxScale: 5,
          child: Image.memory(bytes, fit: BoxFit.contain),
        ),
      ),
    );
  }
}
