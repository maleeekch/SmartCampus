import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:smart_campus/screens/course_details_screen.dart';
import 'package:smart_campus/utils/date_formatter.dart';

import 'helpers/pump_shell.dart';

void main() {
  setUpAll(() => initializeDateFormatting('fr_FR'));

  Finder navItem(String label) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );

  String dayTitle(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('schedule-day-title'))).data!;

  Future<void> openPlanning(WidgetTester tester) async {
    await pumpShell(tester);
    await tester.tap(navItem('Planning'));
    await tester.pumpAndSettle();
  }

  testWidgets('le planning affiche aujourd\'hui puis change par balayage', (
    tester,
  ) async {
    await openPlanning(tester);
    final DateTime today = DateTime.now();
    expect(dayTitle(tester), DateFormatter.fullDate(today));

    // Doigt vers la gauche → jour suivant.
    await tester.fling(
      find.byKey(const Key('schedule-swipe-area')),
      const Offset(-300, 0),
      1000,
    );
    await tester.pumpAndSettle();
    expect(
      dayTitle(tester),
      DateFormatter.fullDate(today.add(const Duration(days: 1))),
    );

    // Doigt vers la droite deux fois : +1 -2 = hier.
    for (int i = 0; i < 2; i++) {
      await tester.fling(
        find.byKey(const Key('schedule-swipe-area')),
        const Offset(300, 0),
        1000,
      );
      await tester.pumpAndSettle();
    }
    expect(
      dayTitle(tester),
      DateFormatter.fullDate(today.subtract(const Duration(days: 1))),
    );

    // « Aujourd'hui » ramène au jour courant.
    await tester.tap(find.text("Aujourd'hui").last);
    await tester.pumpAndSettle();
    expect(dayTitle(tester), DateFormatter.fullDate(today));
  });

  testWidgets('un appui sur un cours ouvre les détails, puis retour', (
    tester,
  ) async {
    await openPlanning(tester);
    // Se placer sur le prochain lundi (jour avec 3 séances de démo).
    final DateTime today = DateTime.now();
    final int toMonday = (DateTime.monday - today.weekday + 7) % 7;
    for (int i = 0; i < toMonday; i++) {
      await tester.tap(find.byTooltip('Jour suivant'));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('Développement mobile').first);
    await tester.pumpAndSettle();
    expect(find.byType(CourseDetailsScreen), findsOneWidget);
    expect(find.text('Chaque semaine'), findsOneWidget);

    await tester.tap(find.byTooltip('Retour'));
    await tester.pumpAndSettle();
    expect(find.byType(CourseDetailsScreen), findsNothing);
  });

  testWidgets('« Voir tous mes devoirs » renvoie vers l\'onglet Tâches', (
    tester,
  ) async {
    await openPlanning(tester);
    final DateTime today = DateTime.now();
    final int toMonday = (DateTime.monday - today.weekday + 7) % 7;
    for (int i = 0; i < toMonday; i++) {
      await tester.tap(find.byTooltip('Jour suivant'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Développement mobile').first);
    await tester.pumpAndSettle();

    final Finder button = find.text('Voir tous mes devoirs');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(find.byType(CourseDetailsScreen), findsNothing);
    expect(find.text('Mes devoirs'), findsOneWidget);
  });
}
