import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/course_model.dart';
import '../providers/schedule_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/date_formatter.dart';
import '../widgets/course_card.dart';
import '../widgets/state_views.dart';
import 'course_details_screen.dart';
import 'main_shell.dart';

/// Emploi du temps : bandeau de la semaine + séances du jour choisi.
///
/// Trois façons de changer de jour :
/// - appui (`onTap`) sur un jour du bandeau ;
/// - **balayage horizontal** (`onHorizontalDragEnd`) sur la liste ;
/// - flèches précédent / suivant et bouton « Aujourd'hui ».
///
/// StatefulWidget : le jour sélectionné et le sens de la transition sont
/// des états locaux à cet écran, `setState` suffit.
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key, required this.onNavigate});

  /// Permet de changer d'onglet quand l'écran de détails renvoie un
  /// [ShellTab] avec `Navigator.pop`.
  final ValueChanged<ShellTab> onNavigate;

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  /// Vitesse minimale (px/s) pour qu'un balayage compte, afin d'ignorer
  /// les mouvements lents ou accidentels.
  static const double _swipeVelocity = 250;

  late DateTime _selected = _dayOnly(DateTime.now());

  /// +1 : on avance (le nouveau jour arrive par la droite), -1 : on recule.
  int _direction = 1;

  static DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  void _select(DateTime day) {
    final DateTime target = _dayOnly(day);
    if (target == _selected) return;
    setState(() {
      _direction = target.isAfter(_selected) ? 1 : -1;
      _selected = target;
    });
  }

  void _shiftDays(int delta) => _select(_selected.add(Duration(days: delta)));

  void _onSwipe(DragEndDetails details) {
    final double v = details.primaryVelocity ?? 0;
    // Doigt vers la gauche (vitesse négative) = jour suivant.
    if (v <= -_swipeVelocity) {
      _shiftDays(1);
    } else if (v >= _swipeVelocity) {
      _shiftDays(-1);
    }
  }

  Future<void> _openDetails(CourseModel course) async {
    // Navigator.push renvoie un Future : il se termine quand l'écran de
    // détails fait Navigator.pop(context, valeur).
    final ShellTab? result = await Navigator.push<ShellTab>(
      context,
      MaterialPageRoute(
        builder: (_) => CourseDetailsScreen(course: course, date: _selected),
      ),
    );
    if (result != null && mounted) widget.onNavigate(result);
  }

  @override
  Widget build(BuildContext context) {
    final ScheduleProvider schedule = context.watch<ScheduleProvider>();
    final DateTime now = DateTime.now();
    final DateTime today = _dayOnly(now);
    final bool isToday = _selected == today;

    Widget body;
    if (schedule.error != null) {
      body = Center(
        child: ErrorView(message: schedule.error!, onRetry: schedule.load),
      );
    } else if (!schedule.hasLoaded) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      final List<CourseModel> courses = schedule.coursesForWeekday(
        _selected.weekday,
      );
      body = Column(
        children: [
          _WeekStrip(
            selected: _selected,
            today: today,
            hasCourses: (d) => schedule.coursesForWeekday(d.weekday).isNotEmpty,
            onSelect: _select,
          ),
          _DaySummary(date: _selected, courses: courses),
          Expanded(
            // GestureDetector opaque : le balayage est détecté même sur les
            // zones vides de l'écran.
            child: GestureDetector(
              key: const Key('schedule-swipe-area'),
              behavior: HitTestBehavior.opaque,
              onHorizontalDragEnd: _onSwipe,
              child: ClipRect(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  transitionBuilder: (child, animation) {
                    // Le nouvel écran entre du côté du balayage ; l'ancien
                    // sort du côté opposé (son animation tourne à l'envers).
                    final bool incoming = child.key == ValueKey(_selected);
                    final double dx = incoming
                        ? _direction.toDouble()
                        : -_direction.toDouble();
                    return SlideTransition(
                      position: Tween<Offset>(
                        begin: Offset(dx, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: FadeTransition(opacity: animation, child: child),
                    );
                  },
                  child: _DayList(
                    key: ValueKey(_selected),
                    courses: courses,
                    now: now,
                    isToday: isToday,
                    onOpen: _openDetails,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _capitalize(DateFormat('MMMM y', 'fr_FR').format(_selected)),
        ),
        actions: [
          IconButton(
            tooltip: 'Jour précédent',
            icon: const Icon(Icons.chevron_left_rounded),
            onPressed: () => _shiftDays(-1),
          ),
          IconButton(
            tooltip: 'Jour suivant',
            icon: const Icon(Icons.chevron_right_rounded),
            onPressed: () => _shiftDays(1),
          ),
          if (!isToday)
            TextButton(
              onPressed: () => _select(today),
              child: const Text("Aujourd'hui"),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: body,
    );
  }

  static String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

/// Bandeau des 7 jours de la semaine du jour sélectionné (lundi → dimanche).
class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.selected,
    required this.today,
    required this.hasCourses,
    required this.onSelect,
  });

  final DateTime selected;
  final DateTime today;
  final bool Function(DateTime) hasCourses;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final DateTime monday = selected.subtract(
      Duration(days: selected.weekday - 1),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
      child: Row(
        children: [
          for (int i = 0; i < 7; i++)
            Expanded(
              child: _DayCell(
                day: monday.add(Duration(days: i)),
                isSelected: monday.add(Duration(days: i)) == selected,
                isToday: monday.add(Duration(days: i)) == today,
                hasCourses: hasCourses(monday.add(Duration(days: i))),
                onTap: onSelect,
              ),
            ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isSelected,
    required this.isToday,
    required this.hasCourses,
    required this.onTap,
  });

  final DateTime day;
  final bool isSelected;
  final bool isToday;
  final bool hasCourses;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    final String label = DateFormat(
      'E',
      'fr_FR',
    ).format(day).replaceAll('.', '');
    final Color onSurface = Theme.of(context).colorScheme.onSurface;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => onTap(day),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: isToday && !isSelected
                ? Border.all(color: AppColors.secondary)
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                maxLines: 1,
                style: AppTextStyles.caption.copyWith(
                  color: isSelected ? Colors.white70 : null,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${day.day}',
                style: AppTextStyles.subtitle.copyWith(
                  color: isSelected ? Colors.white : onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: hasCourses
                      ? (isSelected ? Colors.white : AppColors.secondary)
                      : Colors.transparent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Titre du jour et résumé (« 3 séances · 4 h 30 »).
class _DaySummary extends StatelessWidget {
  const _DaySummary({required this.date, required this.courses});

  final DateTime date;
  final List<CourseModel> courses;

  @override
  Widget build(BuildContext context) {
    final int total = courses.fold(0, (sum, c) => sum + c.durationMinutes);
    final String summary = courses.isEmpty
        ? 'Aucune séance'
        : '${courses.length} séance${courses.length > 1 ? 's' : ''} · '
              '${total ~/ 60} h${total % 60 == 0 ? '' : ' ${total % 60} min'}';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              DateFormatter.fullDate(date),
              key: const Key('schedule-day-title'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.title.copyWith(
                fontSize: 17,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(summary, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

/// Liste des séances d'un jour (ou état vide).
class _DayList extends StatelessWidget {
  const _DayList({
    super.key,
    required this.courses,
    required this.now,
    required this.isToday,
    required this.onOpen,
  });

  final List<CourseModel> courses;
  final DateTime now;
  final bool isToday;
  final ValueChanged<CourseModel> onOpen;

  @override
  Widget build(BuildContext context) {
    if (courses.isEmpty) {
      return ListView(
        children: const [
          EmptyState(
            icon: Icons.weekend_rounded,
            title: 'Pas de cours ce jour',
            message:
                'Balayez vers la gauche ou la droite pour changer de jour.',
          ),
        ],
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      itemCount: courses.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final CourseModel c = courses[i];
        final bool ongoing =
            isToday &&
            !now.isBefore(c.startOn(now)) &&
            now.isBefore(c.endOn(now));
        return CourseCard(course: c, ongoing: ongoing, onTap: () => onOpen(c));
      },
    );
  }
}
