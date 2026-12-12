import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../models/user_model.dart';
import '../utils/constants.dart';
import 'storage_service.dart';

/// Erreur métier d'authentification, avec un message lisible par l'utilisateur.
class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Authentification **locale** (comptes stockés sur l'appareil).
///
/// Limite assumée de la version 1 : il n'y a pas de serveur. Les comptes
/// sont enregistrés dans SharedPreferences, mot de passe haché en SHA-256.
/// C'est suffisant pour une démonstration, mais une vraie université
/// utiliserait un serveur d'authentification (ex. Firebase Auth, API REST).
class AuthService {
  AuthService(this._storage);

  final StorageService _storage;

  /// Empreinte du mot de passe. L'email sert de « sel » : deux comptes
  /// avec le même mot de passe n'ont pas la même empreinte.
  static String hashPassword(String email, String password) {
    final List<int> bytes = utf8.encode('${email.toLowerCase()}:$password');
    return sha256.convert(bytes).toString();
  }

  /// Lit tous les comptes enregistrés (indexés par email).
  Map<String, UserModel> _readUsers() {
    final String? raw = _storage.getString(AppConstants.prefsUsers);
    if (raw == null || raw.isEmpty) return {};
    try {
      final Map<String, dynamic> decoded =
          jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map(
        (email, data) =>
            MapEntry(email, UserModel.fromMap(data as Map<String, dynamic>)),
      );
    } on FormatException {
      // Données corrompues : on repart d'une base vide plutôt que de planter.
      return {};
    }
  }

  Future<void> _writeUsers(Map<String, UserModel> users) {
    final String raw = jsonEncode(
      users.map((email, user) => MapEntry(email, user.toMap())),
    );
    return _storage.setString(AppConstants.prefsUsers, raw);
  }

  Future<UserModel> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String program,
    required StudyLevel level,
  }) async {
    final String key = email.trim().toLowerCase();
    final Map<String, UserModel> users = _readUsers();
    if (users.containsKey(key)) {
      throw const AuthException('Un compte existe déjà avec cet email');
    }
    final UserModel user = UserModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      email: key,
      program: program,
      level: level,
      passwordHash: hashPassword(key, password),
      createdAt: DateTime.now(),
    );
    users[key] = user;
    await _writeUsers(users);
    await _storage.setString(AppConstants.prefsLastEmail, key);
    return user;
  }

  Future<UserModel> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    final String key = email.trim().toLowerCase();
    final UserModel? user = _readUsers()[key];
    // Même message dans les deux cas : on ne révèle pas si l'email existe.
    if (user == null || user.passwordHash != hashPassword(key, password)) {
      throw const AuthException('Email ou mot de passe incorrect');
    }
    await _storage.setString(AppConstants.prefsLastEmail, key);
    if (rememberMe) {
      await _storage.setString(AppConstants.prefsSession, key);
    } else {
      await _storage.remove(AppConstants.prefsSession);
    }
    return user;
  }

  /// Utilisateur dont la session a été mémorisée (« Rester connecté »).
  Future<void> updateUser(UserModel user) async {
    final users = _readUsers();
    users[user.email] = user;
    await _writeUsers(users);
  }

  /// Photo de profil encodée en base64, une par compte.
  String? readPhoto(String id) => _storage.getString('photo_$id');

  Future<void> savePhoto(String id, String data) =>
      _storage.setString('photo_$id', data);

  UserModel? restoreSession() {
    final String? email = _storage.getString(AppConstants.prefsSession);
    if (email == null) return null;
    return _readUsers()[email];
  }

  String? get lastEmail => _storage.getString(AppConstants.prefsLastEmail);

  Future<void> logout() => _storage.remove(AppConstants.prefsSession);
}
