import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Copies user-selected source files into app-managed storage so the record
/// keeps working after the app restarts (temporary picker paths are not
/// guaranteed to persist).
class SourceFileManager {
  static const String _sourcesDirName = 'sources';

  Future<Directory> _sourcesDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(
      '${docs.path}${Platform.pathSeparator}$_sourcesDirName',
    );
    await dir.create(recursive: true);
    return dir;
  }

  /// Copies [sourcePath] into app-managed storage and returns the new path.
  ///
  /// Returns `null` if the source cannot be read or copied.
  Future<String?> copyIntoAppDir(String sourcePath, String fileName) async {
    try {
      final source = File(sourcePath);
      if (!await source.exists()) return null;
      final safe = _safeName(fileName);
      final dir = await _sourcesDir();
      final target = File('${dir.path}${Platform.pathSeparator}$safe');
      // Avoid overwriting existing files by appending a counter.
      var finalTarget = target;
      var counter = 1;
      while (await finalTarget.exists()) {
        final dot = safe.lastIndexOf('.');
        final stem = dot > 0 ? safe.substring(0, dot) : safe;
        final ext = dot > 0 ? safe.substring(dot) : '';
        finalTarget = File(
          '${dir.path}${Platform.pathSeparator}$stem-$counter$ext',
        );
        counter++;
      }
      await source.copy(finalTarget.path);
      return finalTarget.path;
    } catch (_) {
      return null;
    }
  }

  String _safeName(String name) {
    final sanitized = name.replaceAll(RegExp(r'[^A-Za-z0-9._\-]'), '_');
    final trimmed = sanitized.trim();
    return trimmed.isEmpty ? 'document' : trimmed;
  }

  /// Deletes an app-managed source file if it exists. Best effort.
  Future<void> deleteSource(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } catch (_) {
      // Ignore cleanup failures; the file will be orphaned harmlessly.
    }
  }
}
