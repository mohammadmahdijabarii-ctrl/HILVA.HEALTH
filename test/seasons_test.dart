import 'package:flutter_test/flutter_test.dart';

import 'package:hilva/core/models/lab_record.dart';
import 'package:hilva/core/utils/jalali.dart';
import 'package:hilva/core/utils/seasons.dart';

LabRecord _record(DateTime date, {String id = 'r'}) => LabRecord(
  id: id,
  memberId: 'm1',
  title: 't',
  testDate: date,
  laboratory: '',
  doctor: '',
  notes: '',
  createdAt: date,
  results: const [],
);

void main() {
  group('JalaliSeason.fromMonth', () {
    test('spring covers Farvardin–Khordad', () {
      expect(JalaliSeason.fromMonth(1), JalaliSeason.spring);
      expect(JalaliSeason.fromMonth(3), JalaliSeason.spring);
    });
    test('summer covers Tir–Shahrivar', () {
      expect(JalaliSeason.fromMonth(4), JalaliSeason.summer);
      expect(JalaliSeason.fromMonth(6), JalaliSeason.summer);
    });
    test('autumn covers Mehr–Azar', () {
      expect(JalaliSeason.fromMonth(7), JalaliSeason.autumn);
      expect(JalaliSeason.fromMonth(9), JalaliSeason.autumn);
    });
    test('winter covers Dey–Esfand', () {
      expect(JalaliSeason.fromMonth(10), JalaliSeason.winter);
      expect(JalaliSeason.fromMonth(12), JalaliSeason.winter);
    });
  });

  group('seasonKeyForDate / year boundaries', () {
    test('sample records land in the current autumn', () {
      final now = DateTime.now();
      final key = seasonKeyForDate(now);
      expect(key.season, JalaliSeason.autumn);
      expect(key.year, dateToJalali(now)[0]);
    });

    test('Nowruz boundary: Esfand and Farvardin are different years', () {
      final esfandEnd = jalaliToDateTime(1405, 12, 29);
      final farvardinStart = jalaliToDateTime(1406, 1, 1);
      expect(dateToJalali(esfandEnd)[0], 1405);
      expect(dateToJalali(farvardinStart)[0], 1406);
      expect(seasonKeyForDate(esfandEnd).season, JalaliSeason.winter);
      expect(seasonKeyForDate(farvardinStart).season, JalaliSeason.spring);
    });

    test('year boundary consecutive dates split into two years', () {
      final esfandLast = jalaliToDateTime(1403, 12, 29);
      final nowruz = jalaliToDateTime(1404, 1, 1);
      expect(esfandLast.difference(nowruz).inDays.abs(), lessThan(3));
      expect(seasonKeyForDate(esfandLast).year, 1403);
      expect(seasonKeyForDate(nowruz).year, 1404);
    });
  });

  group('groupRecordsBySeason', () {
    test('groups by season and sorts newest-first', () {
      final dates = [
        jalaliToDateTime(1405, 1, 20),
        jalaliToDateTime(1405, 4, 10),
        jalaliToDateTime(1405, 8, 5),
        jalaliToDateTime(1405, 12, 3),
      ];
      final records = [
        _record(dates[3], id: 'w'),
        _record(dates[0], id: 's'),
        _record(dates[2], id: 'a'),
        _record(dates[1], id: 'u'),
      ];
      final grouped = groupRecordsBySeason(records);
      expect(grouped.keys.length, 4);
      expect(grouped[const SeasonKey(1405, JalaliSeason.winter)], hasLength(1));
      expect(
        grouped[const SeasonKey(1405, JalaliSeason.spring)]!.first.id,
        's',
      );
    });

    test('sorts multiple records in the same season newest-first', () {
      final base = jalaliToDateTime(1405, 8, 10);
      final records = [
        _record(base.subtract(const Duration(days: 20)), id: 'oldest'),
        _record(base.subtract(const Duration(days: 2)), id: 'newest'),
        _record(base.subtract(const Duration(days: 10)), id: 'middle'),
      ];
      final grouped = groupRecordsBySeason(records);
      final list = grouped[const SeasonKey(1405, JalaliSeason.autumn)]!;
      expect(list.map((r) => r.id).toList(), ['newest', 'middle', 'oldest']);
    });

    test('returns empty map for no records', () {
      expect(groupRecordsBySeason(const []), isEmpty);
    });
  });

  group('displaySeasonKeys / empty seasons', () {
    test('always includes the current year with all four seasons', () {
      final now = DateTime(2026, 10, 24); // 1405 Mehr → autumn
      final keys = displaySeasonKeys(const {}, now: now);
      expect(keys.length, 4);
      expect(keys.first.year, 1405);
      expect(keys.map((k) => k.season).toSet(), {
        JalaliSeason.spring,
        JalaliSeason.summer,
        JalaliSeason.autumn,
        JalaliSeason.winter,
      });
    });

    test('displayed years are newest-first', () {
      final now = DateTime(2026, 10, 24); // 1405
      final oldYear = SeasonKey(1404, JalaliSeason.spring);
      final grouped = {
        oldYear: [_record(jalaliToDateTime(1404, 1, 5))],
      };
      final keys = displaySeasonKeys(grouped, now: now);
      expect(keys.map((k) => k.year).toSet(), {1405, 1404});
      expect(keys.first.year, 1405);
      expect(keys.first.season, JalaliSeason.spring);
    });

    test('empty seasons receive an empty (quiet) placeholder', () {
      final now = DateTime(2026, 10, 24);
      final grouped = {
        const SeasonKey(1405, JalaliSeason.autumn): [_record(DateTime.now())],
      };
      final keys = displaySeasonKeys(grouped, now: now);
      final autumn = keys.singleWhere((k) => k.season == JalaliSeason.autumn);
      final spring = keys.singleWhere((k) => k.season == JalaliSeason.spring);
      expect(grouped[autumn], hasLength(1));
      expect(spring, isNotNull);
    });
  });
}
