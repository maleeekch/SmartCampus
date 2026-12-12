import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/event_model.dart';
import '../providers/event_provider.dart';
import '../services/external_actions.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/date_formatter.dart';
import '../widgets/event_card.dart';

/// Détails d'un événement : favori, partage et lien externe.
///
/// Reçoit l'[EventModel] par le constructeur, mais relit la version à jour
/// dans l'[EventProvider] (le favori peut changer depuis cet écran).
class EventDetailsScreen extends StatelessWidget {
  const EventDetailsScreen({super.key, required this.event});

  final EventModel event;

  void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _toggleFavorite(BuildContext context, EventModel e) async {
    try {
      await context.read<EventProvider>().toggleFavorite(e);
    } catch (_) {
      if (context.mounted) _snack(context, 'Impossible de modifier le favori.');
    }
  }

  Future<void> _share(BuildContext context, EventModel e) async {
    final ExternalActions actions = context.read<ExternalActions>();
    final StringBuffer text = StringBuffer()
      ..writeln(e.title)
      ..writeln(
        '${DateFormatter.fullDate(e.date)} à ${DateFormatter.time(e.date)}',
      )
      ..writeln('Lieu : ${e.location}');
    if (e.link != null) text.writeln(e.link);
    text
      ..writeln()
      ..write('Partagé depuis SmartCampus (application de démonstration)');
    try {
      await actions.share(text.toString(), subject: e.title);
    } catch (_) {
      if (context.mounted) _snack(context, 'Impossible de partager.');
    }
  }

  Future<void> _openLink(BuildContext context, String link) async {
    final ExternalActions actions = context.read<ExternalActions>();
    bool opened = false;
    try {
      opened = await actions.openUrl(Uri.parse(link));
    } catch (_) {
      opened = false;
    }
    if (!opened && context.mounted) {
      _snack(context, "Impossible d'ouvrir le lien.");
    }
  }

  @override
  Widget build(BuildContext context) {
    final EventProvider provider = context.watch<EventProvider>();
    final EventModel e = provider.events.firstWhere(
      (x) => x.id == event.id,
      orElse: () => event,
    );
    final Color color = EventStyle.color(e.category);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Détails de l'événement"),
        actions: [
          IconButton(
            tooltip: e.isFavorite
                ? 'Retirer des favoris'
                : 'Ajouter aux favoris',
            onPressed: () => _toggleFavorite(context, e),
            icon: Icon(
              e.isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: e.isFavorite ? AppColors.error : null,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Chip(
              avatar: Icon(EventStyle.icon(e.category), color: color, size: 18),
              label: Text(e.category.label),
              side: BorderSide.none,
              backgroundColor: color.withValues(alpha: 0.12),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            e.title,
            style: AppTextStyles.headline.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.calendar_today_rounded,
                    color: AppColors.secondary,
                  ),
                  title: const Text('Date', style: AppTextStyles.caption),
                  subtitle: Text(
                    '${DateFormatter.fullDate(e.date)} à '
                    '${DateFormatter.time(e.date)}',
                  ),
                ),
                const Divider(indent: 56),
                ListTile(
                  leading: const Icon(
                    Icons.place_outlined,
                    color: AppColors.secondary,
                  ),
                  title: const Text('Lieu', style: AppTextStyles.caption),
                  subtitle: Text(e.location),
                ),
                if (e.link != null) ...[
                  const Divider(indent: 56),
                  ListTile(
                    leading: const Icon(
                      Icons.link_rounded,
                      color: AppColors.secondary,
                    ),
                    title: const Text('Lien', style: AppTextStyles.caption),
                    subtitle: Text(e.link!),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(e.description, style: AppTextStyles.body),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _toggleFavorite(context, e),
            icon: Icon(
              e.isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
            ),
            label: Text(
              e.isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => _share(context, e),
            icon: const Icon(Icons.share_rounded),
            label: const Text('Partager'),
          ),
          if (e.link != null) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => _openLink(context, e.link!),
              icon: const Icon(Icons.open_in_new_rounded),
              label: const Text('Ouvrir le lien'),
            ),
          ],
        ],
      ),
    );
  }
}
