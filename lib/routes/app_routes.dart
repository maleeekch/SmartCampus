import 'package:flutter/material.dart';

import '../screens/login_screen.dart';
import '../screens/main_shell.dart';
import '../screens/register_screen.dart';
import '../screens/splash_screen.dart';

/// Routes nommées de l'application.
///
/// Avoir tous les noms de routes au même endroit évite les fautes de frappe
/// ('/logn' au lieu de '/login') et donne une vue d'ensemble de la
/// navigation.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';

  /// Construit l'écran correspondant au nom de route demandé.
  ///
  /// `settings.arguments` contient les données passées avec
  /// `Navigator.pushNamed(context, route, arguments: ...)`.
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _fade(const SplashScreen(), settings);
      case login:
        // Argument optionnel : email à pré-remplir (String).
        final String? email = settings.arguments as String?;
        return _fade(LoginScreen(initialEmail: email), settings);
      case register:
        return MaterialPageRoute<String>(
          builder: (_) => const RegisterScreen(),
          settings: settings,
        );
      case home:
        return _fade(const MainShell(), settings);
      default:
        return MaterialPageRoute(
          builder: (_) => _UnknownRouteScreen(name: settings.name),
          settings: settings,
        );
    }
  }

  /// Transition en fondu, plus douce que le glissement par défaut, utilisée
  /// pour les changements « d'espace » (splash → connexion → accueil).
  static PageRouteBuilder<dynamic> _fade(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    );
  }
}

/// Écran affiché si une route inconnue est demandée (erreur de navigation).
class _UnknownRouteScreen extends StatelessWidget {
  const _UnknownRouteScreen({this.name});

  final String? name;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Page introuvable')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.explore_off_outlined, size: 56),
              const SizedBox(height: 12),
              Text(
                'La page « $name » n\'existe pas.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.splash,
                  (route) => false,
                ),
                child: const Text("Revenir à l'accueil"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
