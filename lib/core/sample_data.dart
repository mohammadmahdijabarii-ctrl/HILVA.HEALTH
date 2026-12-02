import 'models/family_member.dart';
import 'models/lab_record.dart';
import 'models/lab_result.dart';
import 'models/record_source.dart';
import 'data/app_data.dart';

/// Prefix used to mark a bundled asset as a source document.
const String kAssetSourcePrefix = 'asset://';

/// Illustrative sample data used only on first launch.
///
/// All names, values, and dates are fictional. Nothing here is a real medical
/// report, and no values are meant to be interpreted diagnostically.
class SampleData {
  SampleData._();

  static AppData build() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final sara = FamilyMember(
      id: 'm1',
      name: 'سارا محمدی',
      createdAt: today.subtract(const Duration(days: 320)),
    );
    final amir = FamilyMember(
      id: 'm2',
      name: 'امیر حسینی',
      createdAt: today.subtract(const Duration(days: 220)),
    );
    final negar = FamilyMember(
      id: 'm3',
      name: 'نگار کریمی',
      createdAt: today.subtract(const Duration(days: 150)),
    );

    final records = <LabRecord>[
      LabRecord(
        id: 'r1',
        memberId: sara.id,
        title: 'آزمایش قند خون',
        testDate: today,
        laboratory: 'آزمایشگاه پارس',
        doctor: '',
        notes: 'نمونه ناشتا ثبت شد.',
        createdAt: today.subtract(const Duration(hours: 3)),
        results: [
          LabResult(
            name: 'قند خون ناشتا',
            value: '۹۸',
            unit: 'mg/dL',
            referenceRange: '۷۰–۹۹ mg/dL',
          ),
          LabResult(
            name: 'هموگلوبین A1c',
            value: '۵/۴',
            unit: '%',
            referenceRange: '۴–۶٪',
          ),
        ],
      ),
      LabRecord(
        id: 'r2',
        memberId: sara.id,
        title: 'آزمایش خون کامل',
        testDate: today.subtract(const Duration(days: 1)),
        laboratory: 'آزمایشگاه پارس',
        doctor: 'دکتر رضایی',
        notes: '',
        createdAt: today.subtract(const Duration(days: 1)),
        source: const RecordSource(
          type: RecordSourceType.image,
          fileName: 'lab_report_sample.png',
          filePath: '${kAssetSourcePrefix}assets/sample/lab_report_sample.png',
        ),
        results: [
          LabResult(
            name: 'هموگلوبین',
            value: '۱۳/۸',
            unit: 'g/dL',
            referenceRange: '۱۲–۱۶ g/dL',
          ),
          LabResult(
            name: 'گلبول سفید',
            value: '۷/۲',
            unit: '۱۰۳/µL',
            referenceRange: '۴–۱۰',
          ),
          LabResult(
            name: 'پلاکت',
            value: '۲۴۰',
            unit: '۱۰۳/µL',
            referenceRange: '۱۵۰–۴۵۰',
          ),
        ],
      ),
      LabRecord(
        id: 'r3',
        memberId: sara.id,
        title: 'آزمایش چربی خون',
        testDate: today.subtract(const Duration(days: 4)),
        laboratory: 'آزمایشگاه سیمرغ',
        doctor: '',
        notes: '',
        createdAt: today.subtract(const Duration(days: 4)),
        source: const RecordSource(
          type: RecordSourceType.link,
          url: 'https://example.com/labs/lipid-panel',
        ),
        results: [
          LabResult(
            name: 'کلسترول تام',
            value: '۲۱۸',
            unit: 'mg/dL',
            referenceRange: 'کمتر از ۲۰۰',
          ),
          LabResult(
            name: 'HDL',
            value: '۵۲',
            unit: 'mg/dL',
            referenceRange: 'بیشتر از ۴۰',
          ),
          LabResult(
            name: 'LDL',
            value: '۱۴۳',
            unit: 'mg/dL',
            referenceRange: 'کمتر از ۱۰۰',
          ),
          LabResult(
            name: 'تری‌گلیسیرید',
            value: '۱۶۰',
            unit: 'mg/dL',
            referenceRange: 'کمتر از ۱۵۰',
          ),
        ],
      ),
      LabRecord(
        id: 'r4',
        memberId: sara.id,
        title: 'آزمایش تیروئید',
        testDate: today.subtract(const Duration(days: 12)),
        laboratory: 'آزمایشگاه پارس',
        doctor: '',
        notes: '',
        createdAt: today.subtract(const Duration(days: 12)),
        results: [
          LabResult(
            name: 'TSH',
            value: '۲/۱',
            unit: 'µIU/mL',
            referenceRange: '۰/۴–۴',
          ),
          LabResult(
            name: 'T4',
            value: '۸/۱',
            unit: 'µg/dL',
            referenceRange: '۴/۵–۱۲',
          ),
        ],
      ),
      LabRecord(
        id: 'r5',
        memberId: amir.id,
        title: 'آزمایش عملکرد کلیه',
        testDate: today.subtract(const Duration(days: 62)),
        laboratory: 'آزمایشگاه دانش',
        doctor: 'دکتر کریمی',
        notes: '',
        createdAt: today.subtract(const Duration(days: 62)),
        results: [
          LabResult(
            name: 'کراتینین',
            value: '۱/۱',
            unit: 'mg/dL',
            referenceRange: '۰/۶–۱/۳',
          ),
          LabResult(
            name: 'اوره',
            value: '۳۲',
            unit: 'mg/dL',
            referenceRange: '۱۵–۴۵',
          ),
        ],
      ),
      LabRecord(
        id: 'r6',
        memberId: amir.id,
        title: 'آزمایش ویتامین D',
        testDate: today.subtract(const Duration(days: 25)),
        laboratory: 'آزمایشگاه تهران',
        doctor: '',
        notes: '',
        createdAt: today.subtract(const Duration(days: 25)),
        results: [
          LabResult(
            name: 'ویتامین D (۲۵-هیدروکسی)',
            value: '۲۲',
            unit: 'ng/mL',
            referenceRange: '۳۰–۱۰۰',
          ),
        ],
      ),
      LabRecord(
        id: 'r7',
        memberId: negar.id,
        title: 'آزمایش آهن',
        testDate: today.subtract(const Duration(days: 35)),
        laboratory: 'آزمایشگاه پارس',
        doctor: '',
        notes: '',
        createdAt: today.subtract(const Duration(days: 35)),
        results: [
          LabResult(
            name: 'آهن سرم',
            value: '۶۲',
            unit: 'µg/dL',
            referenceRange: '۶۰–۱۷۰',
          ),
          LabResult(
            name: 'فریتین',
            value: '۲۸',
            unit: 'ng/mL',
            referenceRange: '۱۵–۱۵۰',
          ),
        ],
      ),
    ];

    return AppData(
      families: [sara, amir, negar],
      activeMemberId: sara.id,
      records: records,
      seeded: true,
    );
  }
}
