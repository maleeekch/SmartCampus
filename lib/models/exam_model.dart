/// Un examen planifié pour une matière.
class ExamModel {
  final int? id;
  final String subject;
  final DateTime date;
  final int durationMinutes;
  final String room;
  final double coefficient;
  final int semester; // 1 ou 2

  const ExamModel({
    this.id,
    required this.subject,
    required this.date,
    required this.durationMinutes,
    required this.room,
    required this.coefficient,
    required this.semester,
  });

  /// Nombre de jours restants avant l'examen (négatif s'il est passé).
  int daysLeft([DateTime? from]) {
    final DateTime now = from ?? DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime day = DateTime(date.year, date.month, date.day);
    return day.difference(today).inDays;
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'subject': subject,
    'date': date.toIso8601String(),
    'durationMinutes': durationMinutes,
    'room': room,
    'coefficient': coefficient,
    'semester': semester,
  };

  factory ExamModel.fromMap(Map<String, dynamic> map) => ExamModel(
    id: map['id'] as int?,
    subject: map['subject'] as String,
    date: DateTime.parse(map['date'] as String),
    durationMinutes: map['durationMinutes'] as int,
    room: map['room'] as String,
    coefficient: (map['coefficient'] as num).toDouble(),
    semester: map['semester'] as int,
  );
}
