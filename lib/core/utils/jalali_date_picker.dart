import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import 'formatters.dart';
import 'jalali.dart';

/// Opens a dialog for picking a Jalali (Persian) date.
///
/// Returns the selected date as a Gregorian `DateTime` (local midnight) or
/// `null` if the user cancels.
Future<DateTime?> showJalaliDatePicker(
  BuildContext context, {
  DateTime? initial,
}) async {
  final now = DateTime.now();
  final init = initial ?? now;
  final j = dateToJalali(init);
  final currentYear = dateToJalali(now)[0];

  var year = j[0].clamp(currentYear - 120, currentYear + 1);
  var month = j[1].clamp(1, 12);
  var maxDay = jalaliMonthDays(year, month);
  var day = j[2].clamp(1, maxDay);

  return showDialog<DateTime>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        void refreshMax() {
          maxDay = jalaliMonthDays(year, month);
          if (day > maxDay) day = maxDay;
        }

        return AlertDialog(
          title: const Text('انتخاب تاریخ'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${persianMonthNames[month - 1]} ${toPersianDigits(year.toString())}',
                style: AppTypography.title,
              ),
              const SizedBox(height: AppSpacing.s16),
              Row(
                children: [
                  Expanded(
                    child: _Stepper(
                      label: 'روز',
                      value: toPersianDigits(day.toString()),
                      onDecrement: () {
                        setState(() {
                          day = day > 1 ? day - 1 : day;
                          refreshMax();
                        });
                      },
                      onIncrement: () {
                        setState(() {
                          day = day < maxDay ? day + 1 : day;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: _Stepper(
                      label: 'ماه',
                      value: toPersianDigits(month.toString()),
                      onDecrement: () {
                        setState(() {
                          month = month > 1 ? month - 1 : 12;
                          refreshMax();
                        });
                      },
                      onIncrement: () {
                        setState(() {
                          month = month < 12 ? month + 1 : 1;
                          refreshMax();
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: _Stepper(
                      label: 'سال',
                      value: toPersianDigits(year.toString()),
                      onDecrement: () {
                        setState(() {
                          if (year > currentYear - 120) year--;
                          refreshMax();
                        });
                      },
                      onIncrement: () {
                        setState(() {
                          if (year < currentYear + 1) year++;
                          refreshMax();
                        });
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(ctx).pop(jalaliToDateTime(year, month, day));
              },
              child: const Text('تأیید'),
            ),
          ],
        );
      },
    ),
  );
}

class _Stepper extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _Stepper({
    required this.label,
    required this.value,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: AppTypography.title.copyWith(color: AppColors.textPrimary),
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(label, style: AppTypography.caption),
          const SizedBox(height: AppSpacing.s4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: onIncrement,
                icon: const Icon(
                  Icons.add_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
                visualDensity: VisualDensity.compact,
              ),
              IconButton(
                onPressed: onDecrement,
                icon: const Icon(
                  Icons.remove_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
