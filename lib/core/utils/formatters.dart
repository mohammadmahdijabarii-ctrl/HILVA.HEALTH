import 'jalali.dart';

/// Replaces ASCII digits with Persian digits.
String toPersianDigits(String input) {
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    final ch = String.fromCharCode(rune);
    final code = rune;
    if (code >= 0x30 && code <= 0x39) {
      buffer.write(persian[code - 0x30]);
    } else {
      buffer.write(ch);
    }
  }
  return buffer.toString();
}

/// Returns a human-readable Persian date like «۱ آبان ۱۴۰۵».
String formatJalaliDate(DateTime date) {
  final j = dateToJalali(date);
  return '${toPersianDigits(j[2].toString())} ${persianMonthNames[j[1] - 1]} ${toPersianDigits(j[0].toString())}';
}

/// Returns a medium Persian date like «آبان ۱۴۰۵» (for section headers).
String formatJalaliMonthYear(DateTime date) {
  final j = dateToJalali(date);
  return '${persianMonthNames[j[1] - 1]} ${toPersianDigits(j[0].toString())}';
}

/// Returns a full Persian date with weekday like «چهارشنبه ۱ آبان ۱۴۰۵».
String formatJalaliFull(DateTime date) {
  final weekday = persianWeekdayNames[(date.weekday % 7)];
  return '$weekday ${formatJalaliDate(date)}';
}

/// Groups a record date into a friendly timeline heading.
String timelineGroupLabel(DateTime date, {DateTime? now}) {
  final today = _dateOnly(now ?? DateTime.now());
  final target = _dateOnly(date);
  final diff = today.difference(target).inDays;
  if (diff == 0) return 'امروز';
  if (diff == 1) return 'دیروز';
  if (diff > 1 && diff <= 7) return 'این هفته';
  if (diff > 7 && diff <= 30) return 'این ماه';
  return formatJalaliMonthYear(date);
}

DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

/// Numbers in Persian for record counts etc.
String faNumber(num value) => toPersianDigits(value.toString());
