# Étape 1 : Fondations, Splash, Connexion, Inscription

## Fichiers créés et rôle de chacun

| Fichier | Rôle | Notions Flutter montrées |
|---|---|---|
| `lib/main.dart` | Initialise les dates FR, SharedPreferences, Provider ; lance `MaterialApp` | `runApp`, `MultiProvider`, routes nommées |
| `lib/theme/app_colors.dart` | Palette (#173B67, #3478C9, #F2F6FC, #19A889…) | Centralisation du design |
| `lib/theme/app_text_styles.dart` | Typographie Poppins | `TextStyle` |
| `lib/theme/app_theme.dart` | `ThemeData` clair et sombre (boutons, champs, cartes) | Material 3, component themes |
| `lib/models/*.dart` | User, Course, Task, Exam, Event + `toMap`/`fromMap`/`copyWith` | Modèles Dart, enums |
| `lib/utils/validators.dart` | Règles de validation des formulaires | `validator` de `TextFormField` |
| `lib/utils/constants.dart` | Nom, slogan, filières, clés de stockage | — |
| `lib/services/storage_service.dart` | Surcouche de SharedPreferences | Séparation des responsabilités |
| `lib/services/auth_service.dart` | Inscription, connexion, session, hachage SHA-256 | Logique métier, exceptions |
| `lib/providers/auth_provider.dart` | État de l'utilisateur connecté + chargement | `ChangeNotifier`, `notifyListeners` |
| `lib/routes/app_routes.dart` | Routes nommées, transitions, page « introuvable » | `onGenerateRoute`, `settings.arguments` |
| `lib/screens/splash_screen.dart` | Animation + redirection | `StatefulWidget`, `AnimationController`, `Stack`, `pushReplacementNamed` |
| `lib/screens/login_screen.dart` | Connexion | `Form`, `GlobalKey<FormState>`, `TextEditingController`, `Checkbox`, `InkWell`, retour de données |
| `lib/screens/register_screen.dart` | Inscription | `Row`+`Expanded`, `DropdownButtonFormField`, `RadioGroup`/`RadioListTile`, `CheckboxListTile`, `FormField`, `Navigator.pop(context, email)` |
| `lib/screens/home_screen.dart` | Accueil **provisoire** (remplacé à l'étape 2) | `ListView`, `Card`, `AlertDialog`, `context.watch` |
| `lib/widgets/*.dart` | Logo (`Image.asset`), champ texte, champ mot de passe, bouton avec chargement, jauge, en-tête, bandeau d'erreur | `StatelessWidget` réutilisables |
| `test/*.dart` | Tests : validateurs, modèles, AuthService, parcours Connexion/Inscription | `flutter_test` |

## Commandes à exécuter (dans l'ordre)

```bash
flutter --version          # doit afficher Flutter ≥ 3.35
flutter create . --org tn.escs --project-name smart_campus --platforms android
flutter pub get
dart format .
flutter analyze            # attendu : uniquement des « info » material_ui si Flutter ≥ 3.47
flutter test               # 4 fichiers de tests
flutter run                # sur émulateur / téléphone Android
```

## Scénario de test manuel

1. Lancer l'app → le splash s'anime environ 2 s → écran de connexion.
2. Appuyer sur « Se connecter » sans rien saisir → messages d'erreur sous les champs.
3. « Créer un compte » → tester les erreurs (email invalide, mot de passe `abc`, confirmation différente, conditions non cochées).
4. Remplir correctement → retour sur la connexion, email pré-rempli, message « Compte créé ! ».
5. Saisir un mauvais mot de passe → bandeau rouge « Email ou mot de passe incorrect ».
6. Bon mot de passe avec « Rester connecté » coché → accueil.
7. Fermer complètement l'app et la relancer → retour direct à l'accueil (session mémorisée).
8. Déconnexion → confirmation → écran de connexion.

## Décisions techniques à savoir expliquer

- **Provider pour l'authentification** : l'utilisateur connecté est lu par plusieurs écrans ; le passer de constructeur en constructeur serait lourd. `setState` reste utilisé pour l'état visuel local.
- **Mot de passe haché** : on ne stocke que l'empreinte SHA-256 (`email:motdepasse`). Limite assumée : c'est une authentification locale de démonstration, pas un vrai serveur.
- **`RadioGroup`** : depuis Flutter 3.35, `groupValue`/`onChanged` sont portés par un `RadioGroup` parent ; les anciens paramètres de `RadioListTile` sont dépréciés.
- **Police embarquée** plutôt que `google_fonts` : pas de téléchargement à l'exécution, rendu identique hors ligne.
- **Accueil provisoire** : il permet de tester tout le parcours d'authentification dès l'étape 1 ; il sera remplacé par le vrai Dashboard.
