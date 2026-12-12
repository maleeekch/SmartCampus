import 'package:intl/intl.dart';

import '../models/course_model.dart';
import '../models/task_model.dart';

/// Formatage des dates en français, en langage naturel
/// (« Aujourd'hui », « Demain », « Dans 3 jours »…).
///
/// Toutes les fonctions reçoivent `now` en paramètre : elles sont ainsi
/// déterministes et faciles à tester.
class DateFormatter {
  DateFormatter._();

  static const String _locale = 'fr_FR';

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Différence en jours calendaires (pas en tranches de 24 h).
  static int daysBetween(DateTime from, DateTime to) =>
      _day(to).difference(_day(from)).inDays;

  static String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  /// « Samedi 5 décembre 2026 »
  static String fullDate(DateTime date) =>
      _capitalize(DateFormat('EEEE d MMMM y', _locale).format(date));

  /// « 08:30 »
  static String time(DateTime date) => DateFormat.Hm(_locale).format(date);

  /// « lun. 7 déc. »
  static String shortDate(DateTime date) =>
      DateFormat('EEE d MMM', _locale).format(date);

  /// « Aujourd'hui », « Demain », « Hier » ou « lun. 7 déc. »
  static String relativeDay(DateTime date, DateTime now) {
    switch (daysBetween(now, date)) {
      case 0:
        return "Aujourd'hui";
      case 1:
        return 'Demain';
      case -1:
        return 'Hier';
      default:
        return shortDate(date);
    }
  }

  /// Texte d'état de la prochaine séance.
  static String sessionStatus(CourseSession session, DateTime now) {
    if (session.isOngoing(now)) {
      return 'En cours · fin à ${time(session.end)}';
    }
    final int minutes = session.start.difference(now).inMinutes;
    if (daysBetween(now, session.start) == 0 && minutes < 60) {
      return 'Dans ${minutes < 1 ? 1 : minutes} min';
    }
    return '${relativeDay(session.start, now)} à ${time(session.start)}';
  }

  /// Échéance d'un devoir : « En retard », « Aujourd'hui », « Dans 3 jours »…
  static String deadline(TaskModel task, DateTime now) {
    if (task.isCompleted) return 'Terminé';
    if (task.isOverdue(now)) return 'En retard';
    final int days = daysBetween(now, task.deadline);
    if (days == 0) return "Aujourd'hui";
    if (days == 1) return 'Demain';
    return 'Dans $days jours';
  }

  /// Compte à rebours d'examen : « Aujourd'hui » ou « J-10 ».
  static String countdown(int daysLeft) =>
      daysLeft <= 0 ? "Aujourd'hui" : 'J-$daysLeft';
}
