import 'package:flutter/foundation.dart';

import '../models/exam_model.dart';
import '../services/campus_repository.dart';
import 'load_state.dart';

/// Calendrier des examens.
class ExamProvider extends ChangeNotifier with LoadState {
  ExamProvider(this._repository);

  final CampusRepository _repository;
  List<ExamModel> _exams = [];

  List<ExamModel> get exams => List.unmodifiable(_exams);

  Future<void> load() => runLoad(() async {
    _exams = await _repository.getExams();
  });

  /// Examens d'aujourd'hui ou à venir, du plus proche au plus lointain.
  List<ExamModel> upcoming(DateTime now) =>
      _exams.where((e) => e.daysLeft(now) >= 0).toList()
        ..sort((a, b) => a.date.compareTo(b.date));

  ExamModel? nextExam(DateTime now) {
    final List<ExamModel> list = upcoming(now);
    return list.isEmpty ? null : list.first;
  }
}
