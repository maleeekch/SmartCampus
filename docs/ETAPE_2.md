# Étape 2 : Données SQLite, Tableau de bord, Navigation

## Fichiers

| Fichier | Rôle | Notions montrées |
|---|---|---|
| `services/campus_repository.dart` | **Interface** d'accès aux données | Abstraction, inversion de dépendance |
| `services/database_service.dart` | Implémentation SQLite : tables, données de démo, requêtes | `sqflite`, transactions, requêtes paramétrées `?` |
| `utils/demo_data.dart` | Cours, examens, événements, devoirs de démonstration | Dates calculées à partir du 1er lancement |
| `utils/date_formatter.dart` | « Aujourd'hui », « Dans 25 min », « J-10 »… | `intl`, fonctions pures testables |
| `providers/load_state.dart` | Chargement / erreur communs | `mixin` |
| `providers/schedule_provider.dart` | Emploi du temps, prochaine séance | Logique métier testable (`now` en paramètre) |
| `providers/task_provider.dart` | Devoirs, progression, cocher | Mise à jour optimiste + retour arrière |
| `providers/exam_provider.dart` | Prochain examen | — |
| `providers/event_provider.dart` | Événements, favoris | Mise à jour optimiste |
| `screens/main_shell.dart` | Barre de navigation + 4 onglets | `NavigationBar`, `IndexedStack`, `PopScope`, `Badge`, `context.select` |
| `screens/dashboard_screen.dart` | Tableau de bord | `ListView`, `GridView`, `Row`/`Expanded`, `IntrinsicHeight`, `RefreshIndicator`, `Timer` |
| `screens/schedule_screen.dart` | Planning v1 (semaine en liste) | — |
| `screens/tasks_screen.dart` | Devoirs v1 (progression + liste) | `ListView.separated` |
| `screens/profile_screen.dart` | Profil v1 + déconnexion | `Stack` + `Positioned`, `AlertDialog` |
| `widgets/next_course_card.dart` | Carte « Prochain cours » | `Stack`, `Ink` + `InkWell` sur dégradé |
| `widgets/dashboard_stat_card.dart` | Carte statistique | `AnimatedSwitcher` |
| `widgets/task_tile.dart` | Devoir à cocher | `Checkbox`, `InkWell` |
| `widgets/event_card.dart` | Carte événement | `GestureDetector` : `onTap` + `onDoubleTap`, `AnimatedScale` |
| `widgets/quick_access_tile.dart` | Raccourci de la grille | `Badge` |
| `widgets/detail_sheets.dart` | Examens, détails d'événement, favoris | `showModalBottomSheet`, `Consumer` |
| `widgets/state_views.dart` | États vide / erreur, titres de section | — |
| `test/fakes/in_memory_repository.dart` | Faux repository pour les tests | Intérêt de l'interface |

Supprimé : `screens/home_screen.dart` (accueil provisoire de l'étape 1), remplacé par `MainShell` + `DashboardScreen`.

## Installation de cette étape

1. Remplace les dossiers `lib/` et `test/` **en entier** (un fichier a été supprimé), ainsi que `pubspec.yaml`, `README.md` et `docs/`.
2. Puis :

```bash
flutter pub get
dart format .
flutter analyze
flutter test
flutter run
```

Les comptes créés à l'étape 1 restent valables. La base SQLite est créée au premier lancement de cette version.

## Scénario de test manuel

1. Se connecter → le tableau de bord se charge (salutation, prochain cours, statistiques).
2. Cocher un devoir dans « Devoirs à rendre » → le compteur, le pourcentage et la pastille de l'onglet Tâches changent en même temps ; « Annuler » le remet.
3. Appuyer sur la carte examen → feuille des examens à venir avec J-n.
4. Double appui sur un événement → cœur animé ; la pastille « Favoris » de la grille augmente. Appui simple → détails.
5. « Événements » dans la grille → la page défile jusqu'à la section.
6. Tirer la page vers le bas → rechargement.
7. Onglets Planning / Tâches / Profil ; bouton retour Android depuis un onglet → retour à l'Accueil.
8. Fermer et relancer l'app → les devoirs cochés et les favoris sont conservés (SQLite).
9. Se déconnecter, créer un 2e compte → il a ses propres devoirs.

## Questions probables du professeur

**Pourquoi plusieurs providers au lieu d'un seul ?** Chaque provider gère un domaine (planning, devoirs, examens, événements). Un écran n'écoute que ce dont il a besoin, et le code reste court et lisible.

**Pourquoi une interface `CampusRepository` ?** Les providers ne dépendent pas de SQLite. Dans les tests, on passe une version en mémoire (sqflite ne fonctionne pas dans `flutter test`). Plus tard, une API REST pourrait remplacer SQLite sans toucher aux écrans.

**Qu'est-ce qu'une mise à jour optimiste ?** On change l'interface tout de suite, puis on écrit en base. Si l'écriture échoue, on remet l'ancienne valeur et on affiche un message. L'application paraît instantanée sans cacher les erreurs.

**Pourquoi `addPostFrameCallback` dans `MainShell` ?** Le chargement appelle `notifyListeners()`. Le faire pendant la construction de l'arbre de widgets déclencherait une erreur, donc on attend la fin du premier affichage.

**Pourquoi `IndexedStack` ?** Les quatre onglets restent en mémoire : on retrouve la position de défilement en revenant sur un onglet.

**Pourquoi `now` en paramètre de `nextSession` ?** Pour tester la logique avec une date fixe (« lundi 9 h → cours en cours »), sans dépendre de l'heure réelle.

## Prochaines étapes

- **Étape 3** : Planning complet (sélecteur de jour, balayage horizontal `onHorizontalDragEnd`, écran de détails d'un cours).
- **Étape 4** : Devoirs complets (formulaire d'ajout/modification, `RadioListTile` de priorité, appui prolongé pour modifier/supprimer, filtres).
