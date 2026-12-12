import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/course_model.dart';
import '../models/exam_model.dart';
import '../models/task_model.dart';
import '../providers/exam_provider.dart';
import '../providers/schedule_provider.dart';
import '../providers/task_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/date_formatter.dart';
import '../widgets/state_views.dart';

/// Résumé d'une matière, calculé à partir des cours, examens et devoirs.
///
/// Ce n'est pas stocké en base : on le recompose à chaque affichage, ce qui
/// évite de garder une quatrième copie des mêmes données.
class SubjectInfo {
  const SubjectInfo({
    required this.name,
    required this.sessions,
    required this.exams,
    required this.pendingTasks,
  });

  final String name;
  final List<CourseModel> sessions;
  final List<ExamModel> exams;
  final int pendingTasks;

  String get teacher => sessions.isEmpty ? '—' : sessions.first.teacher;

  /// Heures de cours par semaine (en minutes).
  int get weeklyMinutes => sessions.fold(0, (s, c) => s + c.durationMinutes);

  /// Semestre de la matière d'après son examen (null s'il n'en a pas).
  int? get semester => exams.isEmpty ? null : exams.first.semester;

  double? get coefficient => exams.isEmpty ? null : exams.first.coefficient;

  /// Regroupe cours, examens et devoirs par nom de matière.
  static List<SubjectInfo> build({
    required List<CourseModel> courses,
    required List<ExamModel> exams,
    required List<TaskModel> pending,
  }) {
    final Set<String> names = {
      for (final c in courses) c.name,
      for (final e in exams) e.subject,
    };
    final List<SubjectInfo> list = [
      for (final n in names)
        SubjectInfo(
          name: n,
          sessions: courses.where((c) => c.name == n).toList()
            ..sort((a, b) => a.weekday.compareTo(b.weekday)),
          exams: exams.where((e) => e.subject == n).toList()
            ..sort((a, b) => a.date.compareTo(b.date)),
          pendingTasks: pending.where((t) => t.subject == n).length,
        ),
    ];
    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }
}

/// Examens et matières : deux onglets, avec une recherche et un filtre
/// de semestre partagés.
///
/// - Onglet « Examens » : calendrier trié par date, compte à rebours.
/// - Onglet « Matières » : une carte par matière ; appui = fiche détaillée.
///
/// La recherche et le semestre sont des états locaux (`setState`) ; les
/// données viennent des providers.
class ExamsScreen extends StatefulWidget {
  const ExamsScreen({super.key});

  @override
  State<ExamsScreen> createState() => _ExamsScreenState();
}

class _ExamsScreenState extends State<ExamsScreen> {
  static const List<String> _days = [
    'Lundi',
    'Mardi',
    'Mercredi',
    'Jeudi',
    'Vendredi',
    'Samedi',
    'Dimanche',
  ];

  final TextEditingController _search = TextEditingController();
  String _query = '';

  /// null = les deux semestres.
  int? _semester;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(String text) =>
      _query.trim().isEmpty ||
      text.toLowerCase().contains(_query.trim().toLowerCase());

  void _openSubject(SubjectInfo s) {
    final DateTime now = DateTime.now();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.8,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            children: [
              Text(s.name, style: AppTextStyles.title),
              const SizedBox(height: 4),
              Text(
                s.semester == null
                    ? 'Pas d’examen planifié'
                    : 'Semestre ${s.semester} · coefficient ${_coef(s.coefficient!)}',
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 12),
              _SheetLine(icon: Icons.person_outline_rounded, text: s.teacher),
              _SheetLine(
                icon: Icons.schedule_rounded,
                text: '${_hours(s.weeklyMinutes)} de cours par semaine',
              ),
              _SheetLine(
                icon: Icons.checklist_rounded,
                text: s.pendingTasks == 0
                    ? 'Aucun devoir en attente'
                    : '${s.pendingTasks} devoir${s.pendingTasks > 1 ? 's' : ''} en attente',
              ),
              const SizedBox(height: 8),
              const Text('Séances', style: AppTextStyles.subtitle),
              const SizedBox(height: 4),
              for (final CourseModel c in s.sessions)
                _SheetLine(
                  icon: Icons.event_repeat_rounded,
                  text:
                      '${_days[c.weekday - 1]} ${c.timeRange} · ${c.room} · ${c.type.label}',
                ),
              if (s.exams.isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text('Examen', style: AppTextStyles.subtitle),
                const SizedBox(height: 4),
                for (final ExamModel e in s.exams)
                  _SheetLine(
                    icon: Icons.edit_calendar_rounded,
                    text:
                        '${DateFormatter.fullDate(e.date)} · ${DateFormatter.time(e.date)} · ${e.room} (${_countdown(e, now)})',
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  static String _coef(double c) =>
      c == c.roundToDouble()
      ? c.toInt().toString()
      : c.toString().replaceAll('.', ',');

  static String _hours(int minutes) =>
      '${minutes ~/ 60} h${minutes % 60 == 0 ? '' : ' ${minutes % 60} min'}';

  static String _countdown(ExamModel e, DateTime now) =>
      e.daysLeft(now) < 0 ? 'Terminé' : DateFormatter.countdown(e.daysLeft(now));

  @override
  Widget build(BuildContext context) {
    final ExamProvider examProvider = context.watch<ExamProvider>();
    final ScheduleProvider schedule = context.watch<ScheduleProvider>();
    final TaskProvider tasks = context.watch<TaskProvider>();
    final DateTime now = DateTime.now();

    Widget content;
    if (examProvider.error != null) {
      content = Center(
        child: ErrorView(
          message: examProvider.error!,
          onRetry: examProvider.load,
        ),
      );
    } else if (!examProvider.hasLoaded) {
      content = const Center(child: CircularProgressIndicator());
    } else {
      // Examens : à venir d'abord (par date), puis les examens passés.
      final List<ExamModel> exams =
          examProvider.exams
              .where(
                (e) =>
                    (_semester == null || e.semester == _semester) &&
                    (_matches(e.subject) || _matches(e.room)),
              )
              .toList()
            ..sort((a, b) {
              final bool pa = a.daysLeft(now) < 0;
              final bool pb = b.daysLeft(now) < 0;
              if (pa != pb) return pa ? 1 : -1;
              return a.date.compareTo(b.date);
            });

      final List<SubjectInfo> subjects = SubjectInfo.build(
        courses: schedule.courses,
        exams: examProvider.exams,
        pending: tasks.pendingTasks,
      ).where((s) {
        final bool okSemester = _semester == null || s.semester == _semester;
        // Le nom, une salle de cours ou une salle d'examen suffisent.
        final bool okQuery =
            _matches(s.name) ||
            s.sessions.any((c) => _matches(c.room)) ||
            s.exams.any((e) => _matches(e.room));
        return okSemester && okQuery;
      }).toList();

      content = Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: TextField(
              controller: _search,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Rechercher une matière ou une salle',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Effacer la recherche',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _search.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                children: [
                  for (final (int? value, String label) in [
                    (null, 'Tous'),
                    (1, 'Semestre 1'),
                    (2, 'Semestre 2'),
                  ])
                    ChoiceChip(
                      label: Text(label),
                      selected: _semester == value,
                      onSelected: (_) => setState(() => _semester = value),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _ExamList(exams: exams, now: now),
                _SubjectList(subjects: subjects, onOpen: _openSubject),
              ],
            ),
          ),
        ],
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Examens et matières'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Examens'),
              Tab(text: 'Matières'),
            ],
          ),
        ),
        body: content,
      ),
    );
  }
}

class _ExamList extends StatelessWidget {
  const _ExamList({required this.exams, required this.now});

  final List<ExamModel> exams;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    if (exams.isEmpty) {
      return ListView(
        children: const [
          EmptyState(
            icon: Icons.search_off_rounded,
            title: 'Aucun résultat',
            message: 'Essayez un autre semestre ou une autre recherche.',
          ),
        ],
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      itemCount: exams.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) => _ExamCard(exam: exams[i], now: now),
    );
  }
}

class _ExamCard extends StatelessWidget {
  const _ExamCard({required this.exam, required this.now});

  final ExamModel exam;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final int days = exam.daysLeft(now);
    final bool past = days < 0;
    final Color chip = past
        ? AppColors.textHint
        : days <= 7
        ? AppColors.warning
        : AppColors.secondary;
    final DateTime end = exam.date.add(Duration(minutes: exam.durationMinutes));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exam.subject,
                    style: AppTextStyles.subtitle.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormatter.fullDate(exam.date),
                    style: AppTextStyles.body,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${DateFormatter.time(exam.date)} – ${DateFormatter.time(end)} · ${exam.room}',
                    style: AppTextStyles.caption,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Semestre ${exam.semester} · coefficient '
                    '${_ExamsScreenState._coef(exam.coefficient)}',
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: chip.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                past ? 'Terminé' : DateFormatter.countdown(days),
                style: AppTextStyles.caption.copyWith(
                  color: past ? AppColors.textSecondary : chip,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubjectList extends StatelessWidget {
  const _SubjectList({required this.subjects, required this.onOpen});

  final List<SubjectInfo> subjects;
  final ValueChanged<SubjectInfo> onOpen;

  @override
  Widget build(BuildContext context) {
    if (subjects.isEmpty) {
      return ListView(
        children: const [
          EmptyState(
            icon: Icons.search_off_rounded,
            title: 'Aucun résultat',
            message: 'Essayez un autre semestre ou une autre recherche.',
          ),
        ],
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      itemCount: subjects.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final SubjectInfo s = subjects[i];
        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onOpen(s),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Color(0x1F3478C9),
                    child: Icon(
                      Icons.menu_book_rounded,
                      color: AppColors.secondary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.name,
                          style: AppTextStyles.subtitle.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        Text(
                          s.semester == null
                              ? 'Sans examen planifié'
                              : 'Semestre ${s.semester} · coef. '
                                    '${_ExamsScreenState._coef(s.coefficient!)}',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SheetLine extends StatelessWidget {
  const _SheetLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.secondary),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: AppTextStyles.body)),
        ],
      ),
    );
  }
}
