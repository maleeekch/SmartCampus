import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/event_model.dart';
import '../providers/event_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/date_formatter.dart';
import '../widgets/event_card.dart';
import '../widgets/state_views.dart';
import 'event_details_screen.dart';

/// Tous les événements du campus : recherche, filtre par catégorie et
/// « Favoris ».
///
/// Gestes sur chaque carte : **appui** = détails, **double appui** = favori
/// (le cœur reste aussi cliquable pour ceux qui ne connaissent pas le geste).
/// Recherche et filtres sont des états locaux (`setState`) ; les événements
/// et favoris viennent de l'[EventProvider].
class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key, this.initialFavoritesOnly = false});

  /// Ouvre directement la liste des favoris (raccourci du tableau de bord).
  final bool initialFavoritesOnly;

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final TextEditingController _search = TextEditingController();
  String _query = '';

  /// null = toutes les catégories.
  EventCategory? _category;
  late bool _favoritesOnly = widget.initialFavoritesOnly;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _toggleFavorite(EventModel e) async {
    try {
      await context.read<EventProvider>().toggleFavorite(e);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de modifier le favori.')),
      );
    }
  }

  void _open(EventModel e) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => EventDetailsScreen(event: e)),
    );
  }

  List<EventModel> _visible(List<EventModel> all, DateTime now) {
    final String q = _query.trim().toLowerCase();
    final List<EventModel> list = all.where((e) {
      final bool okQuery =
          q.isEmpty ||
          e.title.toLowerCase().contains(q) ||
          e.location.toLowerCase().contains(q);
      return okQuery &&
          (_category == null || e.category == _category) &&
          (!_favoritesOnly || e.isFavorite);
    }).toList();
    // À venir d'abord (du plus proche au plus lointain), puis les passés.
    list.sort((a, b) {
      final bool pa = a.date.isBefore(now);
      final bool pb = b.date.isBefore(now);
      if (pa != pb) return pa ? 1 : -1;
      return a.date.compareTo(b.date);
    });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final EventProvider provider = context.watch<EventProvider>();
    final DateTime now = DateTime.now();

    Widget body;
    if (provider.error != null) {
      body = Center(
        child: ErrorView(message: provider.error!, onRetry: provider.load),
      );
    } else if (!provider.hasLoaded) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      final List<EventModel> events = _visible(provider.events, now);
      body = ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          TextField(
            controller: _search,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Rechercher un événement ou un lieu',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Effacer la recherche',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _search.clear();
                        setState(() => _query = '');
                      },
                    ),
            ),
          ),
          const SizedBox(height: 10),
          // SingleChildScrollView + Row : toutes les pastilles existent
          // même hors écran, on peut les faire défiler latéralement.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  avatar: const Icon(Icons.favorite_rounded, size: 16),
                  label: const Text('Favoris'),
                  selected: _favoritesOnly,
                  onSelected: (v) => setState(() => _favoritesOnly = v),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Tous'),
                  selected: _category == null,
                  onSelected: (_) => setState(() => _category = null),
                ),
                for (final EventCategory c in EventCategory.values) ...[
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(c.label),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (events.isEmpty)
            EmptyState(
              icon: _favoritesOnly
                  ? Icons.favorite_border_rounded
                  : Icons.search_off_rounded,
              title: _favoritesOnly && provider.favorites.isEmpty
                  ? 'Aucun favori'
                  : 'Aucun résultat',
              message: _favoritesOnly && provider.favorites.isEmpty
                  ? 'Appuyez sur le cœur ou deux fois sur un événement '
                        'pour l’ajouter.'
                  : 'Essayez un autre filtre ou une autre recherche.',
            )
          else
            for (final EventModel e in events)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _EventTile(
                  key: ValueKey(e.id),
                  event: e,
                  now: now,
                  onOpen: () => _open(e),
                  onToggleFavorite: () => _toggleFavorite(e),
                ),
              ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Événements')),
      body: body,
    );
  }
}

class _EventTile extends StatelessWidget {
  const _EventTile({
    super.key,
    required this.event,
    required this.now,
    required this.onOpen,
    required this.onToggleFavorite,
  });

  final EventModel event;
  final DateTime now;
  final VoidCallback onOpen;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final Color color = EventStyle.color(event.category);
    final bool past = event.date.isBefore(now);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
        child: Row(
          children: [
            // Le geste (appui / double appui) couvre uniquement la zone de
            // texte : le cœur reste un bouton indépendant, sans délai
            // d'attente du double appui.
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onOpen,
                onDoubleTap: onToggleFavorite,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        EventStyle.icon(event.category),
                        color: color,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            event.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.subtitle.copyWith(
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            past
                                ? 'Terminé · '
                                      '${DateFormatter.shortDate(event.date)}'
                                : '${DateFormatter.relativeDay(event.date, now)}'
                                      ' · ${DateFormatter.time(event.date)}',
                            style: AppTextStyles.caption.copyWith(
                              color: past ? AppColors.textHint : color,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            event.location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
              IconButton(
                tooltip: event.isFavorite
                    ? 'Retirer des favoris'
                    : 'Ajouter aux favoris',
                onPressed: onToggleFavorite,
                icon: Icon(
                  event.isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: event.isFavorite
                      ? AppColors.error
                      : AppColors.textHint,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
