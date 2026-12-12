import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'helpers/pump_shell.dart';

void main() {
  setUpAll(() => initializeDateFormatting('fr_FR'));

  Future<void> openExams(WidgetTester tester) async {
    await pumpShell(tester);
    // La carte « J-X » du haut du tableau de bord ouvre l'écran. (La tuile
    // « Examens » de la grille est plus bas : ListView ne la construit pas
    // tant qu'elle n'est pas proche de l'écran.)
    await tester.tap(find.textContaining('Examen :'));
    await tester.pumpAndSettle();
  }

  testWidgets('l\'écran liste les examens avec compte à rebours', (
    tester,
  ) async {
    await openExams(tester);

    expect(find.text('Examens et matières'), findsOneWidget);
    // Les premiers examens (triés par date) sont visibles sans défiler ;
    // ListView ne construit pas les cartes situées plus bas.
    expect(find.text('Programmation Python'), findsOneWidget);
    expect(find.text('Cloud Computing'), findsOneWidget);
    expect(find.text('J-12'), findsOneWidget);
  });

  testWidgets('le filtre Semestre 2 ne garde que ses examens', (tester) async {
    await openExams(tester);

    await tester.tap(find.text('Semestre 2'));
    await tester.pumpAndSettle();

    expect(find.text('Gestion de projet'), findsOneWidget);
    expect(find.text('E-marketing'), findsOneWidget);
    expect(find.text('Cloud Computing'), findsNothing);
  });

  testWidgets('la recherche filtre et affiche « Aucun résultat »', (
    tester,
  ) async {
    await openExams(tester);

    await tester.enterText(find.byType(TextField), 'mining');
    await tester.pumpAndSettle();
    expect(find.text('Data Mining'), findsOneWidget);
    expect(find.text('Cloud Computing'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pumpAndSettle();
    expect(find.text('Aucun résultat'), findsOneWidget);
  });

  testWidgets('l\'onglet Matières ouvre la fiche d\'une matière', (
    tester,
  ) async {
    await openExams(tester);

    await tester.tap(find.text('Matières'));
    await tester.pumpAndSettle();
    // Cette matière a des cours mais aucun examen planifié.
    expect(find.text('Anglais des affaires'), findsOneWidget);
    expect(find.text('Sans examen planifié'), findsOneWidget);

    await tester.tap(find.text('Anglais des affaires'));
    await tester.pumpAndSettle();
    expect(find.text('Séances'), findsOneWidget);
    expect(find.textContaining('de cours par semaine'), findsOneWidget);
  });
}
