import 'package:hive_flutter/hive_flutter.dart';

/// Central place for Hive box names and initialization.
/// No code generation is used — entries are stored as plain Maps,
/// which Hive supports natively.
class HiveBoxes {
  static const String journalBox = 'journal_entries';
  static const String settingsBox = 'app_settings';
  static const String authBox = 'auth_box';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(journalBox);
    await Hive.openBox(settingsBox);
    await Hive.openBox(authBox);
  }
}
