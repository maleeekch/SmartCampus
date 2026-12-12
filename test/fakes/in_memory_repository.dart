import 'package:smart_campus/models/course_model.dart';
import 'package:smart_campus/models/event_model.dart';
import 'package:smart_campus/models/exam_model.dart';
import 'package:smart_campus/models/task_model.dart';
import 'package:smart_campus/services/campus_repository.dart';
import 'package:smart_campus/utils/demo_data.dart';

/// Repository en mémoire pour les tests : mêmes données de démo que
/// SQLite, mais sans plugin natif (sqflite ne fonctionne pas dans
/// `flutter test`). C'est l'intérêt d'avoir une interface abstraite.
class InMemoryCampusRepository implements CampusRepository {
  InMemoryCampusRepository({DateTime? now}) : _now = now ?? DateTime.now() {
    int id = 1;
    _courses = [
      for (final c in DemoData.courses())
        CourseModel.fromMap(c.toMap()..['id'] = id++),
    ];
    _exams = [
      for (final e in DemoData.exams(_now))
        ExamModel.fromMap(e.toMap()..['id'] = id++),
    ];
    _events = [
      for (final e in DemoData.events(_now))
        EventModel.fromMap(e.toMap()..['id'] = id++),
    ];
  }

  final DateTime _now;
  late final List<CourseModel> _courses;
  late final List<ExamModel> _exams;
  late List<EventModel> _events;
  final List<TaskModel> _tasks = [];
  final Set<String> _seeded = {};
  int _nextTaskId = 1000;

  /// Si vrai, les écritures échouent (pour tester le retour arrière).
  bool failWrites = false;

  void _checkWrite() {
    if (failWrites) throw Exception('écriture impossible');
  }

  @override
  Future<List<CourseModel>> getCourses() async => List.of(_courses);

  @override
  Future<List<ExamModel>> getExams() async => List.of(_exams);

  @override
  Future<List<EventModel>> getEvents() async => List.of(_events);

  @override
  Future<void> setEventFavorite(int eventId, bool isFavorite) async {
    _checkWrite();
    _events = [
      for (final e in _events)
        e.id == eventId ? e.copyWith(isFavorite: isFavorite) : e,
    ];
  }

  @override
  Future<List<TaskModel>> getTasks(String ownerId) async =>
      _tasks.where((t) => t.ownerId == ownerId).toList();

  @override
  Future<TaskModel> insertTask(TaskModel task) async {
    _checkWrite();
    final TaskModel saved = task.copyWith(id: _nextTaskId++);
    _tasks.add(saved);
    return saved;
  }

  @override
  Future<void> updateTask(TaskModel task) async {
    _checkWrite();
    final int i = _tasks.indexWhere((t) => t.id == task.id);
    if (i != -1) _tasks[i] = task;
  }

  @override
  Future<void> deleteTask(int taskId) async {
    _checkWrite();
    _tasks.removeWhere((t) => t.id == taskId);
  }

  @override
  Future<void> seedDemoTasksOnce(String ownerId) async {
    if (!_seeded.add(ownerId)) return;
    for (final t in DemoData.tasks(ownerId, _now)) {
      await insertTask(t);
    }
  }
}
