import '../data/app_data.dart';

/// Abstraction over the persistence backend so the UI and state can be tested
/// against an in-memory implementation and later swapped for encryption,
/// backup, or a remote backend.
abstract class StorageRepository {
  /// Loads persisted state, or returns null when nothing is stored yet.
  Future<AppData?> load();

  /// Persists the given state.
  Future<void> save(AppData data);
}

/// In-memory repository used by tests and as a lightweight fallback.
class MemoryStorage implements StorageRepository {
  AppData? _data;

  MemoryStorage([AppData? initial]) : _data = initial;

  AppData? get current => _data;

  @override
  Future<AppData?> load() async => _data;

  @override
  Future<void> save(AppData data) async {
    _data = data;
  }
}
