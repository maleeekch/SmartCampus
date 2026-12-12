# Étape 6 – Événements (favoris, partage, liens)

## Ajouts
| Fichier | Rôle |
|---|---|
| `screens/events_screen.dart` | Liste complète : recherche, filtre catégorie, filtre Favoris, appui = détails, double appui = favori |
| `screens/event_details_screen.dart` | Détails, favori, **Partager** (share_plus), **Ouvrir le lien** (url_launcher, seulement si l'événement a un lien) |
| `services/external_actions.dart` | Interface `ExternalActions` + implémentation plugins (injectable → testable avec un faux) |
| `test/events_test.dart`, `test/fakes/fake_external_actions.dart` | 10 tests d'écran + faux services |

## Changements
- Le tableau de bord ouvre maintenant ces écrans (tuile Événements, « Mes favoris », carte d'événement) ; `widgets/detail_sheets.dart` supprimé (plus utilisé).
- Base SQLite passée en **version 2** : les bases existantes reçoivent les liens des événements de démonstration sans perdre favoris ni devoirs.
- Petites corrections : coefficient avec virgule, recherche des matières par salle.
- Les liens de démonstration pointent vers `example.org` : ce sont des exemples, pas de vrais événements.

## Vérification
Rien n'a pu être exécuté côté génération : à lancer sur votre machine
`flutter pub get`, `flutter analyze`, `flutter test`, puis test manuel sur l'émulateur
(partage et ouverture du lien ne sont **pas** couverts par les tests automatiques : ils utilisent un faux).

## Correctifs après le premier `flutter test`
- Tests : pastille « Sport » hors écran (`ensureVisible`) ; l'appui simple d'une carte attend ~300 ms (délai du double appui), le test attend donc 400 ms.
- Écran : le cœur est sorti de la zone `GestureDetector` pour ne pas subir ce délai.
