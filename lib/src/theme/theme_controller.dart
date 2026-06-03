import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends ChangeNotifier {
  ThemeController._(this._prefs, this._mode);

  static const _key = 'theme_mode';

  final SharedPreferences _prefs;
  ThemeMode _mode;

  static Future<ThemeController> create() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_key);
    final mode = ThemeMode.values.firstWhere(
      (value) => value.name == stored,
      orElse: () => ThemeMode.system,
    );
    return ThemeController._(prefs, mode);
  }

  ThemeMode get mode => _mode;

  Future<void> cycle() async {
    _mode = switch (_mode) {
      ThemeMode.system => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.light,
      ThemeMode.light => ThemeMode.system,
    };
    await _prefs.setString(_key, _mode.name);
    notifyListeners();
  }

  IconData get icon {
    return switch (_mode) {
      ThemeMode.system => Icons.brightness_auto_rounded,
      ThemeMode.dark => Icons.dark_mode_rounded,
      ThemeMode.light => Icons.light_mode_rounded,
    };
  }

  String get label {
    return switch (_mode) {
      ThemeMode.system => 'System theme',
      ThemeMode.dark => 'Dark theme',
      ThemeMode.light => 'Light theme',
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    print("J DJ DDJK DKDK ");
     debugPrint('Theme changed to: $mode');

    if (_mode == mode) return;

    _mode = mode;
    await _prefs.setString(_key, _mode.name);
    notifyListeners();
  }
}
