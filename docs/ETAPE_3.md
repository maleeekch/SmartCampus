# Étape 3 : Planning complet et détails d'un cours

## Fichiers

| Fichier | Rôle | Notions |
|---|---|---|
| `screens/schedule_screen.dart` | Planning : bandeau de semaine, résumé du jour, liste des séances | `StatefulWidget`, `setState`, `GestureDetector.onHorizontalDragEnd`, `AnimatedSwitcher`, `InkWell`, `Navigator.push` avec `await` |
| `screens/course_details_screen.dart` | Détails d'une séance | Données reçues par constructeur, `Navigator.pop(context, valeur)`, `context.watch` |
| `widgets/course_card.dart` | Carte de séance + couleurs par type (Cours / TD / TP) | `StatelessWidget`, `IntrinsicHeight`, `Row` |
| `screens/main_shell.dart` | Passe `onNavigate` au Planning | Callback |
| `test/schedule_test.dart` | Balayage, ouverture des détails, retour de donnée | Tests de widgets |
| `test/helpers/pump_shell.dart` | Montage partagé du shell pour les tests | — |

## Installation

Remplace `lib/`, `test/`, `README.md` et `docs/` par ceux du zip (aucune nouvelle dépendance, `pubspec.yaml` inchangé), puis :

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Scénario de test manuel

1. Onglet **Planning** : le jour d'aujourd'hui est sélectionné, le bandeau montre la semaine.
2. **Balayer** la liste vers la gauche → jour suivant ; vers la droite → jour précédent. La liste glisse. Passer d'une semaine à l'autre en continuant à balayer.
3. Appuyer sur un jour du bandeau, sur les flèches, puis sur « Aujourd'hui ».
4. Dimanche : message « Pas de cours ce jour ».
5. Appuyer sur un cours → détails (horaire, durée, salle, enseignant, devoirs liés).
6. Cocher un devoir lié dans les détails, revenir : la progression a changé partout.
7. « Voir tous mes devoirs » → retour au Planning puis bascule sur l'onglet Tâches.

## Questions probables du professeur

**Comment fonctionne le balayage ?** `GestureDetector.onHorizontalDragEnd` reçoit un `DragEndDetails`. `primaryVelocity` est négative si le doigt va vers la gauche. Au-delà de 250 px/s, on change de jour avec `setState`.

**Pourquoi `HitTestBehavior.opaque` ?** Sans cela, un balayage sur une zone vide (jour sans cours) ne serait pas détecté.

**Comment le sens de la transition est-il géré ?** On mémorise `_direction` (+1 ou -1). `AnimatedSwitcher` anime le nouvel écran depuis ce côté, et l'ancien sort du côté opposé.

**Comment l'écran de détails renvoie-t-il une donnée ?** `Navigator.pop(context, ShellTab.tasks)`. Côté Planning, `await Navigator.push<ShellTab>(...)` reçoit cette valeur quand l'écran est fermé.

**Pourquoi `if (mounted)` après le `await` ?** L'écran a pu être détruit pendant l'attente : utiliser son `context` ensuite serait une erreur.

## Limites connues

- Le planning est hebdomadaire et identique chaque semaine (données de démo).
- Le balayage ne navigue pas entre les onglets, uniquement entre les jours.
- L'appui prolongé et les formulaires arrivent à l'étape 4 (devoirs).
