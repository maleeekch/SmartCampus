/// Fonctions de validation des formulaires.
///
/// Chaque fonction suit la signature attendue par `TextFormField.validator` :
/// elle renvoie `null` si la valeur est correcte, sinon le message d'erreur
/// à afficher sous le champ.
class Validators {
  Validators._();

  static final RegExp _emailRegExp = RegExp(
    r'^[\w.+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}$',
  );

  // Lettres (accents compris), espaces, apostrophes et traits d'union.
  static final RegExp _nameRegExp = RegExp(r"^[A-Za-zÀ-ÖØ-öø-ÿ' -]+$");

  static String? requiredField(String? value, {String field = 'Ce champ'}) {
    if (value == null || value.trim().isEmpty) {
      return '$field est obligatoire';
    }
    return null;
  }

  static String? name(String? value, {String field = 'Le nom'}) {
    final String? empty = requiredField(value, field: field);
    if (empty != null) return empty;
    final String v = value!.trim();
    if (v.length < 2) return '$field doit contenir au moins 2 caractères';
    if (!_nameRegExp.hasMatch(v)) {
      return '$field contient des caractères invalides';
    }
    return null;
  }

  static String? email(String? value) {
    final String? empty = requiredField(value, field: "L'email");
    if (empty != null) return empty;
    if (!_emailRegExp.hasMatch(value!.trim())) {
      return 'Adresse email invalide';
    }
    return null;
  }

  /// Mot de passe : 8 caractères minimum, au moins une lettre et un chiffre.
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le mot de passe est obligatoire';
    }
    if (value.length < 8) return 'Au moins 8 caractères';
    if (!RegExp(r'[A-Za-z]').hasMatch(value)) return 'Au moins une lettre';
    if (!RegExp(r'\d').hasMatch(value)) return 'Au moins un chiffre';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Confirmez le mot de passe';
    if (value != original) return 'Les mots de passe ne correspondent pas';
    return null;
  }

  /// Score de robustesse de 0 à 4, affiché sous le champ mot de passe.
  static int passwordStrength(String value) {
    int score = 0;
    if (value.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(value) && RegExp(r'[a-z]').hasMatch(value)) {
      score++;
    }
    if (RegExp(r'\d').hasMatch(value)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(value)) score++;
    return score;
  }
}
