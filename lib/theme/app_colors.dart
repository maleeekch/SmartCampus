import 'package:flutter/material.dart';

/// Palette officielle de SmartCampus.
///
/// Toutes les couleurs de l'application passent par cette classe : on ne
/// code jamais une couleur « en dur » dans un écran. Changer une teinte ici
/// la change donc partout.
class AppColors {
  AppColors._(); // Classe utilitaire : pas d'instance.

  // Couleurs de marque
  static const Color primary = Color(0xFF173B67); // Bleu marine
  static const Color secondary = Color(0xFF3478C9); // Bleu vif
  static const Color success = Color(0xFF19A889); // Vert « terminé »
  static const Color warning = Color(0xFFF2A93B); // Orange « bientôt »
  static const Color error = Color(0xFFD64545); // Rouge erreurs

  // Surfaces (thème clair)
  static const Color background = Color(0xFFF2F6FC);
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFDCE4F0);

  // Textes (thème clair)
  static const Color textPrimary = Color(0xFF14213D);
  static const Color textSecondary = Color(0xFF5F6B7E);
  static const Color textHint = Color(0xFF98A2B3);

  // Surfaces (thème sombre)
  static const Color darkBackground = Color(0xFF0E1726);
  static const Color darkSurface = Color(0xFF17233A);
  static const Color darkBorder = Color(0xFF26344F);

  /// Dégradé utilisé pour le splash et les en-têtes.
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [secondary, primary],
  );
}
