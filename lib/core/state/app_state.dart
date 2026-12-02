import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/app_data.dart';
import '../models/family_member.dart';
import '../models/lab_record.dart';
import '../models/lab_result.dart';
import '../models/record_source.dart';
import '../sample_data.dart';
import '../storage/source_file_manager.dart';
import '../storage/storage_repository.dart';
import '../utils/result_categories.dart';

/// Application-wide mutable state. Backed by a [StorageRepository] so the
/// UI layer never touches the persistence layer directly.
class AppState extends ChangeNotifier {
  final StorageRepository _repository;
  final SourceFileManager _files;

  AppData _data;
  bool _loaded = false;
  Future<void>? _saveChain;

  AppState(this._repository, {SourceFileManager? files, AppData? initialData})
    : _files = files ?? SourceFileManager(),
      _data = initialData ?? AppData(families: [], records: []);

  /// Loads persisted state, seeding sample data on the very first launch.
  Future<void> init() async {
    final stored = await _repository.load();
    if (stored != null) {
      _data = stored;
    } else {
      _data = SampleData.build();
      await _repository.save(_data);
    }
    if (_data.activeMemberId == null && _data.families.isNotEmpty) {
      _data.activeMemberId ??= _data.families.first.id;
      await _persist();
    }
    _loaded = true;
    notifyListeners();
  }

  bool get isLoading => !_loaded;

  List<FamilyMember> get families => _data.families;

  FamilyMember? get activeMember => _data.activeMember;

  String? get activeMemberId => _data.activeMemberId;

  List<LabRecord> get allRecords => _data.records;

  /// Records belonging to a member, newest first.
  List<LabRecord> recordsOf(String memberId) {
    final list = _data.records.where((r) => r.memberId == memberId).toList();
    list.sort((a, b) => b.testDate.compareTo(a.testDate));
    return list;
  }

  List<LabRecord> get activeRecords =>
      activeMemberId == null ? [] : recordsOf(activeMemberId!);

  int recordCountOf(String memberId) =>
      _data.records.where((r) => r.memberId == memberId).length;

  LabRecord? recordById(String id) {
    for (final r in _data.records) {
      if (r.id == id) return r;
    }
    return null;
  }

  /// Read-only historical lookup: all results for one member matching the
  /// canonical [testKey], optionally guarded by unit compatibility. Only
  /// reliably-identified results are considered (results whose [testKey] is
  /// null are never matched). Sorted by test date ascending.
  List<TestHistoryPoint> historyForTest(
    String memberId,
    String testKey, {
    String? unit,
  }) {
    if (testKey.isEmpty) return const [];
    final out = <TestHistoryPoint>[];
    for (final record in _data.records) {
      if (record.memberId != memberId) continue;
      for (final result in record.results) {
        if (result.testKey == null || result.testKey != testKey) continue;
        if (unit != null &&
            unit.isNotEmpty &&
            !unitsCompatible(unit, result.unit)) {
          continue;
        }
        out.add(TestHistoryPoint(date: record.testDate, result: result));
      }
    }
    out.sort((a, b) => a.date.compareTo(b.date));
    return out;
  }

  Future<void> selectMember(String id) async {
    if (_data.activeMemberId == id) return;
    _data.activeMemberId = id;
    await _persist();
    notifyListeners();
  }

  Future<FamilyMember> addMember(String name) async {
    final member = FamilyMember(
      id: _newId('m'),
      name: name.trim(),
      createdAt: DateTime.now(),
    );
    _data.families.add(member);
    _data.activeMemberId ??= member.id;
    await _persist();
    notifyListeners();
    return member;
  }

  Future<bool> renameMember(String id, String newName) async {
    final index = _data.families.indexWhere((m) => m.id == id);
    if (index < 0) return false;
    _data.families[index] = _data.families[index].copyWith(
      name: newName.trim(),
    );
    await _persist();
    notifyListeners();
    return true;
  }

  /// Deletes a member together with their records. The caller must have shown
  /// an explicit confirmation explaining that their records will be removed.
  Future<void> deleteMember(String id) async {
    _data.families.removeWhere((m) => m.id == id);
    final owned = _data.records.where((r) => r.memberId == id).toList();
    for (final record in owned) {
      await _deleteSourceFile(record.source);
    }
    _data.records.removeWhere((r) => r.memberId == id);
    if (_data.activeMemberId == id) {
      _data.activeMemberId = _data.families.isNotEmpty
          ? _data.families.first.id
          : null;
    }
    await _persist();
    notifyListeners();
  }

  Future<LabRecord> addRecord(LabRecord draft) async {
    final record = draft.id.isEmpty
        ? draft.copyWith(title: draft.title, testDate: draft.testDate)
        : draft;
    final saved = LabRecord(
      id: record.id.isEmpty ? _newId('r') : record.id,
      memberId: record.memberId.isEmpty
          ? (activeMemberId ?? _data.families.first.id)
          : record.memberId,
      title: record.title,
      testDate: record.testDate,
      laboratory: record.laboratory,
      doctor: record.doctor,
      notes: record.notes,
      results: record.results,
      source: record.source,
      createdAt: DateTime.now(),
    );
    _data.records.add(saved);
    await _persist();
    notifyListeners();
    return saved;
  }

  Future<bool> updateRecord(LabRecord updated) async {
    final index = _data.records.indexWhere((r) => r.id == updated.id);
    if (index < 0) return false;
    _data.records[index] = updated.copyWith(modifiedAt: DateTime.now());
    await _persist();
    notifyListeners();
    return true;
  }

  Future<bool> deleteRecord(String id) async {
    final index = _data.records.indexWhere((r) => r.id == id);
    if (index < 0) return false;
    await _deleteSourceFile(_data.records[index].source);
    _data.records.removeAt(index);
    await _persist();
    notifyListeners();
    return true;
  }

  Future<void> _deleteSourceFile(RecordSource? source) async {
    if (source == null || !source.isLocalFile) return;
    final path = source.filePath;
    if (path == null || path.startsWith(kAssetSourcePrefix)) return;
    await _files.deleteSource(path);
  }

  Future<void> _persist() {
    // Serialize writes so rapid consecutive mutations cannot interleave.
    final next = _saveChain == null
        ? _repository.save(_data)
        : _saveChain!.then((_) => _repository.save(_data));
    _saveChain = next.catchError((_) {});
    return next;
  }

  String _newId(String prefix) {
    final rand = Random().nextInt(0xFFFFFF).toRadixString(16).padLeft(6, '0');
    return '$prefix-${DateTime.now().millisecondsSinceEpoch}-$rand';
  }
}

/// One historical data point: a result plus the date of the test that carried
/// it. Used for read-only historical comparison across checkups.
class TestHistoryPoint {
  final DateTime date;
  final LabResult result;

  const TestHistoryPoint({required this.date, required this.result});
}
