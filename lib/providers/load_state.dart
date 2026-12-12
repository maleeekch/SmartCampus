import 'package:flutter/foundation.dart';

/// Comportement commun aux providers qui chargent des données :
/// indicateur de chargement + message d'erreur.
///
/// Un `mixin` permet de réutiliser ce code dans plusieurs classes sans
/// héritage multiple. Les écrans affichent ainsi les trois états
/// classiques : chargement, erreur (avec « Réessayer ») et contenu.
mixin LoadState on ChangeNotifier {
  bool _isLoading = false;
  String? _error;
  bool _hasLoaded = false;

  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Vrai après le premier chargement réussi.
  bool get hasLoaded => _hasLoaded;

  @protected
  Future<void> runLoad(Future<void> Function() loader) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await loader();
      _hasLoaded = true;
    } catch (e) {
      // On ne masque pas l'erreur : elle est affichée à l'utilisateur.
      _error = 'Impossible de charger les données ($e)';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @protected
  void resetLoadState() {
    _isLoading = false;
    _error = null;
    _hasLoaded = false;
  }
}
