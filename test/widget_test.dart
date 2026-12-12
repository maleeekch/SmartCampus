import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_campus/providers/auth_provider.dart';
import 'package:smart_campus/routes/app_routes.dart';
import 'package:smart_campus/screens/login_screen.dart';
import 'package:smart_campus/services/auth_service.dart';
import 'package:smart_campus/services/storage_service.dart';
import 'package:smart_campus/theme/app_theme.dart';

/// Monte l'application directement sur l'écran de connexion (sans le
/// splash et sa temporisation).
Future<void> pumpLogin(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  final StorageService storage = await StorageService.init();
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => AuthProvider(AuthService(storage)),
      child: MaterialApp(
        theme: AppTheme.light,
        // home (et non initialRoute) : « /login » ferait aussi empiler « / »,
        // donc le splash et son timer de 2,2 s.
        home: const LoginScreen(),
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => initializeDateFormatting('fr_FR'));

  testWidgets('Connexion : les erreurs de validation s\'affichent', (
    tester,
  ) async {
    await pumpLogin(tester);

    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(find.text("L'email est obligatoire"), findsOneWidget);
    expect(find.text('Le mot de passe est obligatoire'), findsOneWidget);
  });

  testWidgets('Connexion : identifiants inconnus → bandeau d\'erreur', (
    tester,
  ) async {
    await pumpLogin(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'x@escs.tn');
    await tester.enterText(find.byType(TextFormField).at(1), 'campus2026');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(find.text('Email ou mot de passe incorrect'), findsOneWidget);
  });

  testWidgets(
    'Inscription puis retour : l\'email créé revient pré-rempli (pop avec résultat)',
    (tester) async {
      await pumpLogin(tester);

      await tester.tap(find.text('Créer un compte'));
      await tester.pumpAndSettle();
      expect(find.text('Créer mon compte'), findsOneWidget);

      final Finder fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Malek'); // Prénom
      await tester.enterText(fields.at(1), 'Chouat'); // Nom
      await tester.enterText(fields.at(2), 'malek@escs.tn'); // Email

      // Filière (menu déroulant)
      await tester.tap(find.text('Choisissez votre filière'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Informatique de Gestion').last);
      await tester.pumpAndSettle();

      // Niveau L3 (RadioListTile)
      await tester.ensureVisible(find.text('L3'));
      await tester.tap(find.text('L3'));
      await tester.pumpAndSettle();
      expect(find.text('3e année Licence'), findsOneWidget);

      await tester.enterText(fields.at(3), 'campus2026'); // Mot de passe
      await tester.enterText(fields.at(4), 'campus2026'); // Confirmation

      // Conditions (CheckboxListTile)
      final Finder terms = find.text("J'accepte les conditions d'utilisation");
      await tester.ensureVisible(terms);
      await tester.tap(terms);
      await tester.pumpAndSettle();

      final Finder submit = find.text('Créer mon compte');
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();

      // De retour sur la connexion, avec l'email transmis par Navigator.pop.
      expect(find.text('Se connecter'), findsOneWidget);
      expect(find.text('malek@escs.tn'), findsOneWidget);
      expect(
        find.text('Compte créé ! Connectez-vous avec votre mot de passe.'),
        findsOneWidget,
      );
    },
  );
}
