/// Jalali (Persian) calendar conversion and formatting utilities.
///
/// Conversions implement the table-based Jalaali algorithm from jalaali-js
/// (breaks/33-year cycle), which matches the official Persian calendar.
library;

/// Persian month names, 1-indexed.
const List<String> persianMonthNames = [
  'فروردین',
  'اردیبهشت',
  'خرداد',
  'تیر',
  'مرداد',
  'شهریور',
  'مهر',
  'آبان',
  'آذر',
  'دی',
  'بهمن',
  'اسفند',
];

const List<String> persianWeekdayNames = [
  'شنبه',
  'یکشنبه',
  'دوشنبه',
  'سه‌شنبه',
  'چهارشنبه',
  'پنجشنبه',
  'جمعه',
];

const List<int> _breaks = [
  -61,
  9,
  38,
  199,
  426,
  686,
  756,
  818,
  1111,
  1181,
  1210,
  1635,
  2060,
  2097,
  2192,
  2262,
  2324,
  2394,
  2456,
  3178,
];

/// Integer division truncating toward zero (mirrors JavaScript `~~`).
int _div(int a, int b) {
  if (a == 0) return 0;
  final q = a.abs() ~/ b.abs();
  return ((a < 0) ^ (b < 0)) ? -q : q;
}

/// Remainder with the same sign convention as JavaScript `%` (truncated).
int _mod(int a, int b) => a - _div(a, b) * b;

int _g2d(int gy, int gm, int gd) {
  var d =
      _div((gy + _div(gm - 8, 6) + 100100) * 1461, 4) +
      _div(153 * _mod(gm + 9, 12) + 2, 5) +
      gd -
      34840408;
  d = d - _div(_div(gy + 100100 + _div(gm - 8, 6), 100) * 3, 4) + 752;
  return d;
}

List<int> _d2g(int jdn) {
  var j = 4 * jdn + 139361631;
  j = j + _div(_div(4 * jdn + 183187720, 146097) * 3, 4) * 4 - 3908;
  final i = _div(_mod(j, 1461), 4) * 5 + 308;
  final gd = _div(_mod(i, 153), 5) + 1;
  final gm = _mod(_div(i, 153), 12) + 1;
  final gy = _div(j, 1461) - 100100 + _div(8 - gm, 6);
  return [gy, gm, gd];
}

/// Returns (leap, gy, march) for a Jalali year.
(int, int, int) _jalCal(int jy, {bool withoutLeap = false}) {
  final bl = _breaks.length;
  var gy = jy + 621;
  var leapJ = -14;
  var jp = _breaks[0];
  var jump = 0;
  for (var i = 1; i < bl; i++) {
    final jm = _breaks[i];
    jump = jm - jp;
    if (jy < jm) break;
    leapJ = leapJ + _div(jump, 33) * 8 + _div(_mod(jump, 33), 4);
    jp = jm;
  }
  final n0 = jy - jp;
  var n = n0;
  leapJ = leapJ + _div(n, 33) * 8 + _div(_mod(n, 33) + 3, 4);
  if (_mod(jump, 33) == 4 && jump - n == 4) leapJ += 1;

  final leapG = _div(gy, 4) - _div((_div(gy, 100) + 1) * 3, 4) - 150;
  final march = 20 + leapJ - leapG;

  if (withoutLeap) return (0, gy, march);

  if (jump - n < 6) {
    n = n - jump + _div(jump + 4, 33) * 33;
  }
  var leap = _mod(_mod(n + 1, 33) - 1, 4);
  if (leap == -1) leap = 4;
  return (leap, gy, march);
}

int _j2d(int jy, int jm, int jd) {
  final r = _jalCal(jy, withoutLeap: true);
  return _g2d(r.$2, 3, r.$3) + (jm - 1) * 31 - _div(jm, 7) * (jm - 7) + jd - 1;
}

List<int> _d2j(int jdn) {
  final g = _d2g(jdn);
  final gy = g[0];
  var jy = gy - 621;
  final r = _jalCal(jy);
  final jdn1f = _g2d(gy, 3, r.$3);
  var k = jdn - jdn1f;
  if (k >= 0) {
    if (k <= 185) {
      final jm = 1 + _div(k, 31);
      final jd = _mod(k, 31) + 1;
      return [jy, jm, jd];
    }
    k -= 186;
  } else {
    jy -= 1;
    k += 179;
    if (r.$1 == 1) k += 1;
  }
  final jm = 7 + _div(k, 30);
  final jd = _mod(k, 30) + 1;
  return [jy, jm, jd];
}

/// Converts a Gregorian date to Jalali, returning [year, month, day].
List<int> gregorianToJalali(int gy, int gm, int gd) {
  return _d2j(_g2d(gy, gm, gd));
}

/// Converts a Jalali date to Gregorian, returning [year, month, day].
List<int> jalaliToGregorian(int jy, int jm, int jd) {
  return _d2g(_j2d(jy, jm, jd));
}

/// Splits a [DateTime] into its Jalali [year, month, day].
List<int> dateToJalali(DateTime date) {
  return gregorianToJalali(date.year, date.month, date.day);
}

bool _isLeapJalali(int jy) {
  return _jalCal(jy).$1 == 0;
}

/// Number of days in the given Jalali [month] of [year].
int jalaliMonthDays(int year, int month) {
  if (month <= 6) return 31;
  if (month <= 11) return 30;
  return _isLeapJalali(year) ? 30 : 29;
}

/// Builds a `DateTime` from a validated Jalali date using local midnight.
DateTime jalaliToDateTime(int jy, int jm, int jd) {
  final g = jalaliToGregorian(jy, jm, jd);
  return DateTime(g[0], g[1], g[2]);
}
