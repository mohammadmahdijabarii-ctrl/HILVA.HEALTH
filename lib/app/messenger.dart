import 'package:flutter/material.dart';

/// Global messenger key so snackbars can be shown after navigation pops to
/// the shell without needing a BuildContext that may be unmounted.
final GlobalKey<ScaffoldMessengerState> appMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

void showGlobalMessage(String message) {
  final messenger = appMessengerKey.currentState;
  if (messenger == null) return;
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
  );
}
