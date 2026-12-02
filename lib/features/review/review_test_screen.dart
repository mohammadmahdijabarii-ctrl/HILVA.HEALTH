import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../../app/messenger.dart';
import '../../core/models/lab_record.dart';
import '../../core/models/lab_result.dart';
import '../../core/models/record_source.dart';
import '../../core/state/app_state.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/jalali_date_picker.dart';
import '../shared/widgets/dialogs.dart';
import '../shared/widgets/hilva_button.dart';
import '../shared/widgets/source_preview.dart';

/// Review and confirm a laboratory record before it is saved.
///
/// For a new record, pass [source]. For editing an existing record, pass
/// [existing]. Either may be omitted in the other case.
class ReviewTestScreen extends StatefulWidget {
  final RecordSource? source;
  final LabRecord? existing;

  const ReviewTestScreen({super.key, this.source, this.existing});

  @override
  State<ReviewTestScreen> createState() => _ReviewTestScreenState();
}

class _ReviewTestScreenState extends State<ReviewTestScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleC;
  late final TextEditingController _labC;
  late final TextEditingController _doctorC;
  late final TextEditingController _notesC;

  late DateTime _date;
  late List<_ResultRowControllers> _rows;

  bool _dirty = false;
  bool _saving = false;

  bool get _isNew => widget.existing == null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleC = TextEditingController(text: existing?.title ?? '');
    _labC = TextEditingController(text: existing?.laboratory ?? '');
    _doctorC = TextEditingController(text: existing?.doctor ?? '');
    _notesC = TextEditingController(text: existing?.notes ?? '');
    _date = existing?.testDate ?? DateTime.now();
    _rows = (existing?.results ?? [])
        .map(_ResultRowControllers.fromResult)
        .toList();
  }

  @override
  void dispose() {
    _titleC.dispose();
    _labC.dispose();
    _doctorC.dispose();
    _notesC.dispose();
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  void _markDirty() => setState(() => _dirty = true);

  void _addRow() {
    setState(() {
      _rows.add(_ResultRowControllers.empty());
      _dirty = true;
    });
  }

  void _removeRow(int index) {
    setState(() {
      _rows[index].dispose();
      _rows.removeAt(index);
      _dirty = true;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showJalaliDatePicker(context, initial: _date);
    if (picked == null) return;
    setState(() {
      _date = picked;
      _dirty = true;
    });
  }

  List<LabResult> _collectResults() {
    return _rows
        .map(
          (r) => LabResult(
            name: r.name.text.trim(),
            value: r.value.text.trim(),
            unit: r.unit.text.trim(),
            referenceRange: r.reference.text.trim(),
          ),
        )
        .toList();
  }

  Future<void> _save() async {
    final title = _titleC.text.trim();
    if (title.isEmpty) {
      showMessage(context, 'عنوان آزمایش الزامی است');
      return;
    }
    setState(() => _saving = true);

    final appState = context.read<AppState>();
    final results = _collectResults();
    final draft = LabRecord(
      id: widget.existing?.id ?? '',
      memberId: widget.existing?.memberId ?? appState.activeMemberId ?? '',
      title: title,
      testDate: _date,
      laboratory: _labC.text.trim(),
      doctor: _doctorC.text.trim(),
      notes: _notesC.text.trim(),
      results: results,
      source: widget.existing?.source ?? widget.source,
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
    );

    if (_isNew) {
      await appState.addRecord(draft);
    } else {
      await appState.updateRecord(draft);
    }
    if (!mounted) return;
    showGlobalMessage(_isNew ? 'آزمایش ذخیره شد' : 'تغییرات ذخیره شد');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final leave = await confirmDialog(
          context,
          title: 'خروج بدون ذخیره؟',
          message: 'تغییرات ذخیره‌نشده از بین خواهد رفت.',
          confirmLabel: 'خروج',
        );
        if (leave && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(_isNew ? 'ثبت آزمایش' : 'ویرایش آزمایش')),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.only(
              left: AppSpacing.screenPadding,
              right: AppSpacing.screenPadding,
              bottom: AppSpacing.s24,
            ),
            children: [
              if (widget.source != null) ...[
                Text('مستند اصلی', style: AppTypography.label),
                const SizedBox(height: AppSpacing.s8),
                SourcePreview(source: widget.source!),
                const SizedBox(height: AppSpacing.s20),
              ],
              _SectionLabel('مشخصات آزمایش'),
              const SizedBox(height: AppSpacing.s10),
              TextFormField(
                controller: _titleC,
                onChanged: (_) => _markDirty(),
                textAlign: TextAlign.right,
                decoration: const InputDecoration(
                  labelText: 'عنوان آزمایش',
                  hintText: 'مثلاً آزمایش قند خون',
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'تاریخ انجام آزمایش',
                    suffixIcon: Icon(
                      Icons.calendar_month_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  child: Text(
                    formatJalaliFull(_date),
                    style: AppTypography.body,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              TextFormField(
                controller: _labC,
                onChanged: (_) => _markDirty(),
                textAlign: TextAlign.right,
                decoration: const InputDecoration(
                  labelText: 'آزمایشگاه',
                  hintText: 'مثلاً آزمایشگاه پارس',
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              TextFormField(
                controller: _doctorC,
                onChanged: (_) => _markDirty(),
                textAlign: TextAlign.right,
                decoration: const InputDecoration(labelText: 'پزشک (اختیاری)'),
              ),
              const SizedBox(height: AppSpacing.s12),
              TextFormField(
                controller: _notesC,
                onChanged: (_) => _markDirty(),
                textAlign: TextAlign.right,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'یادداشت (اختیاری)',
                ),
              ),
              const SizedBox(height: AppSpacing.s24),
              Row(
                children: [
                  Text('نتایج آزمایش', style: AppTypography.label),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: _addRow,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('افزودن ردیف'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s8),
              for (int i = 0; i < _rows.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                  child: _ResultRowEditor(
                    controllers: _rows[i],
                    index: i,
                    onChanged: _markDirty,
                    onRemove: () => _removeRow(i),
                  ),
                ),
              if (_rows.isEmpty)
                Container(
                  padding: const EdgeInsets.all(AppSpacing.s16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusMedium,
                    ),
                  ),
                  child: Text(
                    'هنوز نتیجه‌ای ثبت نشده است.',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              if (_isNew) ...[
                const SizedBox(height: AppSpacing.s8),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.s14),
                  decoration: BoxDecoration(
                    color: AppColors.infoContainer,
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusMedium,
                    ),
                  ),
                  child: Text(
                    'در این نسخه نمایشی، مقادیر از داده نمونه پیشنهاد می‌شوند و می‌توانید آن‌ها را ویرایش کنید. هیچ استخراج خودکاری یا تحلیل پزشکی انجام نشده است.',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.onInfoContainer,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.s8,
              AppSpacing.screenPadding,
              AppSpacing.s12,
            ),
            child: Row(
              children: [
                Expanded(
                  child: HilvaButton(
                    label: 'انصراف',
                    variant: HilvaButtonVariant.secondary,
                    onPressed: () {
                      if (_dirty) {
                        confirmDialog(
                          context,
                          title: 'خروج بدون ذخیره؟',
                          message: 'تغییرات ذخیره‌نشده از بین خواهد رفت.',
                          confirmLabel: 'خروج',
                        ).then((leave) {
                          if (leave == true && context.mounted) {
                            Navigator.of(context).pop();
                          }
                        });
                      } else {
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: HilvaButton(
                    label: _isNew ? 'تأیید و ذخیره' : 'ذخیره تغییرات',
                    icon: Icons.check_rounded,
                    loading: _saving,
                    onPressed: _save,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text, style: AppTypography.label);
  }
}

class _ResultRowControllers {
  final TextEditingController name;
  final TextEditingController value;
  final TextEditingController unit;
  final TextEditingController reference;

  _ResultRowControllers({
    required this.name,
    required this.value,
    required this.unit,
    required this.reference,
  });

  factory _ResultRowControllers.empty() => _ResultRowControllers(
    name: TextEditingController(),
    value: TextEditingController(),
    unit: TextEditingController(),
    reference: TextEditingController(),
  );

  factory _ResultRowControllers.fromResult(LabResult r) =>
      _ResultRowControllers(
        name: TextEditingController(text: r.name),
        value: TextEditingController(text: r.value),
        unit: TextEditingController(text: r.unit),
        reference: TextEditingController(text: r.referenceRange),
      );

  void dispose() {
    name.dispose();
    value.dispose();
    unit.dispose();
    reference.dispose();
  }
}

class _ResultRowEditor extends StatelessWidget {
  final _ResultRowControllers controllers;
  final int index;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  const _ResultRowEditor({
    required this.controllers,
    required this.index,
    required this.onChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'ردیف ${toPersianDigits((index + 1).toString())}',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: onRemove,
                visualDensity: VisualDensity.compact,
                tooltip: 'حذف ردیف',
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 20,
                  color: AppColors.critical,
                ),
              ),
            ],
          ),
          TextFormField(
            controller: controllers.name,
            onChanged: (_) => onChanged(),
            textAlign: TextAlign.right,
            decoration: const InputDecoration(
              labelText: 'نام پارامتر',
              isDense: true,
            ),
          ),
          const SizedBox(height: AppSpacing.s10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: TextFormField(
                  controller: controllers.value,
                  onChanged: (_) => onChanged(),
                  textAlign: TextAlign.right,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'مقدار',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s10),
              Expanded(
                flex: 2,
                child: TextFormField(
                  controller: controllers.unit,
                  onChanged: (_) => onChanged(),
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(
                    labelText: 'واحد',
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s10),
          TextFormField(
            controller: controllers.reference,
            onChanged: (_) => onChanged(),
            textAlign: TextAlign.right,
            decoration: const InputDecoration(
              labelText: 'محدوده مرجع',
              hintText: 'مثلاً ۷۰–۹۹',
              isDense: true,
            ),
          ),
        ],
      ),
    );
  }
}
