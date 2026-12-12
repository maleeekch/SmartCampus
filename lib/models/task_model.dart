/// Priorité d'un devoir.
enum TaskPriority {
  low('Basse'),
  medium('Moyenne'),
  high('Haute');

  const TaskPriority(this.label);
  final String label;
}

/// Un devoir ou une tâche de l'étudiant.
class TaskModel {
  final int? id;
  final String ownerId; // Id de l'étudiant : chacun ne voit que ses devoirs
  final String title;
  final String description;
  final String subject; // Matière liée
  final DateTime deadline;
  final TaskPriority priority;
  final bool isCompleted;

  const TaskModel({
    this.id,
    required this.ownerId,
    required this.title,
    required this.description,
    required this.subject,
    required this.deadline,
    this.priority = TaskPriority.medium,
    this.isCompleted = false,
  });

  /// En retard : date limite dépassée et tâche non terminée.
  bool isOverdue([DateTime? now]) =>
      !isCompleted && deadline.isBefore(now ?? DateTime.now());

  /// Les modèles sont immuables : on crée une copie modifiée plutôt que de
  /// changer l'objet existant. Cela rend les mises à jour de l'interface
  /// prévisibles.
  TaskModel copyWith({
    int? id,
    String? title,
    String? description,
    String? subject,
    DateTime? deadline,
    TaskPriority? priority,
    bool? isCompleted,
  }) {
    return TaskModel(
      id: id ?? this.id,
      ownerId: ownerId,
      title: title ?? this.title,
      description: description ?? this.description,
      subject: subject ?? this.subject,
      deadline: deadline ?? this.deadline,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'ownerId': ownerId,
    'title': title,
    'description': description,
    'subject': subject,
    'deadline': deadline.toIso8601String(),
    'priority': priority.name,
    'isCompleted': isCompleted ? 1 : 0, // SQLite n'a pas de booléen
  };

  factory TaskModel.fromMap(Map<String, dynamic> map) => TaskModel(
    id: map['id'] as int?,
    ownerId: map['ownerId'] as String,
    title: map['title'] as String,
    description: map['description'] as String,
    subject: map['subject'] as String,
    deadline: DateTime.parse(map['deadline'] as String),
    priority: TaskPriority.values.byName(map['priority'] as String),
    isCompleted: (map['isCompleted'] as int) == 1,
  );
}
