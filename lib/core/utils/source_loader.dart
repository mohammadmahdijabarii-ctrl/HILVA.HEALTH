import 'dart:io';

import 'package:flutter/services.dart';

import '../models/record_source.dart';
import '../sample_data.dart';

/// Loads the bytes of an image source (bundled asset or app-managed file).
/// Returns null when the source is missing or unreadable.
Future<Uint8List?> loadSourceBytes(RecordSource source) async {
  final path = source.filePath;
  if (path == null) return null;
  if (path.startsWith(kAssetSourcePrefix)) {
    try {
      final data = await rootBundle.load(
        path.substring(kAssetSourcePrefix.length),
      );
      return data.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }
  try {
    final file = File(path);
    if (!await file.exists()) return null;
    return await file.readAsBytes();
  } catch (_) {
    return null;
  }
}
