import 'package:flutter/material.dart';

import '../models/course_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Couleur et icône associées à chaque type de séance.
class CourseStyle {
  CourseStyle._();

  static Color color(CourseType t) => switch (t) {
    CourseType.lecture => AppColors.secondary,
    CourseType.tutorial => const Color(0xFF7A5AF8),
    CourseType.lab => AppColors.success,
  };

  static IconData icon(CourseType t) => switch (t) {
    CourseType.lecture => Icons.menu_book_rounded,
    CourseType.tutorial => Icons.edit_note_rounded,
    CourseType.lab => Icons.computer_rounded,
  };
}

/// Carte d'une séance dans l'emploi du temps.
///
/// Appui simple (InkWell) : ouvre l'écran de détails du cours.
class CourseCard extends StatelessWidget {
  const CourseCard({
    super.key,
    required this.course,
    required this.onTap,
    this.ongoing = false,
  });

  final CourseModel course;
  final VoidCallback onTap;

  /// Vrai si la séance a lieu en ce moment (jour courant uniquement).
  final bool ongoing;

  @override
  Widget build(BuildContext context) {
    final Color color = CourseStyle.color(course.type);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 5, color: color),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      course.timeRange.split(' – ').first,
                      style: AppTextStyles.subtitle.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      course.timeRange.split(' – ').last,
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        course.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.subtitle.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${course.room} · ${course.teacher}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 12, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        course.type.label,
                        style: AppTextStyles.caption.copyWith(
                          color: color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (ongoing) ...[
                      const SizedBox(height: 6),
                      Text(
                        'En cours',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
