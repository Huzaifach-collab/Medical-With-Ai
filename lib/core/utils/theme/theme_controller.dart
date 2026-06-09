import 'package:flutter/material.dart';
import '../../cache/cache.dart';

class ThemeController {
  ThemeController._();

  static const String _themeModeKey = 'isDarkMode';

  static final ValueNotifier<ThemeMode> themeMode = ValueNotifier<ThemeMode>(
    CacheData.getdata(key: _themeModeKey) == true
        ? ThemeMode.dark
        : ThemeMode.light,
  );

  static bool get isDarkMode => themeMode.value == ThemeMode.dark;

  static Future<void> toggleTheme() async {
    final bool makeDark = !isDarkMode;
    themeMode.value = makeDark ? ThemeMode.dark : ThemeMode.light;
    await CacheData.setData(key: _themeModeKey, value: makeDark);
  }
}
