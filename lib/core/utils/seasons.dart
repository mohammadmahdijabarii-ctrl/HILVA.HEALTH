import '../models/lab_record.dart';
import 'jalali.dart';

/// The four connected Jalali seasons.
enum JalaliSeason {
  spring,
  summer,
  autumn,
  winter;

  /// Maps a Jalali month (1–12) to its season.
  /// بهار: فروردین–خرداد (1–3) · تابستان: تیر–شهریور (4–6)
  /// پاییز: مهر–آذر (7–9) · زمستان: دی–اسفند (10–12)
  static JalaliSeason fromMonth(int month) {
    if (month >= 1 && month <= 3) return JalaliSeason.spring;
    if (month >= 4 && month <= 6) return JalaliSeason.summer;
    if (month >= 7 && month <= 9) return JalaliSeason.autumn;
    return JalaliSeason.winter;
  }

  /// Season name in Persian.
  String get label => switch (this) {
    JalaliSeason.spring => 'بهار',
    JalaliSeason.summer => 'تابستان',
    JalaliSeason.autumn => 'پاییز',
    JalaliSeason.winter => 'زمستان',
  };

  /// The three Jalali months that make up this season, in order.
  List<String> get monthNames => switch (this) {
    JalaliSeason.spring => ['فروردین', 'اردیبهشت', 'خرداد'],
    JalaliSeason.summer => ['تیر', 'مرداد', 'شهریور'],
    JalaliSeason.autumn => ['مهر', 'آبان', 'آذر'],
    JalaliSeason.winter => ['دی', 'بهمن', 'اسفند'],
  };
}

/// Identifies a specific season within a specific Jalali year.
class SeasonKey implements Comparable<SeasonKey> {
  final int year;
  final JalaliSeason season;

  const SeasonKey(this.year, this.season);

  /// Higher ordinal = more recent. Newest-first ordering.
  int get _ordinal => year * 4 + season.index;

  @override
  int compareTo(SeasonKey other) => other._ordinal.compareTo(_ordinal);

  @override
  bool operator ==(Object other) =>
      other is SeasonKey && other.year == year && other.season == season;

  @override
  int get hashCode => Object.hash(year, season);

  @override
  String toString() => 'SeasonKey($year, ${season.label})';
}

/// Extracts the Jalali (year, season) for a Gregorian date.
SeasonKey seasonKeyForDate(DateTime date) {
  final j = dateToJalali(date);
  return SeasonKey(j[0], JalaliSeason.fromMonth(j[1]));
}

/// The current Jalali season (used to highlight the present season).
SeasonKey currentSeasonKey([DateTime? now]) {
  final d = now ?? DateTime.now();
  final j = dateToJalali(d);
  return SeasonKey(j[0], JalaliSeason.fromMonth(j[1]));
}

/// Groups records by (Jalali year, season), sorting each season newest-first.
Map<SeasonKey, List<LabRecord>> groupRecordsBySeason(
  Iterable<LabRecord> records,
) {
  final map = <SeasonKey, List<LabRecord>>{};
  for (final r in records) {
    final k = seasonKeyForDate(r.testDate);
    map.putIfAbsent(k, () => []).add(r);
  }
  for (final list in map.values) {
    list.sort((a, b) => b.testDate.compareTo(a.testDate));
  }
  return map;
}

/// Ordered list of [SeasonKey]s to display: every year that has records plus
/// the current year, each year rendered with all four seasons in natural order
/// (بهار → زمستان), years newest-first.
List<SeasonKey> displaySeasonKeys(
  Map<SeasonKey, List<LabRecord>> grouped, {
  DateTime? now,
}) {
  final current = currentSeasonKey(now);
  final years = {current.year, for (final k in grouped.keys) k.year};
  final ys = years.toList()..sort((a, b) => b.compareTo(a));
  return [
    for (final y in ys)
      for (final s in JalaliSeason.values) SeasonKey(y, s),
  ];
}
