import 'package:flutter/material.dart';

import '../models/event_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/date_formatter.dart';

/// Icône et couleur associées à chaque catégorie d'événement.
class EventStyle {
  EventStyle._();

  static IconData icon(EventCategory c) => switch (c) {
    EventCategory.conference => Icons.mic_none_rounded,
    EventCategory.workshop => Icons.handyman_outlined,
    EventCategory.sport => Icons.sports_soccer_rounded,
    EventCategory.campusDay => Icons.celebration_outlined,
  };

  static Color color(EventCategory c) => switch (c) {
    EventCategory.conference => AppColors.secondary,
    EventCategory.workshop => const Color(0xFF7A5AF8),
    EventCategory.sport => AppColors.success,
    EventCategory.campusDay => AppColors.warning,
  };
}

/// Carte d'événement (liste horizontale du tableau de bord).
///
/// Gestes (GestureDetector) :
/// - **simple appui** → détails de l'événement ;
/// - **double appui** → ajout/retrait des favoris, avec un cœur animé.
///
/// StatefulWidget car l'animation du cœur est un état visuel propre à
/// cette carte.
class EventCard extends StatefulWidget {
  const EventCard({
    super.key,
    required this.event,
    required this.now,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final EventModel event;
  final DateTime now;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  State<EventCard> createState() => _EventCardState();
}

class _EventCardState extends State<EventCard> {
  bool _showHeart = false;

  Future<void> _onDoubleTap() async {
    widget.onToggleFavorite();
    setState(() => _showHeart = true);
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (mounted) setState(() => _showHeart = false);
  }

  @override
  Widget build(BuildContext context) {
    final EventModel e = widget.event;
    final Color color = EventStyle.color(e.category);
    final ColorScheme colors = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: widget.onTap,
      onDoubleTap: _onDoubleTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          EventStyle.icon(e.category),
                          color: color,
                          size: 20,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: e.isFavorite
                            ? 'Retirer des favoris'
                            : 'Ajouter aux favoris',
                        visualDensity: VisualDensity.compact,
                        onPressed: widget.onToggleFavorite,
                        icon: Icon(
                          e.isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: e.isFavorite
                              ? AppColors.error
                              : AppColors.textHint,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    e.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.subtitle.copyWith(
                      color: colors.onSurface,
                      height: 1.3,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${DateFormatter.relativeDay(e.date, widget.now)} · '
                    '${DateFormatter.time(e.date)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      color: color,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    e.location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
            // Cœur qui apparaît au centre lors du double appui.
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: _showHeart ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: AnimatedScale(
                    scale: _showHeart ? 1 : 0.4,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutBack,
                    child: Icon(
                      e.isFavorite
                          ? Icons.favorite_rounded
                          : Icons.heart_broken_rounded,
                      size: 64,
                      color: AppColors.error.withValues(alpha: 0.85),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
