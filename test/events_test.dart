import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:smart_campus/providers/event_provider.dart';
import 'package:smart_campus/screens/events_screen.dart';
import 'package:smart_campus/services/external_actions.dart';
import 'package:smart_campus/theme/app_theme.dart';

import 'fakes/fake_external_actions.dart';
import 'fakes/in_memory_repository.dart';

Future<FakeExternalActions> pumpEvents(
  WidgetTester tester, {
  bool favoritesOnly = false,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);

  final FakeExternalActions actions = FakeExternalActions();
  final EventProvider events = EventProvider(InMemoryCampusRepository());
  await events.load();

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: events),
        Provider<ExternalActions>.value(value: actions),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: EventsScreen(initialFavoritesOnly: favoritesOnly),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return actions;
}

/// Appui sur une carte : le GestureDetector attend la fin du délai de double
/// appui (~300 ms) avant de valider un appui simple ; pumpAndSettle seul
/// n'avance pas ce minuteur.
Future<void> tapCard(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => initializeDateFormatting('fr_FR'));

  testWidgets('affiche la liste des événements', (tester) async {
    await pumpEvents(tester);
    expect(find.text("Conférence : l'IA au service du e-commerce"), findsOneWidget);
    expect(find.text('Tournoi de football inter-classes'), findsOneWidget);
  });

  testWidgets('le filtre de catégorie masque les autres événements', (
    tester,
  ) async {
    await pumpEvents(tester);
    final Finder sport = find.widgetWithText(ChoiceChip, 'Sport');
    await tester.ensureVisible(sport); // pastille hors écran (défilement latéral)
    await tester.tap(sport);
    await tester.pumpAndSettle();
    expect(find.text('Tournoi de football inter-classes'), findsOneWidget);
    expect(find.text('Hackathon E-Business 24 h'), findsNothing);
  });

  testWidgets('la recherche filtre par titre', (tester) async {
    await pumpEvents(tester);
    await tester.enterText(find.byType(TextField), 'hackathon');
    await tester.pumpAndSettle();
    expect(find.text('Hackathon E-Business 24 h'), findsOneWidget);
    expect(find.text('Tournoi de football inter-classes'), findsNothing);
  });

  testWidgets('une recherche sans résultat affiche un état vide', (
    tester,
  ) async {
    await pumpEvents(tester);
    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pumpAndSettle();
    expect(find.text('Aucun résultat'), findsOneWidget);
  });

  testWidgets('favori : le cœur ajoute puis le filtre Favoris le liste', (
    tester,
  ) async {
    await pumpEvents(tester);
    await tester.tap(find.byTooltip('Ajouter aux favoris').first);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Retirer des favoris'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterChip, 'Favoris'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Retirer des favoris'), findsOneWidget);
    expect(find.byTooltip('Ajouter aux favoris'), findsNothing);
  });

  testWidgets('sans favori, le filtre Favoris affiche « Aucun favori »', (
    tester,
  ) async {
    await pumpEvents(tester, favoritesOnly: true);
    expect(find.text('Aucun favori'), findsOneWidget);
  });

  testWidgets('un double appui bascule le favori', (tester) async {
    await pumpEvents(tester);
    final Finder card = find.text("Conférence : l'IA au service du e-commerce");
    await tester.tap(card);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(card);
    await tester.pumpAndSettle();
    // Le double appui ne doit pas ouvrir les détails.
    expect(find.text("Détails de l'événement"), findsNothing);
    expect(find.byTooltip('Retirer des favoris'), findsOneWidget);
  });

  testWidgets('les détails proposent Partager et le lien', (tester) async {
    final FakeExternalActions actions = await pumpEvents(tester);
    await tapCard(tester, find.text("Conférence : l'IA au service du e-commerce"));
    expect(find.text("Détails de l'événement"), findsOneWidget);

    await tester.ensureVisible(find.text('Partager'));
    await tester.tap(find.text('Partager'));
    await tester.pumpAndSettle();
    expect(actions.shared, hasLength(1));
    expect(actions.shared.first, contains('Amphi A'));
    expect(actions.shared.first, contains('SmartCampus'));

    await tester.ensureVisible(find.text('Ouvrir le lien'));
    await tester.tap(find.text('Ouvrir le lien'));
    await tester.pumpAndSettle();
    expect(actions.opened.single.toString(), contains('conference-ia'));
  });

  testWidgets('un échec d’ouverture du lien affiche un message', (
    tester,
  ) async {
    final FakeExternalActions actions = await pumpEvents(tester);
    actions.openResult = false;
    await tapCard(tester, find.text("Conférence : l'IA au service du e-commerce"));
    await tester.ensureVisible(find.text('Ouvrir le lien'));
    await tester.tap(find.text('Ouvrir le lien'));
    await tester.pump();
    expect(find.text("Impossible d'ouvrir le lien."), findsOneWidget);
  });

  testWidgets('pas de bouton lien pour un événement sans lien', (
    tester,
  ) async {
    await pumpEvents(tester);
    await tapCard(tester, find.text('Tournoi de football inter-classes'));
    expect(find.text("Détails de l'événement"), findsOneWidget);
    expect(find.text('Ouvrir le lien'), findsNothing);
  });
}
