import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'helpers/pump_shell.dart';

void main() {
  setUpAll(() => initializeDateFormatting('fr_FR'));

  Future<void> openTasks(WidgetTester tester) async {
    await pumpShell(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Tâches'),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('le formulaire refuse un devoir incomplet', (tester) async {
    await openTasks(tester);
    await tester.tap(find.text('Nouveau devoir'));
    await tester.pumpAndSettle();

    final Finder submit = find.text('Ajouter le devoir');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(find.text('Le titre est obligatoire'), findsOneWidget);
    expect(find.text('Choisissez une matière'), findsWidgets);
    expect(find.text('Choisissez une date limite'), findsOneWidget);
  });

  testWidgets('ajouter un devoir depuis le formulaire', (tester) async {
    await openTasks(tester);
    await tester.tap(find.text('Nouveau devoir'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Devoir de test');

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownMenuItem<String>).last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Choisir une date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    final Finder submit = find.text('Ajouter le devoir');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(find.text('Devoir de test'), findsOneWidget);
    expect(find.text('Devoir ajouté.'), findsOneWidget);
  });

  testWidgets('la recherche filtre la liste', (tester) async {
    await openTasks(tester);
    expect(find.text('Rapport du mini-projet'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Rapport');
    await tester.pumpAndSettle();

    expect(find.text('Rapport du mini-projet'), findsOneWidget);
    expect(find.text('Lire le chapitre 2'), findsNothing);

    await tester.enterText(find.byType(TextField).first, 'zzzz');
    await tester.pumpAndSettle();
    expect(find.text('Aucun résultat'), findsOneWidget);
  });

  testWidgets('le filtre « Terminés » ne garde que les devoirs faits', (
    tester,
  ) async {
    await openTasks(tester);
    expect(find.byType(Checkbox), findsNWidgets(4));

    await tester.tap(find.text('Terminés'));
    await tester.pumpAndSettle();
    expect(find.byType(Checkbox), findsNWidgets(1));

    await tester.tap(find.text('En cours'));
    await tester.pumpAndSettle();
    expect(find.byType(Checkbox), findsNWidgets(3));
  });

  testWidgets('appui prolongé : supprimer puis rétablir', (tester) async {
    await openTasks(tester);
    const String title = 'Rapport du mini-projet';

    await tester.longPress(find.text(title));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();

    // Boîte de confirmation.
    await tester.tap(find.widgetWithText(TextButton, 'Supprimer'));
    await tester.pumpAndSettle();

    expect(find.text(title), findsNothing);
    expect(find.text('Devoir supprimé.'), findsOneWidget);

    await tester.tap(find.text('Rétablir'));
    await tester.pumpAndSettle();
    expect(find.text(title), findsOneWidget);
  });

  testWidgets('appui sur un devoir : détails puis modification', (
    tester,
  ) async {
    await openTasks(tester);
    await tester.tap(find.text('Rapport du mini-projet'));
    await tester.pumpAndSettle();
    expect(find.text('Détails du devoir'), findsOneWidget);

    await tester.tap(find.byTooltip('Modifier'));
    await tester.pumpAndSettle();
    expect(find.text('Modifier le devoir'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).first,
      'Rapport final',
    );
    final Finder save = find.text('Enregistrer');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.text('Rapport final'), findsOneWidget);
    expect(find.text('Rapport du mini-projet'), findsNothing);
  });
}
