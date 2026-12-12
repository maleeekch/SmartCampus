# SmartCampus

*Votre université dans votre poche* : application Android Flutter, projet universitaire en binôme.

> Les cours, examens, événements et positions du campus sont des données de démonstration.

## Fonctionnalités
- Inscription, connexion, session mémorisée
- Tableau de bord, planning par balayage, détails des cours
- Devoirs : ajout, modification, suppression, recherche, filtres
- Examens et matières, événements (favoris, partage, liens)
- Carte du campus (OpenStreetMap), position, météo (API Open-Meteo)
- Profil avec photo, thème clair ou sombre, préférences de notification (aucune notification envoyée)

## Technique
Provider, SQLite (`sqflite`), SharedPreferences, `flutter_map`, `geolocator`, `http`, `image_picker`, `share_plus`, `url_launcher`.

## Lancer le projet
```
flutter pub get
flutter analyze
flutter test
flutter run
```

## Générer l'APK
```
flutter build apk --release
```
Fichier produit : `build/app/outputs/flutter-apk/app-release.apk`
