import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/event_model.dart';
import '../models/exam_model.dart';
import '../models/task_model.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/event_provider.dart';
import '../providers/exam_provider.dart';
import '../providers/schedule_provider.dart';
import '../providers/task_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/date_formatter.dart';
import '../widgets/dashboard_stat_card.dart';
import '../widgets/event_card.dart';
import '../widgets/next_course_card.dart';
import '../widgets/quick_access_tile.dart';
import '../widgets/state_views.dart';
import '../widgets/task_tile.dart';
import '../widgets/user_avatar.dart';
import 'campus_screen.dart';
import 'event_details_screen.dart';
import 'events_screen.dart';
import 'exams_screen.dart';
import 'main_shell.dart';

/// Tableau de bord : vue d'ensemble de la journée de l'étudiant.
///
/// Il ne stocke aucune donnée lui-même : il lit les providers avec
/// `context.watch`, donc il se reconstruit dès qu'un devoir est coché ou
/// qu'un favori change, où que ce soit dans l'application.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.onNavigate,
    required this.onRefresh,
  });

  /// Change d'onglet dans la barre de navigation (voir [ShellTab]).
  final ValueChanged<ShellTab> onNavigate;

  /// Recharge toutes les données (tirer vers le bas / « Réessayer »).
  final Future<void> Function() onRefresh;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    // Rafraîchit chaque minute les textes du type « Dans 25 min ».
    _clock = Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _clock?.cancel(); // Sinon le timer continuerait après la fermeture.
    super.dispose();
  }

  Future<void> _toggleTask(TaskModel task) async {
    final TaskProvider provider = context.read<TaskProvider>();
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      await provider.toggleCompleted(task);
      if (!task.isCompleted) {
        // Le devoir disparaît de la liste : on propose d'annuler.
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          SnackBar(
            content: Text('« ${task.title} » terminé'),
            action: SnackBarAction(
              label: 'Annuler',
              onPressed: () =>
                  provider.toggleCompleted(task.copyWith(isCompleted: true)),
            ),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de mettre à jour le devoir.')),
      );
    }
  }

  Future<void> _toggleFavorite(EventModel event) async {
    try {
      await context.read<EventProvider>().toggleFavorite(event);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de modifier le favori.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    final UserModel? user = context.watch<AuthProvider>().user;
    final ScheduleProvider schedule = context.watch<ScheduleProvider>();
    final TaskProvider tasks = context.watch<TaskProvider>();
    final ExamProvider exams = context.watch<ExamProvider>();
    final EventProvider events = context.watch<EventProvider>();

    // --- États : erreur, chargement, contenu ---
    final String? error =
        schedule.error ?? tasks.error ?? exams.error ?? events.error;
    final bool loaded =
        schedule.hasLoaded &&
        tasks.hasLoaded &&
        exams.hasLoaded &&
        events.hasLoaded;

    if (user == null) return const SizedBox.shrink();
    if (error != null) {
      return Center(
        child: ErrorView(message: error, onRetry: widget.onRefresh),
      );
    }
    if (!loaded) {
      return const Center(child: CircularProgressIndicator());
    }

    final ExamModel? nextExam = exams.nextExam(now);
    final List<TaskModel> pending = tasks.pendingTasks;
    final List<EventModel> upcomingEvents = events.upcoming(now);

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: widget.onRefresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            _Header(
              user: user,
              now: now,
              onAvatarTap: () => widget.onNavigate(ShellTab.profile),
            ),
            const SizedBox(height: 20),
            NextCourseCard(
              session: schedule.nextSession(now),
              now: now,
              onTap: () => widget.onNavigate(ShellTab.planning),
            ),
            const SizedBox(height: 14),
            // IntrinsicHeight : les deux cartes prennent la même hauteur.
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: DashboardStatCard(
                      icon: Icons.task_alt_rounded,
                      color: AppColors.success,
                      value: '${tasks.pendingCount}',
                      label: tasks.pendingCount <= 1
                          ? 'devoir à terminer'
                          : 'devoirs à terminer',
                      onTap: () => widget.onNavigate(ShellTab.tasks),
                      footer: _ProgressBar(value: tasks.progress),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DashboardStatCard(
                      icon: Icons.edit_calendar_rounded,
                      color: AppColors.warning,
                      value: nextExam == null
                          ? '—'
                          : DateFormatter.countdown(nextExam.daysLeft(now)),
                      label: nextExam == null
                          ? 'Aucun examen à venir'
                          : 'Examen : ${nextExam.subject}',
                      onTap: () => _openExams(context),
                    ),
                  ),
                ],
              ),
            ),

            SectionHeader(
              title: 'Devoirs à rendre',
              actionLabel: 'Tout voir',
              onAction: () => widget.onNavigate(ShellTab.tasks),
            ),
            if (pending.isEmpty)
              const Card(
                child: EmptyState(
                  icon: Icons.celebration_rounded,
                  title: 'Tout est à jour !',
                  message: 'Aucun devoir en attente.',
                  compact: true,
                ),
              )
            else
              for (final TaskModel task in pending.take(3))
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TaskTile(
                    key: ValueKey(task.id),
                    task: task,
                    now: now,
                    onToggle: () => _toggleTask(task),
                  ),
                ),

            const SectionHeader(title: 'Accès rapide'),
            _QuickAccessGrid(
              pendingTasks: tasks.pendingCount,
              favorites: events.favorites.length,
              onNavigate: widget.onNavigate,
              onExams: () => _openExams(context),
              onEvents: () => _openEvents(context),
              onFavorites: () => _openEvents(context, favoritesOnly: true),
            ),

            SectionHeader(
              title: 'Événements à venir',
              actionLabel: 'Mes favoris',
              onAction: () => _openEvents(context, favoritesOnly: true),
            ),
            if (upcomingEvents.isEmpty)
              const Card(
                child: EmptyState(
                  icon: Icons.event_busy_rounded,
                  title: 'Aucun événement prévu',
                  compact: true,
                ),
              )
            else ...[
              SizedBox(
                height: 190,
                // ListView horizontal : défilement latéral des événements.
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: upcomingEvents.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, i) {
                    final EventModel e = upcomingEvents[i];
                    return SizedBox(
                      width: 230,
                      child: EventCard(
                        key: ValueKey(e.id),
                        event: e,
                        now: now,
                        onTap: () => _openEvent(context, e),
                        onToggleFavorite: () => _toggleFavorite(e),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              const Row(
                children: [
                  Icon(
                    Icons.touch_app_outlined,
                    size: 16,
                    color: AppColors.textHint,
                  ),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Appuyez deux fois sur un événement pour l\'ajouter '
                      'aux favoris.',
                      style: AppTextStyles.caption,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// En-tête : date du jour, salutation et avatar.
class _Header extends StatelessWidget {
  const _Header({
    required this.user,
    required this.now,
    required this.onAvatarTap,
  });

  final UserModel user;
  final DateTime now;
  final VoidCallback onAvatarTap;

  String get _greeting {
    if (now.hour < 12) return 'Bonjour';
    if (now.hour < 18) return 'Bon après-midi';
    return 'Bonsoir';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormatter.fullDate(now),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: 2),
              Text(
                '$_greeting, ${user.firstName}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.headline.copyWith(
                  fontSize: 24,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // GestureDetector : l'avatar est cliquable et ouvre le profil.
        GestureDetector(
          onTap: onAvatarTap,
          child: Tooltip(
            message: 'Mon profil',
            child: UserAvatar(user: user, radius: 24),
          ),
        ),
      ],
    );
  }
}

/// Barre de progression des devoirs avec pourcentage.
class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            // TweenAnimationBuilder : la barre glisse vers sa nouvelle valeur.
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value),
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOut,
              builder: (_, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: 6,
                color: AppColors.success,
                backgroundColor: AppColors.success.withValues(alpha: 0.15),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text('${(value * 100).round()} %', style: AppTextStyles.caption),
      ],
    );
  }
}

/// Grille « Accès rapide ». GridView avec un nombre de colonnes adapté à
/// la largeur (3 sur téléphone, 6 sur tablette).
class _QuickAccessGrid extends StatelessWidget {
  const _QuickAccessGrid({
    required this.pendingTasks,
    required this.favorites,
    required this.onNavigate,
    required this.onExams,
    required this.onEvents,
    required this.onFavorites,
  });

  final int pendingTasks;
  final int favorites;
  final ValueChanged<ShellTab> onNavigate;
  final VoidCallback onExams;
  final VoidCallback onEvents;
  final VoidCallback onFavorites;

  @override
  Widget build(BuildContext context) {
    final List<Widget> tiles = [
      QuickAccessTile(
        icon: Icons.calendar_month_rounded,
        label: 'Planning',
        color: AppColors.secondary,
        onTap: () => onNavigate(ShellTab.planning),
      ),
      QuickAccessTile(
        icon: Icons.checklist_rounded,
        label: 'Devoirs',
        color: AppColors.success,
        badge: pendingTasks,
        onTap: () => onNavigate(ShellTab.tasks),
      ),
      QuickAccessTile(
        icon: Icons.edit_calendar_rounded,
        label: 'Examens',
        color: AppColors.warning,
        onTap: onExams,
      ),
      QuickAccessTile(
        icon: Icons.celebration_outlined,
        label: 'Événements',
        color: const Color(0xFF7A5AF8),
        onTap: onEvents,
      ),
      QuickAccessTile(
        icon: Icons.favorite_border_rounded,
        label: 'Favoris',
        color: AppColors.error,
        badge: favorites,
        onTap: onFavorites,
      ),
      QuickAccessTile(
        icon: Icons.map_outlined,
        label: 'Campus',
        color: AppColors.secondary,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const CampusScreen()),
        ),
      ),
      QuickAccessTile(
        icon: Icons.person_outline_rounded,
        label: 'Profil',
        color: AppColors.primary,
        onTap: () => onNavigate(ShellTab.profile),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) => GridView.count(
        crossAxisCount: constraints.maxWidth >= 560 ? 6 : 3,
        shrinkWrap: true, // La grille prend juste la hauteur nécessaire…
        physics:
            const NeverScrollableScrollPhysics(), // …et ne défile pas seule.
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.05,
        children: tiles,
      ),
    );
  }
}

/// Ouvre l'écran complet « Examens et matières ».
void _openExams(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => const ExamsScreen()),
  );
}

/// Ouvre l'écran complet des événements (éventuellement sur les favoris).
void _openEvents(BuildContext context, {bool favoritesOnly = false}) {
  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => EventsScreen(initialFavoritesOnly: favoritesOnly),
    ),
  );
}

/// Ouvre les détails d'un événement.
void _openEvent(BuildContext context, EventModel event) {
  Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => EventDetailsScreen(event: event)),
  );
}
