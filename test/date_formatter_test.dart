import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:smart_campus/models/course_model.dart';
import 'package:smart_campus/models/task_model.dart';
import 'package:smart_campus/utils/date_formatter.dart';

void main() {
  setUpAll(() => initializeDateFormatting('fr_FR'));

  final DateTime now = DateTime(2026, 12, 5, 9, 30); // samedi

  test('jours relatifs', () {
    expect(
      DateFormatter.relativeDay(DateTime(2026, 12, 5, 22), now),
      "Aujourd'hui",
    );
    expect(DateFormatter.relativeDay(DateTime(2026, 12, 6, 1), now), 'Demain');
    expect(DateFormatter.relativeDay(DateTime(2026, 12, 4), now), 'Hier');
    expect(DateFormatter.fullDate(now), 'Samedi 5 décembre 2026');
  });

  test('état de la prochaine séance', () {
    const CourseModel course = CourseModel(
      name: 'Anglais',
      teacher: 'X',
      room: 'B12',
      weekday: DateTime.saturday,
      start: TimeOfDay(hour: 10, minute: 0),
      end: TimeOfDay(hour: 11, minute: 30),
    );
    CourseSession session(DateTime day) => CourseSession(
      course: course,
      start: course.startOn(day),
      end: course.endOn(day),
    );

    expect(DateFormatter.sessionStatus(session(now), now), 'Dans 30 min');
    expect(
      DateFormatter.sessionStatus(session(now), DateTime(2026, 12, 5, 10, 15)),
      'En cours · fin à 11:30',
    );
    expect(
      DateFormatter.sessionStatus(session(DateTime(2026, 12, 6)), now),
      'Demain à 10:00',
    );
  });

  test('échéances des devoirs', () {
    TaskModel task(DateTime deadline, {bool done = false}) => TaskModel(
      ownerId: 'u',
      title: 't',
      description: '',
      subject: 's',
      deadline: deadline,
      isCompleted: done,
    );

    expect(
      DateFormatter.deadline(task(DateTime(2026, 12, 5, 23)), now),
      "Aujourd'hui",
    );
    expect(
      DateFormatter.deadline(task(DateTime(2026, 12, 6, 23)), now),
      'Demain',
    );
    expect(
      DateFormatter.deadline(task(DateTime(2026, 12, 9, 23)), now),
      'Dans 4 jours',
    );
    expect(
      DateFormatter.deadline(task(DateTime(2026, 12, 4)), now),
      'En retard',
    );
    expect(
      DateFormatter.deadline(task(DateTime(2026, 12, 4), done: true), now),
      'Terminé',
    );
  });

  test('compte à rebours des examens', () {
    expect(DateFormatter.countdown(0), "Aujourd'hui");
    expect(DateFormatter.countdown(10), 'J-10');
  });
}
