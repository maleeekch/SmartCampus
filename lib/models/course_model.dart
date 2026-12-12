import 'package:flutter/material.dart';

/// Type de séance dans l'emploi du temps.
enum CourseType {
  lecture('Cours'),
  tutorial('TD'),
  lab('TP');

  const CourseType(this.label);
  final String label;
}

/// Une séance placée à une date précise (ex. « Data Mining, mardi 8 déc.
/// 10:15 »). Calculée à partir d'un [CourseModel] hebdomadaire.
class CourseSession {
  const CourseSession({
    required this.course,
    required this.start,
    required this.end,
  });

  final CourseModel course;
  final DateTime start;
  final DateTime end;

  bool isOngoing(DateTime now) => !now.isBefore(start) && now.isBefore(end);
}

/// Une séance de l'emploi du temps.
class CourseModel {
  final int? id; // null tant que la séance n'est pas enregistrée en base
  final String name;
  final String teacher;
  final String room;
  final int weekday; // 1 = lundi … 7 = dimanche (comme DateTime.weekday)
  final TimeOfDay start;
  final TimeOfDay end;
  final CourseType type;

  const CourseModel({
    this.id,
    required this.name,
    required this.teacher,
    required this.room,
    required this.weekday,
    required this.start,
    required this.end,
    this.type = CourseType.lecture,
  });

  /// Durée de la séance en minutes.
  int get durationMinutes =>
      (end.hour * 60 + end.minute) - (start.hour * 60 + start.minute);

  /// Date et heure de début de cette séance pour un jour donné.
  DateTime startOn(DateTime day) =>
      DateTime(day.year, day.month, day.day, start.hour, start.minute);

  /// Date et heure de fin de cette séance pour un jour donné.
  DateTime endOn(DateTime day) =>
      DateTime(day.year, day.month, day.day, end.hour, end.minute);

  /// « 08:30 – 10:00 »
  String get timeRange => '${_fmt(start)} – ${_fmt(end)}';

  static String _fmt(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'teacher': teacher,
    'room': room,
    'weekday': weekday,
    // Heures stockées en minutes depuis minuit (« end » est un mot réservé
    // en SQL, d'où les noms de colonnes explicites).
    'startMinute': start.hour * 60 + start.minute,
    'endMinute': end.hour * 60 + end.minute,
    'type': type.name,
  };

  factory CourseModel.fromMap(Map<String, dynamic> map) {
    TimeOfDay fromMinutes(int m) => TimeOfDay(hour: m ~/ 60, minute: m % 60);
    return CourseModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      teacher: map['teacher'] as String,
      room: map['room'] as String,
      weekday: map['weekday'] as int,
      start: fromMinutes(map['startMinute'] as int),
      end: fromMinutes(map['endMinute'] as int),
      type: CourseType.values.byName(map['type'] as String),
    );
  }
}
