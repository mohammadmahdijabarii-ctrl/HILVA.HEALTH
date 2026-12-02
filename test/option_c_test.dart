import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:hilva/core/data/app_data.dart';
import 'package:hilva/core/models/family_member.dart';
import 'package:hilva/core/models/lab_record.dart';
import 'package:hilva/core/models/lab_result.dart';
import 'package:hilva/core/state/app_state.dart';
import 'package:hilva/core/storage/storage_repository.dart';
import 'package:hilva/core/utils/result_categories.dart';

void main() {
  group('Result categorization resolver', () {
    test('known tests map to their category and canonical key', () {
      expect(
        resolveResultCategory('قند خون ناشتا'),
        ResultCategory.bloodGlucose,
      );
      expect(canonicalTestKey('قند خون ناشتا'), 'fbs');

      expect(
        resolveResultCategory('هموگلوبین A1c'),
        ResultCategory.bloodGlucose,
      );
      expect(canonicalTestKey('هموگلوبین A1c'), 'hba1c');

      expect(resolveResultCategory('هموگلوبین'), ResultCategory.hematology);
      expect(canonicalTestKey('هموگلوبین'), 'hemoglobin');

      expect(resolveResultCategory('LDL'), ResultCategory.lipids);
      expect(canonicalTestKey('LDL'), 'ldl');

      expect(resolveResultCategory('TSH'), ResultCategory.thyroid);
      expect(canonicalTestKey('TSH'), 'tsh');

      expect(
        resolveResultCategory('ویتامین D (۲۵-هیدروکسی)'),
        ResultCategory.vitamins,
      );
      expect(canonicalTestKey('ویتامین D (۲۵-هیدروکسی)'), 'vitaminD');

      expect(resolveResultCategory('کراتینین'), ResultCategory.liverKidney);
      expect(canonicalTestKey('کراتینین'), 'creatinine');
    });

    test('specific alias wins over broader term', () {
      // A1c is a diabetes marker, not plain hemoglobin.
      final r = LabResult(name: 'هموگلوبین A1c', value: '۵/۴');
      expect(resolveResultCategory(r.name), ResultCategory.bloodGlucose);
    });

    test('unknown / ambiguous results go to Other with no canonical key', () {
      expect(resolveResultCategory('پارامتر نامعلوم'), ResultCategory.other);
      expect(canonicalTestKey('پارامتر نامعلوم'), isNull);
      expect(resolveResultCategory(''), ResultCategory.other);
      expect(canonicalTestKey(''), isNull);
    });

    test('grouping preserves order and only keeps non-empty categories', () {
      final results = [
        LabResult(name: 'TSH', value: '۲/۱'),
        LabResult(name: 'قند خون ناشتا', value: '۹۸'),
        LabResult(name: 'وارد', value: '۵۲'),
      ];
      final grouped = groupByCategory(results);
      expect(grouped[ResultCategory.thyroid]!.length, 1);
      expect(grouped[ResultCategory.bloodGlucose]!.length, 1);
      expect(grouped[ResultCategory.lipids]!.length, 1);
      expect(orderedCategories(grouped), [
        ResultCategory.bloodGlucose,
        ResultCategory.lipids,
        ResultCategory.thyroid,
      ]);
    });
  });

  group('Legacy JSON compatibility', () {
    test('legacy AppData without new fields loads without loss', () {
      final legacy = {
        'families': [
          {'id': 'm1', 'name': 'کاربر', 'createdAt': '2026-01-01T00:00:00.000'},
        ],
        'activeMemberId': 'm1',
        'records': [
          {
            'id': 'r1',
            'memberId': 'm1',
            'title': 'آزمایش',
            'testDate': '2026-01-02T00:00:00.000',
            'laboratory': 'پارس',
            'doctor': '',
            'notes': '',
            'results': [
              {
                'name': 'قند خون ناشتا',
                'value': '۹۸',
                'unit': 'mg/dL',
                'referenceRange': '۷۰–۹۹',
              },
            ],
            'source': null,
            'createdAt': '2026-01-01T00:00:00.000',
            'modifiedAt': '2026-01-01T00:00:00.000',
          },
        ],
        'seeded': true,
      };
      final data = AppData.fromJson(legacy);
      expect(data.schemaVersion, 1);
      expect(data.families.single.name, 'کاربر');
      final record = data.records.single;
      expect(record.title, 'آزمایش');
      final result = record.results.single;
      expect(result.name, 'قند خون ناشتا');
      expect(result.value, '۹۸');
      expect(result.unit, 'mg/dL');
      expect(result.referenceRange, '۷۰–۹۹');
      // New optional fields default to null (no fabricated category/key).
      expect(result.category, isNull);
      expect(result.testKey, isNull);
    });

    test('new records round-trip without losing fields', () {
      final result = LabResult(
        name: 'قند خون ناشتا',
        value: '۹۸',
        unit: 'mg/dL',
        referenceRange: '۷۰–۹۹',
        category: 'bloodGlucose',
        testKey: 'fbs',
      );
      final data = AppData(
        families: [
          FamilyMember(id: 'm1', name: 'x', createdAt: DateTime(2026)),
        ],
        records: [
          LabRecord(
            id: 'r1',
            memberId: 'm1',
            title: 'آزمایش',
            testDate: DateTime(2026),
            results: [result],
            createdAt: DateTime(2026),
          ),
        ],
      );
      final json =
          jsonDecode(jsonEncode(data.toJson())) as Map<String, dynamic>;
      expect(json['schemaVersion'], AppData.currentSchemaVersion);
      final round = AppData.fromJson(json);
      expect(round.schemaVersion, AppData.currentSchemaVersion);
      final back = round.records.single.results.single;
      expect(back.category, result.category);
      expect(back.testKey, result.testKey);
      expect(back.name, result.name);
      expect(back.value, result.value);
      expect(back.unit, result.unit);
      expect(back.referenceRange, result.referenceRange);
    });
  });

  group('Historical lookup', () {
    AppState seededState() {
      final memberId = 'm1';
      final data = AppData(
        families: [
          FamilyMember(id: memberId, name: 'x', createdAt: DateTime(2024)),
        ],
        activeMemberId: memberId,
        records: [
          LabRecord(
            id: 'r1',
            memberId: memberId,
            title: 'a',
            testDate: DateTime(2025, 1, 10),
            results: [
              LabResult(
                name: 'قند خون ناشتا',
                value: '۹۰',
                unit: 'mg/dL',
                testKey: 'fbs',
              ),
            ],
            createdAt: DateTime(2025),
          ),
          LabRecord(
            id: 'r2',
            memberId: memberId,
            title: 'b',
            testDate: DateTime(2025, 3, 5),
            results: [
              LabResult(
                name: 'قند خون ناشتا',
                value: '۹۵',
                unit: 'mg/dL',
                testKey: 'fbs',
              ),
            ],
            createdAt: DateTime(2025),
          ),
          LabRecord(
            id: 'r3',
            memberId: memberId,
            title: 'c',
            testDate: DateTime(2025, 2, 1),
            results: [
              LabResult(
                name: 'قند خون ناشتا',
                value: '۶/۰',
                unit: 'mmol/L',
                testKey: 'fbs',
              ),
            ],
            createdAt: DateTime(2025),
          ),
          // A similarly-named result WITHOUT a reliable key must never match.
          LabRecord(
            id: 'r4',
            memberId: memberId,
            title: 'd',
            testDate: DateTime(2025, 4, 1),
            results: [
              LabResult(name: 'قند خون ناشتا', value: '۹۹', unit: 'mg/dL'),
            ],
            createdAt: DateTime(2025),
          ),
        ],
      );
      return AppState(MemoryStorage(), initialData: data);
    }

    test('matches by canonical key across records, sorted by date', () {
      final state = seededState();
      final history = state.historyForTest('m1', 'fbs');
      expect(history.length, 3); // r4 excluded (no key)
      expect(history[0].date, DateTime(2025, 1, 10));
      expect(history[1].date, DateTime(2025, 2, 1));
      expect(history[2].date, DateTime(2025, 3, 5));
    });

    test('unit guard narrows the match', () {
      final state = seededState();
      final inMgDl = state.historyForTest('m1', 'fbs', unit: 'mg/dL');
      expect(inMgDl.length, 2);
      expect(inMgDl.every((p) => p.result.unit == 'mg/dL'), isTrue);
      // Unknown unit → no reliable match.
      expect(state.historyForTest('m1', 'nope'), isEmpty);
    });
  });
}
