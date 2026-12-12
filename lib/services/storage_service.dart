import 'package:shared_preferences/shared_preferences.dart';

/// Petite surcouche de SharedPreferences.
///
/// Les écrans et providers ne parlent jamais directement à
/// SharedPreferences : ils passent par ce service. Si l'on change de
/// technologie de stockage plus tard, seul ce fichier est modifié.
class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  /// À appeler une seule fois au démarrage (dans main.dart).
  static Future<StorageService> init() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  String? getString(String key) => _prefs.getString(key);

  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  bool? getBool(String key) => _prefs.getBool(key);

  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);

  Future<void> remove(String key) => _prefs.remove(key);
}
