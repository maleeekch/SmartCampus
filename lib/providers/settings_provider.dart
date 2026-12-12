import 'package:flutter/material.dart';

import '../services/storage_service.dart';

/// Thème et préférences de notification, conservés sur le téléphone.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._storage);

  final StorageService _storage;

  ThemeMode get themeMode => ThemeMode.values.firstWhere(
    (mode) => mode.name == _storage.getString('theme'),
    orElse: () => ThemeMode.light,
  );

  bool enabled(String key) => _storage.getBool('notif_$key') ?? true;

  Future<void> setThemeMode(ThemeMode mode) async {
    await _storage.setString('theme', mode.name);
    notifyListeners();
  }

  Future<void> setEnabled(String key, bool value) async {
    await _storage.setBool('notif_$key', value);
    notifyListeners();
  }
}
