import '../models/course_model.dart';
import '../models/event_model.dart';
import '../models/exam_model.dart';
import '../models/task_model.dart';

/// Contrat d'accès aux données du campus.
///
/// Les providers dépendent de cette interface abstraite, pas de SQLite
/// directement. Avantages :
/// - dans l'application, on utilise [SqfliteCampusRepository] (base locale) ;
/// - dans les tests, on peut passer une version en mémoire, rapide et
///   sans plugin natif ;
/// - plus tard, une version « API REST » pourrait remplacer SQLite sans
///   toucher aux écrans.
abstract class CampusRepository {
  Future<List<CourseModel>> getCourses();

  Future<List<ExamModel>> getExams();

  Future<List<EventModel>> getEvents();

  Future<void> setEventFavorite(int eventId, bool isFavorite);

  Future<List<TaskModel>> getTasks(String ownerId);

  /// Insère la tâche et renvoie la copie avec son id attribué par la base.
  Future<TaskModel> insertTask(TaskModel task);

  Future<void> updateTask(TaskModel task);

  Future<void> deleteTask(int taskId);

  /// Ajoute quelques devoirs d'exemple la première fois qu'un étudiant se
  /// connecte, pour que le tableau de bord ne soit pas vide en démonstration.
  /// Ne fait rien si cet étudiant a déjà reçu les exemples.
  Future<void> seedDemoTasksOnce(String ownerId);
}
