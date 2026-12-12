import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_campus/models/user_model.dart';
import 'package:smart_campus/services/auth_service.dart';
import 'package:smart_campus/services/storage_service.dart';

void main() {
  late AuthService auth;

  setUp(() async {
    // SharedPreferences en mémoire : chaque test part d'un stockage vide.
    SharedPreferences.setMockInitialValues({});
    auth = AuthService(await StorageService.init());
  });

  Future<UserModel> registerMalek() => auth.register(
    firstName: 'Malek',
    lastName: 'Chouat',
    email: 'Malek@ESCS.tn',
    password: 'campus2026',
    program: 'Informatique de Gestion',
    level: StudyLevel.l3,
  );

  test(
    "l'inscription normalise l'email et ne stocke pas le mot de passe",
    () async {
      final UserModel user = await registerMalek();
      expect(user.email, 'malek@escs.tn');
      expect(user.passwordHash, isNot(contains('campus2026')));
      expect(user.passwordHash.length, 64); // SHA-256 en hexadécimal
    },
  );

  test('refuse un deuxième compte avec le même email', () async {
    await registerMalek();
    await expectLater(registerMalek(), throwsA(isA<AuthException>()));
  });

  test('connexion : bon et mauvais mot de passe', () async {
    await registerMalek();
    final UserModel user = await auth.login(
      email: 'malek@escs.tn',
      password: 'campus2026',
      rememberMe: false,
    );
    expect(user.firstName, 'Malek');
    await expectLater(
      auth.login(
        email: 'malek@escs.tn',
        password: 'mauvais123',
        rememberMe: false,
      ),
      throwsA(isA<AuthException>()),
    );
  });

  test('« Rester connecté » mémorise la session, logout l\'efface', () async {
    await registerMalek();
    await auth.login(
      email: 'malek@escs.tn',
      password: 'campus2026',
      rememberMe: true,
    );
    expect(auth.restoreSession()?.email, 'malek@escs.tn');

    await auth.logout();
    expect(auth.restoreSession(), isNull);
    expect(auth.lastEmail, 'malek@escs.tn'); // gardé pour le pré-remplissage
  });

  test('sans « Rester connecté », aucune session restaurée', () async {
    await registerMalek();
    await auth.login(
      email: 'malek@escs.tn',
      password: 'campus2026',
      rememberMe: false,
    );
    expect(auth.restoreSession(), isNull);
  });
}
