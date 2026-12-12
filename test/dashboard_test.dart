import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'helpers/pump_shell.dart';

void main() {
  setUpAll(() => initializeDateFormatting('fr_FR'));

  testWidgets('le tableau de bord affiche les données chargées', (
    tester,
  ) async {
    await pumpShell(tester);

    expect(find.textContaining('Malek'), findsWidgets);
    expect(find.text('Devoirs à rendre'), findsOneWidget);
    expect(find.text('25 %'), findsOneWidget); // 1 devoir sur 4 terminé
    expect(find.text('Accès rapide'), findsOneWidget);
  });

  testWidgets('cocher un devoir met à jour la progression (Provider)', (
    tester,
  ) async {
    await pumpShell(tester);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    expect(find.text('50 %'), findsOneWidget);
    expect(find.text('Annuler'), findsOneWidget); // SnackBar d'annulation
  });

  testWidgets('la barre de navigation change d\'onglet', (tester) async {
    await pumpShell(tester);

    // « Profil » existe aussi dans la grille d'accès rapide : on cible
    // précisément le libellé situé dans la NavigationBar.
    Finder navItem(String label) => find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(label),
    );

    await tester.tap(navItem('Tâches'));
    await tester.pumpAndSettle();
    expect(find.text('Mes devoirs'), findsOneWidget);

    await tester.tap(navItem('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Se déconnecter'), findsOneWidget);
  });

  testWidgets('« Mes favoris » ouvre l\'écran des événements', (tester) async {
    await pumpShell(tester);
    await tester.scrollUntilVisible(
      find.text('Mes favoris'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Mes favoris'));
    await tester.pumpAndSettle();
    expect(find.text('Événements'), findsWidgets);
    expect(find.text('Aucun favori'), findsOneWidget);
  });
}
