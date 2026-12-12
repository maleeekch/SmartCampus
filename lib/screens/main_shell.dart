import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/event_provider.dart';
import '../providers/exam_provider.dart';
import '../providers/schedule_provider.dart';
import '../providers/task_provider.dart';
import 'dashboard_screen.dart';
import 'profile_screen.dart';
import 'schedule_screen.dart';
import 'tasks_screen.dart';

/// Les quatre onglets de la barre de navigation inférieure.
enum ShellTab { home, planning, tasks, profile }

/// Conteneur principal après connexion : barre de navigation inférieure +
/// les quatre onglets.
///
/// IndexedStack garde les quatre écrans en mémoire : en changeant d'onglet,
/// on retrouve la position de défilement et l'état de chaque écran.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  ShellTab _tab = ShellTab.home;

  @override
  void initState() {
    super.initState();
    // On attend la fin du premier affichage avant de charger : appeler
    // notifyListeners() pendant la construction de l'arbre est interdit.
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAll());
  }

  /// Charge en parallèle toutes les données depuis SQLite.
  Future<void> _loadAll() async {
    final UserModel? user = context.read<AuthProvider>().user;
    if (user == null) return;
    await Future.wait([
      context.read<ScheduleProvider>().load(),
      context.read<TaskProvider>().load(user.id),
      context.read<ExamProvider>().load(),
      context.read<EventProvider>().load(),
    ]);
  }

  void _select(ShellTab tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    // context.select : ne reconstruit la barre que si le nombre change.
    final int pending = context.select<TaskProvider, int>(
      (p) => p.pendingCount,
    );

    // PopScope : le bouton « retour » d'Android ramène d'abord à l'accueil
    // au lieu de quitter l'application.
    return PopScope(
      canPop: _tab == ShellTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _select(ShellTab.home);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _tab.index,
          children: [
            DashboardScreen(onNavigate: _select, onRefresh: _loadAll),
            ScheduleScreen(onNavigate: _select),
            const TasksScreen(),
            const ProfileScreen(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab.index,
          onDestinationSelected: (i) => _select(ShellTab.values[i]),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Accueil',
            ),
            const NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month_rounded),
              label: 'Planning',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: pending > 0,
                label: Text('$pending'),
                child: const Icon(Icons.checklist_rounded),
              ),
              label: 'Tâches',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
