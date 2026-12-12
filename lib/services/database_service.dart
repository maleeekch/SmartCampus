import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/course_model.dart';
import '../models/event_model.dart';
import '../models/exam_model.dart';
import '../models/task_model.dart';
import '../utils/demo_data.dart';
import 'campus_repository.dart';

/// Implémentation SQLite (package sqflite) du [CampusRepository].
///
/// La base `smart_campus.db` est créée au premier lancement, puis remplie
/// avec les données de démonstration. Les données restent après la
/// fermeture de l'application.
class SqfliteCampusRepository implements CampusRepository {
  SqfliteCampusRepository._(this._db);

  final Database _db;

  static const String _dbName = 'smart_campus.db';
  static const int _dbVersion = 2;

  /// Ouvre (ou crée) la base. À appeler une fois au démarrage.
  static Future<SqfliteCampusRepository> open() async {
    final String dir = await getDatabasesPath();
    final Database db = await openDatabase(
      p.join(dir, _dbName),
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
    return SqfliteCampusRepository._(db);
  }

  /// Migration d'une base existante (créée par une version précédente de
  /// l'application) : on complète les données sans les effacer, pour ne pas
  /// perdre les favoris et les devoirs de l'étudiant.
  static Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // v2 : liens d'information des événements de démonstration.
      for (final EventModel e in DemoData.events(DateTime.now())) {
        if (e.link == null) continue;
        await db.update(
          'events',
          {'link': e.link},
          where: 'title = ? AND link IS NULL',
          whereArgs: [e.title],
        );
      }
    }
  }

  /// Création des tables + insertion des données de démonstration.
  /// Une transaction garantit que tout est créé, ou rien en cas d'erreur.
  static Future<void> _onCreate(Database db, int version) async {
    await db.transaction((txn) async {
      await txn.execute('''
        CREATE TABLE courses (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          teacher TEXT NOT NULL,
          room TEXT NOT NULL,
          weekday INTEGER NOT NULL,
          startMinute INTEGER NOT NULL,
          endMinute INTEGER NOT NULL,
          type TEXT NOT NULL
        )''');
      await txn.execute('''
        CREATE TABLE exams (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          subject TEXT NOT NULL,
          date TEXT NOT NULL,
          durationMinutes INTEGER NOT NULL,
          room TEXT NOT NULL,
          coefficient REAL NOT NULL,
          semester INTEGER NOT NULL
        )''');
      await txn.execute('''
        CREATE TABLE events (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          description TEXT NOT NULL,
          date TEXT NOT NULL,
          location TEXT NOT NULL,
          category TEXT NOT NULL,
          link TEXT,
          latitude REAL,
          longitude REAL,
          isFavorite INTEGER NOT NULL DEFAULT 0
        )''');
      await txn.execute('''
        CREATE TABLE tasks (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          ownerId TEXT NOT NULL,
          title TEXT NOT NULL,
          description TEXT NOT NULL,
          subject TEXT NOT NULL,
          deadline TEXT NOT NULL,
          priority TEXT NOT NULL,
          isCompleted INTEGER NOT NULL DEFAULT 0
        )''');
      await txn.execute('CREATE INDEX idx_tasks_owner ON tasks(ownerId)');
      // Mémorise les étudiants ayant déjà reçu les devoirs d'exemple.
      await txn.execute(
        'CREATE TABLE seeded_owners (ownerId TEXT PRIMARY KEY)',
      );

      final DateTime now = DateTime.now();
      for (final CourseModel c in DemoData.courses()) {
        await txn.insert('courses', _withoutId(c.toMap()));
      }
      for (final ExamModel e in DemoData.exams(now)) {
        await txn.insert('exams', _withoutId(e.toMap()));
      }
      for (final EventModel e in DemoData.events(now)) {
        await txn.insert('events', _withoutId(e.toMap()));
      }
    });
  }

  /// SQLite attribue l'id lui-même (AUTOINCREMENT) : on retire la clé.
  static Map<String, dynamic> _withoutId(Map<String, dynamic> map) =>
      Map<String, dynamic>.of(map)..remove('id');

  @override
  Future<List<CourseModel>> getCourses() async {
    final rows = await _db.query(
      'courses',
      orderBy: 'weekday ASC, startMinute ASC',
    );
    return rows.map(CourseModel.fromMap).toList();
  }

  @override
  Future<List<ExamModel>> getExams() async {
    final rows = await _db.query('exams', orderBy: 'date ASC');
    return rows.map(ExamModel.fromMap).toList();
  }

  @override
  Future<List<EventModel>> getEvents() async {
    final rows = await _db.query('events', orderBy: 'date ASC');
    return rows.map(EventModel.fromMap).toList();
  }

  @override
  Future<void> setEventFavorite(int eventId, bool isFavorite) async {
    await _db.update(
      'events',
      {'isFavorite': isFavorite ? 1 : 0},
      where: 'id = ?', // Paramètre « ? » : protège contre l'injection SQL
      whereArgs: [eventId],
    );
  }

  @override
  Future<List<TaskModel>> getTasks(String ownerId) async {
    final rows = await _db.query(
      'tasks',
      where: 'ownerId = ?',
      whereArgs: [ownerId],
      orderBy: 'deadline ASC',
    );
    return rows.map(TaskModel.fromMap).toList();
  }

  @override
  Future<TaskModel> insertTask(TaskModel task) async {
    final int id = await _db.insert('tasks', _withoutId(task.toMap()));
    return task.copyWith(id: id);
  }

  @override
  Future<void> updateTask(TaskModel task) async {
    await _db.update(
      'tasks',
      _withoutId(task.toMap()),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  @override
  Future<void> deleteTask(int taskId) async {
    await _db.delete('tasks', where: 'id = ?', whereArgs: [taskId]);
  }

  @override
  Future<void> seedDemoTasksOnce(String ownerId) async {
    await _db.transaction((txn) async {
      final existing = await txn.query(
        'seeded_owners',
        where: 'ownerId = ?',
        whereArgs: [ownerId],
      );
      if (existing.isNotEmpty) return;
      for (final TaskModel t in DemoData.tasks(ownerId, DateTime.now())) {
        await txn.insert('tasks', _withoutId(t.toMap()));
      }
      await txn.insert('seeded_owners', {'ownerId': ownerId});
    });
  }
}
