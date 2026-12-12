import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_campus/models/course_model.dart';
import 'package:smart_campus/models/event_model.dart';
import 'package:smart_campus/models/exam_model.dart';
import 'package:smart_campus/models/task_model.dart';
import 'package:smart_campus/models/user_model.dart';

/// Vérifie que chaque modèle survit à un aller-retour toMap → fromMap,
/// condition nécessaire pour le stockage local (SharedPreferences / SQLite).
void main() {
  test('UserModel aller-retour + initiales', () {
    final UserModel user = UserModel(
      id: '1',
      firstName: 'Malek',
      lastName: 'Chouat',
      email: 'malek@escs.tn',
      program: 'Informatique de Gestion',
      level: StudyLevel.l3,
      passwordHash: 'hash',
      createdAt: DateTime(2026, 12, 5),
    );
    final UserModel copy = UserModel.fromMap(user.toMap());
    expect(copy.fullName, 'Malek Chouat');
    expect(copy.level, StudyLevel.l3);
    expect(copy.initials, 'MC');
    expect(copy.createdAt, user.createdAt);
  });

  test('CourseModel stocke les heures en minutes', () {
    const CourseModel course = CourseModel(
      name: 'Développement mobile',
      teacher: 'Enseignant',
      room: 'Salle 12',
      weekday: DateTime.monday,
      start: TimeOfDay(hour: 8, minute: 30),
      end: TimeOfDay(hour: 10, minute: 0),
      type: CourseType.lab,
    );
    final CourseModel copy = CourseModel.fromMap(course.toMap());
    expect(copy.timeRange, '08:30 – 10:00');
    expect(copy.durationMinutes, 90);
    expect(copy.type, CourseType.lab);
  });

  test('TaskModel : booléen SQLite et copyWith', () {
    final TaskModel task = TaskModel(
      ownerId: 'u1',
      title: 'Rapport',
      description: 'Rédiger le rapport',
      subject: 'Flutter',
      deadline: DateTime(2026, 12, 20),
      priority: TaskPriority.high,
    );
    final TaskModel done = task.copyWith(isCompleted: true);
    expect(done.toMap()['isCompleted'], 1);
    expect(TaskModel.fromMap(done.toMap()).isCompleted, isTrue);
    expect(task.isCompleted, isFalse, reason: "l'original n'est pas modifié");
  });

  test('ExamModel.daysLeft', () {
    final ExamModel exam = ExamModel(
      subject: 'Bases de données',
      date: DateTime(2026, 12, 15, 9),
      durationMinutes: 90,
      room: 'Amphi A',
      coefficient: 2,
      semester: 1,
    );
    expect(exam.daysLeft(DateTime(2026, 12, 5, 18)), 10);
    expect(ExamModel.fromMap(exam.toMap()).coefficient, 2.0);
  });

  test('EventModel favori et coordonnées optionnelles', () {
    final EventModel event = EventModel(
      title: 'Hackathon',
      description: '24 h de code',
      date: DateTime(2027, 1, 10),
      location: 'Campus',
      category: EventCategory.workshop,
    );
    final EventModel fav = EventModel.fromMap(
      event.copyWith(isFavorite: true).toMap(),
    );
    expect(fav.isFavorite, isTrue);
    expect(fav.hasCoordinates, isFalse);
    expect(fav.category, EventCategory.workshop);
  });
}
