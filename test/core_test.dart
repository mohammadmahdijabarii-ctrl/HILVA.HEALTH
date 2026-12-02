import 'package:flutter_test/flutter_test.dart';

import 'package:hilva/app/theme/result_tone.dart';
import 'package:hilva/core/state/app_state.dart';
import 'package:hilva/core/models/lab_record.dart';
import 'package:hilva/core/models/lab_result.dart';
import 'package:hilva/core/storage/storage_repository.dart';
import 'package:hilva/core/utils/jalali.dart';
import 'package:hilva/core/utils/formatters.dart';

void main() {
  group('Jalali conversion', () {
    test('known Nowruz anchors', () {
      expect(gregorianToJalali(2022, 3, 21), [1401, 1, 1]);
      expect(gregorianToJalali(2023, 3, 21), [1402, 1, 1]);
      expect(gregorianToJalali(2024, 3, 20), [1403, 1, 1]);
      expect(gregorianToJalali(2025, 3, 21), [1404, 1, 1]);
    });

    test('round-trips over a wide range of dates', () {
      for (var y = 1970; y <= 2035; y++) {
        for (var m = 1; m <= 12; m++) {
          final day = m == 2 ? 15 : 28;
          final g = DateTime(y, m, day);
          final j = gregorianToJalali(g.year, g.month, g.day);
          final back = jalaliToGregorian(j[0], j[1], j[2]);
          expect(
            [back[0], back[1], back[2]],
            [g.year, g.month, g.day],
            reason: 'round trip failed for $g',
          );
        }
      }
    });

    test('month lengths are sensible', () {
      expect(jalaliMonthDays(1403, 1), 31);
      expect(jalaliMonthDays(1403, 6), 31);
      expect(jalaliMonthDays(1403, 7), 30);
      expect(jalaliMonthDays(1403, 12), 30); // 1403 is a leap year
      expect(jalaliMonthDays(1401, 12), 29);
    });

    test('Persian digit formatting', () {
      expect(toPersianDigits('104'), '۱۰۴');
      expect(toPersianDigits('07/12'), '۰۷/۱۲');
      expect(toPersianDigits('abc 9'), 'abc ۹');
    });
  });

  group('Result tone classification', () {
    test('numeric range flagging with Persian digits', () {
      LabResult r(String v, String ref) =>
          LabResult(name: 'x', value: v, referenceRange: ref);

      expect(classifyResult(r('۹۸', '۷۰–۹۹')), ResultTone.within);
      expect(classifyResult(r('۱۰۴', '۷۰–۹۹')), ResultTone.outOfRange);
      expect(classifyResult(r('۹۰', '۷۰–۹۹')), ResultTone.within);
      expect(classifyResult(r('۶۵', '۷۰–۹۹')), ResultTone.outOfRange);
    });

    test('directional ranges (< and >)', () {
      expect(
        classifyResult(
          LabResult(name: 'x', value: '۱۵۰', referenceRange: 'کمتر از ۲۰۰'),
        ),
        ResultTone.within,
      );
      expect(
        classifyResult(
          LabResult(name: 'x', value: '۲۱۸', referenceRange: 'کمتر از ۲۰۰'),
        ),
        ResultTone.outOfRange,
      );
      expect(
        classifyResult(
          LabResult(name: 'x', value: '۵۲', referenceRange: 'بیشتر از ۴۰'),
        ),
        ResultTone.within,
      );
      expect(
        classifyResult(
          LabResult(name: 'x', value: '۳۰', referenceRange: 'بیشتر از ۴۰'),
        ),
        ResultTone.outOfRange,
      );
      expect(
        classifyResult(
          LabResult(name: 'x', value: '۲۰۰', referenceRange: '<200'),
        ),
        ResultTone.within,
      );
      expect(
        classifyResult(
          LabResult(name: 'x', value: '۲۱۰', referenceRange: '<200'),
        ),
        ResultTone.outOfRange,
      );
    });

    test('unparseable ranges never flag', () {
      expect(
        classifyResult(LabResult(name: 'x', value: 'abc', referenceRange: '')),
        ResultTone.none,
      );
      expect(
        classifyResult(
          LabResult(name: 'x', value: '۱۰', referenceRange: 'نامشخص'),
        ),
        ResultTone.none,
      );
      expect(
        classifyResult(LabResult(name: 'x', value: '۱۰', referenceRange: '')),
        ResultTone.none,
      );
    });
  });

  group('AppState', () {
    test('seeds sample data on first launch', () async {
      final state = AppState(MemoryStorage());
      await state.init();
      expect(state.families.length, greaterThanOrEqualTo(3));
      expect(state.activeMember, isNotNull);
      expect(state.recordCountOf(state.activeMemberId!), greaterThan(0));
    });

    test('records are separated between members', () async {
      final state = AppState(MemoryStorage());
      await state.init();
      final sara = state.activeMember!;
      final saraCount = state.recordCountOf(sara.id);

      // Pick a second member.
      final amir = state.families.firstWhere((m) => m.id != sara.id);
      await state.selectMember(amir.id);
      expect(state.activeMemberId, amir.id);
      expect(state.recordCountOf(amir.id), greaterThan(0));
      // Sara's records never leak into active list.
      for (final r in state.activeRecords) {
        expect(r.memberId, amir.id);
      }
      expect(state.recordCountOf(sara.id), saraCount);
      // All of Sara's records still belong to Sara.
      expect(
        state.recordsOf(sara.id).every((r) => r.memberId == sara.id),
        isTrue,
      );
    });

    test('add / update / delete record', () async {
      final state = AppState(MemoryStorage());
      await state.init();
      final memberId = state.activeMemberId!;
      final before = state.recordCountOf(memberId);

      final draft = LabRecord(
        id: '',
        memberId: memberId,
        title: 'آزمایش تست',
        testDate: DateTime.now(),
        createdAt: DateTime.now(),
        results: [LabResult(name: 'پارامتر', value: '۱', referenceRange: '')],
      );
      final saved = await state.addRecord(draft);
      expect(saved.id, isNotEmpty);
      expect(state.recordCountOf(memberId), before + 1);

      final updated = saved.copyWith(title: 'آزمایش تست ویرایش‌شده');
      final ok = await state.updateRecord(updated);
      expect(ok, isTrue);
      expect(state.recordById(saved.id)!.title, 'آزمایش تست ویرایش‌شده');

      final deleted = await state.deleteRecord(saved.id);
      expect(deleted, isTrue);
      expect(state.recordById(saved.id), isNull);
      expect(state.recordCountOf(memberId), before);
    });

    test('persistence round-trips through repository', () async {
      final repo = MemoryStorage();
      final a = AppState(repo);
      await a.init();
      await a.addMember('عضو جدید');
      expect(a.families.any((m) => m.name == 'عضو جدید'), isTrue);

      final b = AppState(repo);
      await b.init();
      expect(b.families.any((m) => m.name == 'عضو جدید'), isTrue);
      expect(b.activeMemberId, a.activeMemberId);
    });

    test('member deletion removes their records', () async {
      final state = AppState(MemoryStorage());
      await state.init();
      final amir = state.families.firstWhere(
        (m) => m.id != state.activeMemberId,
      );
      final count = state.recordCountOf(amir.id);
      expect(count, greaterThan(0));
      await state.deleteMember(amir.id);
      expect(state.families.any((m) => m.id == amir.id), isFalse);
      expect(state.recordCountOf(amir.id), 0);
    });
  });
}
