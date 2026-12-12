# Étape 5 – Examens et matières

## Fichiers
| Fichier | Rôle |
|---|---|
| `lib/screens/exams_screen.dart` | Écran à 2 onglets, recherche, filtre semestre, fiche matière (bottom sheet), classe `SubjectInfo` |
| `lib/screens/dashboard_screen.dart` | La tuile « Examens » et la carte J-X ouvrent désormais cet écran |
| `test/exams_test.dart` | 4 tests de widgets |

## Vérifications
Écrit sans pouvoir exécuter Flutter : **ni `flutter analyze` ni `flutter test` n'ont été lancés**.
À faire : `flutter analyze`, `flutter test` (attendu : 51 tests), puis essai sur Android.

## Scénario manuel
1. Accueil → tuile « Examens » : liste triée par date, pastilles J-X (orange si ≤ 7 jours).
2. Filtre « Semestre 2 » : seuls 2 examens restent.
3. Recherche « mining » puis « zzzz » (état « Aucun résultat »).
4. Onglet « Matières » → appui sur une matière : fiche détaillée.

## Questions probables
- Pourquoi `SubjectInfo` n'est-il pas une table SQLite ? C'est un résumé calculé à partir des cours, examens et devoirs : pas de données dupliquées.
- Pourquoi un seul état de recherche pour deux onglets ? Il est remonté dans le parent des deux (`setState`), qui filtre les deux listes.
