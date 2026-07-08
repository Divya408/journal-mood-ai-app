import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../database/hive_boxes.dart';

class ThemeProvider extends ChangeNotifier {
  final Box _box = Hive.box(HiveBoxes.settingsBox);

  late bool _isDarkMode;

  ThemeProvider() {
    _isDarkMode = _box.get('dark_mode', defaultValue: false) as bool;
  }

  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  void toggleTheme(bool value) {
    _isDarkMode = value;
    _box.put('dark_mode', value);
    notifyListeners();
  }
}
