import 'package:flutter/material.dart';

import '../models/course_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/date_formatter.dart';

/// Grande carte « Prochain cours » du tableau de bord.
///
/// Stack : un fond dégradé, une grande icône décorative en filigrane, puis
/// le contenu par-dessus.
class NextCourseCard extends StatelessWidget {
  const NextCourseCard({
    super.key,
    required this.session,
    required this.now,
    required this.onTap,
  });

  final CourseSession? session;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final CourseSession? s = session;
    final bool ongoing = s != null && s.isOngoing(now);

    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          gradient: AppColors.brandGradient,
          borderRadius: BorderRadius.circular(20),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Stack(
            children: [
              Positioned(
                right: -12,
                bottom: -18,
                child: Icon(
                  Icons.school_rounded,
                  size: 120,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: s == null
                    ? _empty()
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              _Chip(
                                label: ongoing ? 'EN COURS' : 'PROCHAIN COURS',
                                highlighted: ongoing,
                              ),
                              _Chip(label: s.course.type.label),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            s.course.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.title.copyWith(
                              color: Colors.white,
                              fontSize: 20,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            DateFormatter.sessionStatus(s, now),
                            style: AppTextStyles.body.copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 16,
                            runSpacing: 6,
                            children: [
                              _Info(
                                icon: Icons.schedule_rounded,
                                text: s.course.timeRange,
                              ),
                              _Info(
                                icon: Icons.room_outlined,
                                text: s.course.room,
                              ),
                              _Info(
                                icon: Icons.person_outline_rounded,
                                text: s.course.teacher,
                              ),
                            ],
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _empty() {
    return Row(
      children: [
        const Icon(Icons.event_available_rounded, color: Colors.white),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Aucun cours prévu dans les 7 prochains jours.',
            style: AppTextStyles.body.copyWith(color: Colors.white),
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, this.highlighted = false});

  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: highlighted
            ? AppColors.success
            : Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.white70),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(
              color: Colors.white,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}
