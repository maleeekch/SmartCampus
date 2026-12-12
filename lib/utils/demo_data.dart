import 'package:flutter/material.dart';

import '../models/course_model.dart';
import '../models/event_model.dart';
import '../models/exam_model.dart';
import '../models/task_model.dart';

/// Données de DÉMONSTRATION insérées au premier lancement.
///
/// Elles servent à présenter l'application ; ce ne sont pas des
/// informations officielles de l'établissement. Les dates d'examens et
/// d'événements sont calculées à partir du jour de la première ouverture
/// ([now]) pour que la démonstration reste cohérente quel que soit le jour.
class DemoData {
  DemoData._();

  static const String teacher = 'Enseignant(e) – démo';

  /// Matières utilisées par les cours, examens et devoirs.
  static const List<String> subjects = [
    'Développement mobile',
    'Cloud Computing',
    'Data Mining',
    'Programmation Python',
    'E-commerce',
    'E-marketing',
    'Gestion de projet',
    'Anglais des affaires',
  ];

  static CourseModel _course(
    String name,
    int weekday,
    int startH,
    int startM,
    int endH,
    int endM,
    String room,
    CourseType type,
  ) {
    return CourseModel(
      name: name,
      teacher: teacher,
      room: room,
      weekday: weekday,
      start: TimeOfDay(hour: startH, minute: startM),
      end: TimeOfDay(hour: endH, minute: endM),
      type: type,
    );
  }

  static List<CourseModel> courses() => [
    _course(
      'Développement mobile',
      DateTime.monday,
      8,
      30,
      10,
      0,
      'Amphi A',
      CourseType.lecture,
    ),
    _course(
      'Développement mobile',
      DateTime.monday,
      10,
      15,
      11,
      45,
      'Labo Info 2',
      CourseType.lab,
    ),
    _course(
      'Anglais des affaires',
      DateTime.monday,
      13,
      0,
      14,
      30,
      'Salle B12',
      CourseType.tutorial,
    ),
    _course(
      'Cloud Computing',
      DateTime.tuesday,
      8,
      30,
      10,
      0,
      'Amphi B',
      CourseType.lecture,
    ),
    _course(
      'Data Mining',
      DateTime.tuesday,
      10,
      15,
      11,
      45,
      'Amphi B',
      CourseType.lecture,
    ),
    _course(
      'Cloud Computing',
      DateTime.tuesday,
      14,
      45,
      16,
      15,
      'Labo Info 1',
      CourseType.lab,
    ),
    _course(
      'Programmation Python',
      DateTime.wednesday,
      8,
      30,
      10,
      0,
      'Amphi A',
      CourseType.lecture,
    ),
    _course(
      'Programmation Python',
      DateTime.wednesday,
      10,
      15,
      11,
      45,
      'Labo Info 2',
      CourseType.lab,
    ),
    _course(
      'E-commerce',
      DateTime.thursday,
      8,
      30,
      10,
      0,
      'Amphi B',
      CourseType.lecture,
    ),
    _course(
      'Data Mining',
      DateTime.thursday,
      10,
      15,
      11,
      45,
      'Salle B14',
      CourseType.tutorial,
    ),
    _course(
      'Gestion de projet',
      DateTime.thursday,
      13,
      0,
      14,
      30,
      'Amphi A',
      CourseType.lecture,
    ),
    _course(
      'E-marketing',
      DateTime.friday,
      8,
      30,
      10,
      0,
      'Amphi A',
      CourseType.lecture,
    ),
    _course(
      'Gestion de projet',
      DateTime.friday,
      10,
      15,
      11,
      45,
      'Salle B12',
      CourseType.tutorial,
    ),
    _course(
      'Anglais des affaires',
      DateTime.saturday,
      8,
      30,
      10,
      0,
      'Salle B12',
      CourseType.tutorial,
    ),
  ];

  static DateTime _at(DateTime now, int days, int hour, [int minute = 0]) {
    final DateTime d = now.add(Duration(days: days));
    return DateTime(d.year, d.month, d.day, hour, minute);
  }

  static List<ExamModel> exams(DateTime now) => [
    ExamModel(
      subject: 'Programmation Python',
      date: _at(now, 9, 9),
      durationMinutes: 90,
      room: 'Amphi A',
      coefficient: 2,
      semester: 1,
    ),
    ExamModel(
      subject: 'Cloud Computing',
      date: _at(now, 12, 9),
      durationMinutes: 120,
      room: 'Amphi B',
      coefficient: 3,
      semester: 1,
    ),
    ExamModel(
      subject: 'Développement mobile',
      date: _at(now, 15, 9),
      durationMinutes: 120,
      room: 'Labo Info 2',
      coefficient: 3,
      semester: 1,
    ),
    ExamModel(
      subject: 'Data Mining',
      date: _at(now, 19, 9),
      durationMinutes: 90,
      room: 'Amphi A',
      coefficient: 2,
      semester: 1,
    ),
    ExamModel(
      subject: 'E-commerce',
      date: _at(now, 23, 14),
      durationMinutes: 90,
      room: 'Salle B12',
      coefficient: 1.5,
      semester: 1,
    ),
    ExamModel(
      subject: 'Gestion de projet',
      date: _at(now, 140, 9),
      durationMinutes: 90,
      room: 'Amphi A',
      coefficient: 2,
      semester: 2,
    ),
    ExamModel(
      subject: 'E-marketing',
      date: _at(now, 145, 9),
      durationMinutes: 90,
      room: 'Amphi B',
      coefficient: 1.5,
      semester: 2,
    ),
  ];

  static List<EventModel> events(DateTime now) => [
    EventModel(
      title: "Conférence : l'IA au service du e-commerce",
      description:
          'Une conférence pour découvrir comment les recommandations, les '
          'chatbots et l\'analyse de données transforment la vente en ligne. '
          'Séance de questions-réponses à la fin.',
      date: _at(now, 2, 14),
      location: 'Amphi A',
      category: EventCategory.conference,
      link: 'https://example.org/smartcampus-demo/conference-ia',
    ),
    EventModel(
      title: "Atelier Flutter : de l'idée à l'application",
      description:
          'Atelier pratique de 3 heures : création d\'une application mobile '
          'simple, de la maquette au test sur téléphone. Apportez votre '
          'ordinateur portable.',
      date: _at(now, 5, 9),
      location: 'Labo Info 2',
      category: EventCategory.workshop,
      link: 'https://example.org/smartcampus-demo/atelier-flutter',
    ),
    EventModel(
      title: 'Tournoi de football inter-classes',
      description:
          'Matchs à 7 contre 7 entre les classes. Inscription des équipes '
          'auprès du club sportif avant le tournoi.',
      date: _at(now, 9, 15),
      location: 'Terrain de sport',
      category: EventCategory.sport,
    ),
    EventModel(
      title: 'Journée portes ouvertes',
      description:
          'Présentation des filières, rencontre avec les clubs étudiants et '
          'visite des locaux pour les futurs étudiants.',
      date: _at(now, 16, 10),
      location: 'Hall principal',
      category: EventCategory.campusDay,
    ),
    EventModel(
      title: 'Hackathon E-Business 24 h',
      description:
          'Par équipes de 3 à 5, imaginez et prototypez une solution '
          'e-business en 24 heures. Jury et prix à la clé.',
      date: _at(now, 25, 9),
      location: 'Labo Info 1',
      category: EventCategory.workshop,
      link: 'https://example.org/smartcampus-demo/hackathon',
    ),
  ];

  static List<TaskModel> tasks(String ownerId, DateTime now) => [
    TaskModel(
      ownerId: ownerId,
      title: 'Rapport du mini-projet',
      description: 'Rédiger et mettre en forme le rapport final.',
      subject: 'Cloud Computing',
      deadline: _at(now, 1, 23, 59),
      priority: TaskPriority.high,
    ),
    TaskModel(
      ownerId: ownerId,
      title: 'TP : listes et dictionnaires',
      description: 'Terminer les exercices 4 à 8 du TP.',
      subject: 'Programmation Python',
      deadline: _at(now, 3, 23, 59),
    ),
    TaskModel(
      ownerId: ownerId,
      title: "Maquettes de l'application",
      description: 'Préparer les maquettes des écrans principaux.',
      subject: 'Développement mobile',
      deadline: _at(now, 6, 23, 59),
      priority: TaskPriority.high,
    ),
    TaskModel(
      ownerId: ownerId,
      title: 'Lire le chapitre 2',
      description: 'Classification et arbres de décision.',
      subject: 'Data Mining',
      deadline: _at(now, -2, 23, 59),
      priority: TaskPriority.low,
      isCompleted: true,
    ),
  ];
}
