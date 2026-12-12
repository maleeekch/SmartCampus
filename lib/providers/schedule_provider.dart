import 'package:flutter/foundation.dart';

import '../models/course_model.dart';
import '../services/campus_repository.dart';
import 'load_state.dart';

/// Emploi du temps hebdomadaire.
class ScheduleProvider extends ChangeNotifier with LoadState {
  ScheduleProvider(this._repository);

  final CampusRepository _repository;
  List<CourseModel> _courses = [];

  /// Liste non modifiable : les écrans lisent, seul le provider modifie.
  List<CourseModel> get courses => List.unmodifiable(_courses);

  Future<void> load() => runLoad(() async {
    _courses = await _repository.getCourses();
  });

  /// Séances d'un jour de la semaine (1 = lundi), triées par heure.
  List<CourseModel> coursesForWeekday(int weekday) {
    final List<CourseModel> list =
        _courses.where((c) => c.weekday == weekday).toList()..sort(
          (a, b) => (a.start.hour * 60 + a.start.minute).compareTo(
            b.start.hour * 60 + b.start.minute,
          ),
        );
    return list;
  }

  /// Prochaine séance à partir de [now] : celle en cours, sinon la
  /// suivante dans les 7 jours. `null` si l'emploi du temps est vide.
  ///
  /// Le paramètre [now] rend la fonction testable avec une date fixe.
  CourseSession? nextSession(DateTime now) {
    final DateTime today = DateTime(now.year, now.month, now.day);
    for (int offset = 0; offset <= 7; offset++) {
      final DateTime day = today.add(Duration(days: offset));
      for (final CourseModel course in coursesForWeekday(day.weekday)) {
        final DateTime end = course.endOn(day);
        if (end.isAfter(now)) {
          return CourseSession(
            course: course,
            start: course.startOn(day),
            end: end,
          );
        }
      }
    }
    return null;
  }

  /// Nombre de séances restantes aujourd'hui (en cours comprises).
  int remainingToday(DateTime now) => coursesForWeekday(
    now.weekday,
  ).where((c) => c.endOn(now).isAfter(now)).length;
}
