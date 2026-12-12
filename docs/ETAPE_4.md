# Étape 4 – Devoirs (CRUD, filtres, recherche)

## Fichiers
| Fichier | Rôle |
|---|---|
| `lib/screens/tasks_screen.dart` | Liste, recherche, filtres, FAB, menu appui prolongé, suppression + « Rétablir » |
| `lib/screens/task_form_screen.dart` | Formulaire ajout / modification (retourne un `TaskModel`) |
| `lib/screens/task_details_screen.dart` | Détails ; renvoie `'edit'` / `'delete'` ; coche le devoir |
| `lib/providers/task_provider.dart` | + `addTask`, `updateTask`, `deleteTask` |
| `lib/widgets/task_tile.dart` | + `onOpen`, `onLongPress` (optionnels) |
| `test/tasks_test.dart` | 6 tests de widgets |

## Vérifications
Écrit sans pouvoir exécuter Flutter : **ni `flutter analyze` ni `flutter test` n'ont été lancés**. À faire :
`flutter analyze` puis `flutter test` (attendu : 47 tests), puis essai sur Android.

## Scénario manuel
1. Onglet Tâches → « Nouveau devoir » → valider vide : 3 messages d'erreur.
2. Remplir (titre, matière, date, priorité) → le devoir apparaît, la pastille et le % changent.
3. Appui sur un devoir → détails ; icône crayon → modifier.
4. Appui prolongé → Supprimer → confirmer → « Rétablir ».
5. Recherche « rapport » ; filtres En cours / Terminés.
6. Fermer et rouvrir l'app : les changements sont conservés (SQLite).

## Questions probables
- Pourquoi le formulaire renvoie-t-il le modèle au lieu d'écrire en base ? Séparation écran / données : seul le provider parle au repository.
- Pourquoi `setState` pour le filtre et Provider pour les devoirs ? Le filtre est local à l'écran ; les devoirs sont partagés (dashboard, badge, progression).
- Que fait « Rétablir » ? Réinsère le même modèle via `addTask`.
