import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/storage/secure_storage_service.dart';

/// Provider managing the active [ThemeMode] (system default with persisted user override).
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    unawaited(_restoreSavedTheme());
    return ThemeMode.system;
  }

  Future<void> _restoreSavedTheme() async {
    try {
      final saved = await ref.read(tokenStorageProvider).getThemeMode();
      final parsed = switch (saved) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        'system' => ThemeMode.system,
        _ => null,
      };
      if (parsed != null && state != parsed) {
        state = parsed;
      }
    } on Object catch (_) {
      // Preserve ThemeMode.system fallback when storage is unavailable in tests.
    }
  }

  void _persist(ThemeMode mode) {
    try {
      unawaited(
        ref.read(tokenStorageProvider).saveThemeMode(mode.name).catchError((_) {}),
      );
    } on Object catch (_) {}
  }

  void toggleTheme() {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    state = next;
    _persist(next);
  }

  void setTheme(ThemeMode mode) {
    if (state != mode) {
      state = mode;
      _persist(mode);
    }
  }
}
