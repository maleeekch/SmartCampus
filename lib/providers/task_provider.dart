import 'package:flutter/foundation.dart';

import '../models/task_model.dart';
import '../services/campus_repository.dart';
import 'load_state.dart';

/// Devoirs de l'étudiant connecté.
///
/// Exemple de réactivité demandé dans le cahier des charges : quand un
/// devoir est coché, `notifyListeners()` met à jour en même temps la liste,
/// le compteur du tableau de bord, la barre de progression et le badge de
/// l'onglet « Tâches ».
class TaskProvider extends ChangeNotifier with LoadState {
  TaskProvider(this._repository);

  final CampusRepository _repository;
  List<TaskModel> _tasks = [];
  String? _ownerId;

  /// Devoirs non terminés d'abord (par date limite), puis terminés.
  List<TaskModel> get tasks {
    final List<TaskModel> sorted = List.of(_tasks)
      ..sort((a, b) {
        if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
        return a.deadline.compareTo(b.deadline);
      });
    return List.unmodifiable(sorted);
  }

  List<TaskModel> get pendingTasks =>
      tasks.where((t) => !t.isCompleted).toList();

  int get pendingCount => _tasks.where((t) => !t.isCompleted).length;

  int get completedCount => _tasks.where((t) => t.isCompleted).length;

  /// Avancement entre 0 et 1 (0 s'il n'y a aucun devoir).
  double get progress => _tasks.isEmpty ? 0 : completedCount / _tasks.length;

  Future<void> load(String ownerId) => runLoad(() async {
    _ownerId = ownerId;
    await _repository.seedDemoTasksOnce(ownerId);
    _tasks = await _repository.getTasks(ownerId);
  });

  Future<void> reload() async {
    if (_ownerId != null) await load(_ownerId!);
  }

  /// Coche / décoche un devoir.
  ///
  /// Mise à jour « optimiste » : l'interface change immédiatement, puis la
  /// base est mise à jour. En cas d'échec, on revient en arrière et on
  /// relance l'erreur pour que l'écran l'affiche.
  Future<void> toggleCompleted(TaskModel task) async {
    final int index = _tasks.indexWhere((t) => t.id == task.id);
    if (index == -1) return;
    final TaskModel previous = _tasks[index];
    final TaskModel updated = previous.copyWith(
      isCompleted: !previous.isCompleted,
    );

    _tasks[index] = updated;
    notifyListeners();
    try {
      await _repository.updateTask(updated);
    } catch (_) {
      _tasks[index] = previous;
      notifyListeners();
      rethrow;
    }
  }

  /// Ajoute un devoir (la base attribue l'identifiant).
  Future<TaskModel> addTask(TaskModel task) async {
    final TaskModel saved = await _repository.insertTask(task);
    _tasks.add(saved);
    notifyListeners();
    return saved;
  }

  /// Enregistre les modifications d'un devoir existant.
  Future<void> updateTask(TaskModel task) async {
    final int index = _tasks.indexWhere((t) => t.id == task.id);
    if (index == -1) return;
    await _repository.updateTask(task);
    _tasks[index] = task;
    notifyListeners();
  }

  /// Supprime un devoir. L'écran propose ensuite « Annuler » via
  /// [addTask] avec le même modèle.
  Future<void> deleteTask(TaskModel task) async {
    final int? id = task.id;
    if (id == null) return;
    await _repository.deleteTask(id);
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  /// Vide les données à la déconnexion (un autre étudiant peut se connecter).
  void clear() {
    _tasks = [];
    _ownerId = null;
    resetLoadState();
    notifyListeners();
  }
}
