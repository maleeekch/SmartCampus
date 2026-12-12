/// Constantes globales de l'application.
class AppConstants {
  AppConstants._();

  static const String appName = 'SmartCampus';
  static const String slogan = 'Votre université dans votre poche';

  /// Durée minimale d'affichage du splash (pour que l'animation soit visible).
  static const Duration splashDuration = Duration(milliseconds: 2200);

  /// Filières proposées à l'inscription (liste de démonstration).
  static const List<String> programs = [
    'Informatique de Gestion',
    'Gestion',
    'Finance',
    'Comptabilité',
    'Marketing',
    'Commerce international',
  ];

  // Clés SharedPreferences
  static const String prefsUsers = 'sc_users'; // comptes (JSON)
  static const String prefsSession = 'sc_session_email'; // session ouverte
  static const String prefsLastEmail = 'sc_last_email'; // pré-remplissage
}
