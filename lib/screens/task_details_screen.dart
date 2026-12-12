import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task_model.dart';
import '../providers/task_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/date_formatter.dart';
import '../widgets/task_tile.dart';

/// Détails d'un devoir. Reçoit le [TaskModel] par le constructeur, mais
/// relit la version à jour dans le [TaskProvider] (elle change si on coche
/// ou modifie le devoir). Renvoie `'edit'` ou `'delete'` à l'écran appelant
/// avec `Navigator.pop`, qui exécute l'action.
class TaskDetailsScreen extends StatelessWidget {
  const TaskDetailsScreen({super.key, required this.task});

  final TaskModel task;

  @override
  Widget build(BuildContext context) {
    final TaskProvider provider = context.watch<TaskProvider>();
    final TaskModel current = provider.tasks.firstWhere(
      (t) => t.id == task.id,
      orElse: () => task,
    );
    final DateTime now = DateTime.now();
    final bool overdue = current.isOverdue(now);
    final Color statusColor = current.isCompleted
        ? AppColors.success
        : overdue
        ? AppColors.error
        : AppColors.secondary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails du devoir'),
        actions: [
          IconButton(
            tooltip: 'Modifier',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.pop(context, 'edit'),
          ),
          IconButton(
            tooltip: 'Supprimer',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => Navigator.pop(context, 'delete'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            current.title,
            style: AppTextStyles.headline.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: Icon(Icons.flag_rounded, size: 16, color: statusColor),
                label: Text(DateFormatter.deadline(current, now)),
              ),
              Chip(
                avatar: Icon(
                  Icons.circle,
                  size: 12,
                  color: TaskTile.priorityColor(current.priority),
                ),
                label: Text('Priorité ${current.priority.label.toLowerCase()}'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.menu_book_outlined,
                    color: AppColors.secondary,
                  ),
                  title: const Text('Matière', style: AppTextStyles.caption),
                  subtitle: Text(current.subject),
                ),
                const Divider(indent: 56),
                ListTile(
                  leading: const Icon(
                    Icons.event_rounded,
                    color: AppColors.secondary,
                  ),
                  title: const Text('Date limite', style: AppTextStyles.caption),
                  subtitle: Text(DateFormatter.fullDate(current.deadline)),
                ),
                const Divider(indent: 56),
                ListTile(
                  leading: const Icon(
                    Icons.notes_rounded,
                    color: AppColors.secondary,
                  ),
                  title: const Text('Description', style: AppTextStyles.caption),
                  subtitle: Text(
                    current.description.isEmpty
                        ? 'Aucune description.'
                        : current.description,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () async {
              try {
                await provider.toggleCompleted(current);
              } catch (_) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Impossible de mettre à jour le devoir.'),
                  ),
                );
              }
            },
            icon: Icon(
              current.isCompleted
                  ? Icons.undo_rounded
                  : Icons.check_circle_outline_rounded,
            ),
            label: Text(
              current.isCompleted
                  ? 'Marquer comme à faire'
                  : 'Marquer comme terminé',
            ),
          ),
        ],
      ),
    );
  }
}
