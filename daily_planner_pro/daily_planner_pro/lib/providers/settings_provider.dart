import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../database/hive_boxes.dart';

class SettingsProvider extends ChangeNotifier {
  final Box _box = Hive.box(HiveBoxes.settings);

  ThemeMode get themeMode {
    final value = _box.get('themeMode', defaultValue: 'system');
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _box.put('themeMode', mode.name);
    notifyListeners();
  }

  bool get vibrationEnabled => _box.get('vibrationEnabled', defaultValue: true);

  Future<void> setVibrationEnabled(bool value) async {
    await _box.put('vibrationEnabled', value);
    notifyListeners();
  }

  double get reminderVolume => _box.get('reminderVolume', defaultValue: 0.8);

  Future<void> setReminderVolume(double value) async {
    await _box.put('reminderVolume', value);
    notifyListeners();
  }

  String get notificationSound =>
      _box.get('notificationSound', defaultValue: 'default');

  Future<void> setNotificationSound(String value) async {
    await _box.put('notificationSound', value);
    notifyListeners();
  }

  String get language => _box.get('language', defaultValue: 'English');

  Future<void> setLanguage(String value) async {
    await _box.put('language', value);
    notifyListeners();
  }
}
