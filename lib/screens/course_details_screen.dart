import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/course_model.dart';
import '../models/task_model.dart';
import '../providers/task_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/date_formatter.dart';
import '../widgets/course_card.dart';
import '../widgets/task_tile.dart';
import 'main_shell.dart';

/// Détails d'une séance.
///
/// Données reçues par le **constructeur** : le modèle [CourseModel] et la
/// date de la séance (passage de données entre écrans). En quittant,
/// l'écran peut **renvoyer** un [ShellTab] avec `Navigator.pop(context, tab)`
/// pour demander à l'écran Planning de changer d'onglet.
class CourseDetailsScreen extends StatelessWidget {
  const CourseDetailsScreen({
    super.key,
    required this.course,
    required this.date,
  });

  final CourseModel course;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    final TaskProvider tasks = context.watch<TaskProvider>();
    final List<TaskModel> related = tasks.pendingTasks
        .where((t) => t.subject == course.name)
        .toList();
    final ColorScheme colors = Theme.of(context).colorScheme;
    final int minutes = course.durationMinutes;
    final String duration =
        '${minutes ~/ 60} h${minutes % 60 == 0 ? '' : ' ${minutes % 60} min'}';

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      tooltip: 'Retour',
                      // Navigator.pop sans valeur : simple retour.
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  CourseStyle.icon(course.type),
                                  color: Colors.white,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  course.type.label,
                                  style: AppTextStyles.caption.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            course.name,
                            style: AppTextStyles.headline.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${DateFormatter.fullDate(date)} · ${course.timeRange}',
                            style: AppTextStyles.body.copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Column(
                    children: [
                      _Line(
                        icon: Icons.schedule_rounded,
                        label: 'Horaire',
                        value: '${course.timeRange}  ($duration)',
                      ),
                      const Divider(indent: 56),
                      _Line(
                        icon: Icons.room_outlined,
                        label: 'Salle',
                        value: course.room,
                      ),
                      const Divider(indent: 56),
                      _Line(
                        icon: Icons.person_outline_rounded,
                        label: 'Enseignant',
                        value: course.teacher,
                      ),
                      const Divider(indent: 56),
                      const _Line(
                        icon: Icons.repeat_rounded,
                        label: 'Fréquence',
                        value: 'Chaque semaine',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 16, bottom: 10),
                  child: Text(
                    'Devoirs liés à cette matière',
                    style: AppTextStyles.title.copyWith(
                      fontSize: 17,
                      color: colors.onSurface,
                    ),
                  ),
                ),
                if (related.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_outline_rounded,
                            color: AppColors.success,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Aucun devoir en attente pour cette matière.',
                              style: AppTextStyles.body,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  for (final TaskModel t in related)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: TaskTile(
                        key: ValueKey(t.id),
                        task: t,
                        now: now,
                        onToggle: () => tasks.toggleCompleted(t),
                      ),
                    ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  // Renvoie une valeur à l'écran précédent (voir Planning).
                  onPressed: () => Navigator.pop(context, ShellTab.tasks),
                  icon: const Icon(Icons.checklist_rounded),
                  label: const Text('Voir tous mes devoirs'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.secondary),
      title: Text(label, style: AppTextStyles.caption),
      subtitle: Text(
        value,
        style: AppTextStyles.subtitle.copyWith(
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }
}
