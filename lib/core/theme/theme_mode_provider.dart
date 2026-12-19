import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _themeModePreferenceKey = 'tripnest_theme_mode';

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  int _requestId = 0;

  @override
  ThemeMode build() {
    unawaited(_restorePreference(++_requestId));
    return ThemeMode.system;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final requestId = ++_requestId;
    state = mode;

    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(_themeModePreferenceKey, mode.name);
    } catch (_) {
      // Keep the selected mode active for this session if local storage fails.
    }

    // A newer selection wins if saving operations finish out of order.
    if (requestId != _requestId) return;
  }

  Future<void> _restorePreference(int requestId) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final savedMode = preferences.getString(_themeModePreferenceKey);
      if (requestId != _requestId) return;

      state = switch (savedMode) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
    } catch (_) {
      // Use the system appearance if preferences are unavailable.
    }
  }
}
