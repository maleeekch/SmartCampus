import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';

/// État d'authentification partagé par toute l'application.
///
/// Pourquoi Provider ici plutôt que setState ? L'utilisateur connecté est
/// lu par plusieurs écrans (Splash, Login, Dashboard, Profil…). Avec
/// setState, il faudrait le passer de constructeur en constructeur. Avec un
/// ChangeNotifier placé au sommet de l'arbre, chaque écran le lit
/// directement, et `notifyListeners()` reconstruit automatiquement les
/// widgets qui l'écoutent.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._service);

  final AuthService _service;

  UserModel? _user;
  bool _isLoading = false;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  String? get lastEmail => _service.lastEmail;

  /// Appelé par le Splash : restaure la session si « Rester connecté »
  /// avait été coché. Renvoie true si un utilisateur est connecté.
  bool tryRestoreSession() {
    _user = _service.restoreSession();
    notifyListeners();
    return _user != null;
  }

  Future<void> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    await _run(() async {
      _user = await _service.login(
        email: email,
        password: password,
        rememberMe: rememberMe,
      );
    });
  }

  /// Crée le compte sans connecter l'utilisateur : il revient sur l'écran
  /// de connexion avec son email pré-rempli (retour de données via pop).
  Future<UserModel> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String program,
    required StudyLevel level,
  }) async {
    late UserModel created;
    await _run(() async {
      created = await _service.register(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
        program: program,
        level: level,
      );
    });
    return created;
  }

  String? get photo => _user == null ? null : _service.readPhoto(_user!.id);

  Future<void> updateProfile(UserModel updated, {String? photo}) async {
    await _service.updateUser(updated);
    if (photo != null) await _service.savePhoto(updated.id, photo);
    _user = updated;
    notifyListeners();
  }

  Future<void> logout() async {
    await _service.logout();
    _user = null;
    notifyListeners();
  }

  /// Gère l'indicateur de chargement autour d'une opération asynchrone.
  /// Les erreurs (AuthException) sont relancées pour que l'écran affiche
  /// le message à l'utilisateur.
  Future<void> _run(Future<void> Function() action) async {
    _isLoading = true;
    notifyListeners();
    try {
      await action();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
