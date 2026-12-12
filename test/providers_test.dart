import 'package:flutter_test/flutter_test.dart';
import 'package:smart_campus/models/course_model.dart';
import 'package:smart_campus/models/event_model.dart';
import 'package:smart_campus/providers/event_provider.dart';
import 'package:smart_campus/providers/exam_provider.dart';
import 'package:smart_campus/providers/schedule_provider.dart';
import 'package:smart_campus/providers/task_provider.dart';

import 'fakes/in_memory_repository.dart';

void main() {
  // Le samedi 5 décembre 2026 sert de date de référence.
  final DateTime saturday = DateTime(2026, 12, 5, 11);
  final DateTime monday9h = DateTime(2026, 12, 7, 9);

  group('ScheduleProvider', () {
    late ScheduleProvider schedule;

    setUp(() async {
      schedule = ScheduleProvider(InMemoryCampusRepository(now: saturday));
      await schedule.load();
    });

    test('chargement des 14 séances de démo', () {
      expect(schedule.hasLoaded, isTrue);
      expect(schedule.courses.length, 14);
      expect(schedule.coursesForWeekday(DateTime.monday).length, 3);
      expect(schedule.coursesForWeekday(DateTime.sunday), isEmpty);
    });

    test('séance en cours le lundi à 9 h', () {
      final CourseSession? s = schedule.nextSession(monday9h);
      expect(s, isNotNull);
      expect(s!.course.name, 'Développement mobile');
      expect(s.isOngoing(monday9h), isTrue);
      expect(schedule.remainingToday(monday9h), 3);
    });

    test('samedi après le dernier cours → lundi 8 h 30', () {
      final CourseSession? s = schedule.nextSession(saturday);
      expect(s!.start, DateTime(2026, 12, 7, 8, 30));
      expect(s.isOngoing(saturday), isFalse);
    });
  });

  group('TaskProvider', () {
    late InMemoryCampusRepository repo;
    late TaskProvider tasks;

    setUp(() async {
      repo = InMemoryCampusRepository(now: saturday);
      tasks = TaskProvider(repo);
      await tasks.load('u1');
    });

    test('4 devoirs d\'exemple, 1 terminé → 25 %', () {
      expect(tasks.tasks.length, 4);
      expect(tasks.pendingCount, 3);
      expect(tasks.progress, 0.25);
      // Les devoirs terminés sont rangés à la fin.
      expect(tasks.tasks.last.isCompleted, isTrue);
    });

    test('les exemples ne sont ajoutés qu\'une seule fois', () async {
      await tasks.reload();
      expect(tasks.tasks.length, 4);
    });

    test('cocher un devoir met à jour compteur, progression et base', () async {
      int notifications = 0;
      tasks.addListener(() => notifications++);

      await tasks.toggleCompleted(tasks.pendingTasks.first);

      expect(tasks.pendingCount, 2);
      expect(tasks.progress, 0.5);
      expect(notifications, greaterThan(0));
      final stored = await repo.getTasks('u1');
      expect(stored.where((t) => t.isCompleted).length, 2);
    });

    test('retour arrière si la base échoue', () async {
      repo.failWrites = true;
      await expectLater(
        tasks.toggleCompleted(tasks.pendingTasks.first),
        throwsException,
      );
      expect(tasks.pendingCount, 3);
    });

    test('chaque étudiant a ses propres devoirs ; clear() vide tout', () async {
      final TaskProvider other = TaskProvider(repo);
      await other.load('u2');
      await other.toggleCompleted(other.pendingTasks.first);
      await tasks.reload();
      expect(tasks.pendingCount, 3, reason: 'u1 non affecté par u2');

      tasks.clear();
      expect(tasks.tasks, isEmpty);
      expect(tasks.hasLoaded, isFalse);
    });
  });

  test('ExamProvider : prochain examen et examens à venir', () async {
    final ExamProvider exams = ExamProvider(
      InMemoryCampusRepository(now: saturday),
    );
    await exams.load();
    expect(exams.nextExam(saturday)!.subject, 'Programmation Python');
    expect(exams.nextExam(saturday)!.daysLeft(saturday), 9);
    expect(exams.upcoming(saturday).length, 7);
    // 30 jours plus tard, seuls les examens du semestre 2 restent.
    final DateTime later = saturday.add(const Duration(days: 30));
    expect(exams.upcoming(later).every((e) => e.semester == 2), isTrue);
  });

  test('EventProvider : favori enregistré et retour arrière', () async {
    final repo = InMemoryCampusRepository(now: saturday);
    final EventProvider events = EventProvider(repo);
    await events.load();
    final EventModel first = events.upcoming(saturday).first;

    await events.toggleFavorite(first);
    expect(events.favorites.length, 1);
    expect((await repo.getEvents()).where((e) => e.isFavorite).length, 1);

    repo.failWrites = true;
    await expectLater(
      events.toggleFavorite(events.favorites.first),
      throwsException,
    );
    expect(events.favorites.length, 1);
  });
}
