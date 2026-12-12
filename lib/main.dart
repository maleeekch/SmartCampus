import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/event_provider.dart';
import 'providers/exam_provider.dart';
import 'providers/schedule_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/task_provider.dart';
import 'routes/app_routes.dart';
import 'services/auth_service.dart';
import 'services/campus_repository.dart';
import 'services/database_service.dart';
import 'services/external_actions.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';
import 'utils/constants.dart';

/// Point d'entrée. main.dart reste volontairement court : il initialise les
/// services, installe les providers et lance l'application. Les écrans,
/// thèmes et routes sont dans leurs dossiers respectifs.
Future<void> main() async {
  // Obligatoire avant d'utiliser des plugins (SharedPreferences) dans main.
  WidgetsFlutterBinding.ensureInitialized();

  // Données de formatage des dates en français (« lundi 7 décembre »).
  await initializeDateFormatting('fr_FR');

  // Application en mode portrait uniquement (usage smartphone).
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final StorageService storage = await StorageService.init();
  // Base SQLite (créée et remplie avec les données de démo au 1er lancement).
  final CampusRepository repository = await SqfliteCampusRepository.open();

  runApp(
    // MultiProvider rend ces états accessibles à tous les écrans via
    // context.read / context.watch. Chaque provider gère un domaine.
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider(storage)),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(AuthService(storage)),
        ),
        ChangeNotifierProvider(create: (_) => ScheduleProvider(repository)),
        ChangeNotifierProvider(create: (_) => TaskProvider(repository)),
        ChangeNotifierProvider(create: (_) => ExamProvider(repository)),
        ChangeNotifierProvider(create: (_) => EventProvider(repository)),
        // Actions du téléphone (partage, liens) derrière une interface :
        // les tests la remplacent par une version factice.
        Provider<ExternalActions>(create: (_) => const PluginExternalActions()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (_, settings, _) =>
            SmartCampusApp(themeMode: settings.themeMode),
      ),
    ),
  );
}

class SmartCampusApp extends StatelessWidget {
  const SmartCampusApp({super.key, this.themeMode = ThemeMode.light});

  final ThemeMode themeMode;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
