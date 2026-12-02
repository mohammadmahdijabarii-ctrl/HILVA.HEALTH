import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../data/app_data.dart';
import 'storage_repository.dart';

/// A JSON-file backed repository stored in the app's documents directory.
///
/// This is a *local, plain* file store. It is not encrypted medical storage,
/// a production-grade backup, or a synchronization backend.
class JsonFileStorage implements StorageRepository {
  static const String _fileName = 'hilva_data.json';

  Directory? _dirCache;

  Future<Directory> _documentsDir() async {
    final dir = _dirCache ??= await getApplicationDocumentsDirectory();
    return dir;
  }

  Future<File> _file() async {
    final dir = await _documentsDir();
    return File('${dir.path}${Platform.pathSeparator}$_fileName');
  }

  @override
  Future<AppData?> load() async {
    try {
      final file = await _file();
      if (!await file.exists()) return null;
      final raw = await file.readAsString();
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return AppData.fromJson(map);
    } catch (_) {
      // Treat any corrupt/unreadable store as "nothing stored". The app will
      // fall back to seeding sample data rather than crashing.
      return null;
    }
  }

  @override
  Future<void> save(AppData data) async {
    final file = await _file();
    await file.parent.create(recursive: true);
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(data.toJson()),
      flush: true,
    );
  }
}
