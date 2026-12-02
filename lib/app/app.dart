import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/state/app_state.dart';
import '../core/storage/json_file_storage.dart';
import '../core/storage/storage_repository.dart';
import '../features/shell/home_shell.dart';
import 'messenger.dart';
import 'theme/app_theme.dart';

class HilvaApp extends StatelessWidget {
  /// Injectable for tests; defaults to the JSON file backend.
  final StorageRepository? repository;

  const HilvaApp({super.key, this.repository});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppState>(
      create: (_) => AppState(repository ?? JsonFileStorage())..init(),
      child: MaterialApp(
        title: 'HILVA',
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: appMessengerKey,
        theme: AppTheme.light,
        // Force right-to-left layout across the whole app.
        builder: (context, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: const HomeShell(),
      ),
    );
  }
}
