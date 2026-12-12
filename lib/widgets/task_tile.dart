import 'package:flutter/material.dart';

import '../models/task_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/date_formatter.dart';

/// Ligne de devoir avec case à cocher.
class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.now,
    required this.onToggle,
    this.onOpen,
    this.onLongPress,
  });

  final TaskModel task;
  final DateTime now;
  final VoidCallback onToggle;

  /// Si fourni, un appui sur la ligne ouvre le devoir et seule la case
  /// coche. Sinon, toute la ligne coche (tableau de bord).
  final VoidCallback? onOpen;

  /// Appui prolongé (menu Modifier / Supprimer).
  final VoidCallback? onLongPress;

  static Color priorityColor(TaskPriority p) => switch (p) {
    TaskPriority.high => AppColors.error,
    TaskPriority.medium => AppColors.warning,
    TaskPriority.low => AppColors.success,
  };

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool overdue = task.isOverdue(now);
    final Color deadlineColor = task.isCompleted
        ? AppColors.success
        : overdue
        ? AppColors.error
        : AppColors.textSecondary;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen ?? onToggle,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 16, 8),
          child: Row(
            children: [
              Checkbox(
                value: task.isCompleted,
                activeColor: AppColors.success,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                onChanged: (_) => onToggle(),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.subtitle.copyWith(
                        color: task.isCompleted
                            ? AppColors.textHint
                            : colors.onSurface,
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      task.subject,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: priorityColor(task.priority),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    DateFormatter.deadline(task, now),
                    style: AppTextStyles.caption.copyWith(
                      color: deadlineColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
