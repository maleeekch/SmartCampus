import 'package:flutter/foundation.dart';

import '../models/event_model.dart';
import '../services/campus_repository.dart';
import 'load_state.dart';

/// Événements du campus et favoris.
class EventProvider extends ChangeNotifier with LoadState {
  EventProvider(this._repository);

  final CampusRepository _repository;
  List<EventModel> _events = [];

  List<EventModel> get events => List.unmodifiable(_events);

  List<EventModel> get favorites => _events.where((e) => e.isFavorite).toList();

  Future<void> load() => runLoad(() async {
    _events = await _repository.getEvents();
  });

  /// Événements pas encore passés, du plus proche au plus lointain.
  List<EventModel> upcoming(DateTime now) =>
      _events.where((e) => e.date.isAfter(now)).toList()
        ..sort((a, b) => a.date.compareTo(b.date));

  /// Ajoute ou retire des favoris (double appui ou bouton cœur).
  /// Mise à jour optimiste avec retour arrière en cas d'erreur.
  Future<void> toggleFavorite(EventModel event) async {
    final int index = _events.indexWhere((e) => e.id == event.id);
    if (index == -1 || event.id == null) return;
    final EventModel previous = _events[index];
    final EventModel updated = previous.copyWith(
      isFavorite: !previous.isFavorite,
    );

    _events[index] = updated;
    notifyListeners();
    try {
      await _repository.setEventFavorite(event.id!, updated.isFavorite);
    } catch (_) {
      _events[index] = previous;
      notifyListeners();
      rethrow;
    }
  }
}
