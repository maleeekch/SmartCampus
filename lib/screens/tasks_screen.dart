import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task_model.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/state_views.dart';
import '../widgets/task_tile.dart';
import 'task_details_screen.dart';
import 'task_form_screen.dart';

/// Filtres de la liste des devoirs.
enum TaskFilter {
  all('Tous'),
  pending('En cours'),
  done('Terminés');

  const TaskFilter(this.label);
  final String label;
}

/// Devoirs (étape 4) : recherche, filtres, ajout (bouton +), détails (appui),
/// menu Modifier / Supprimer (appui prolongé), annulation de suppression.
///
/// Le filtre et la recherche sont des états locaux (`setState`) ; les
/// devoirs eux-mêmes sont dans le [TaskProvider].
class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final TextEditingController _search = TextEditingController();
  TaskFilter _filter = TaskFilter.all;
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<TaskModel> _visible(List<TaskModel> all) {
    final String q = _query.trim().toLowerCase();
    return all.where((t) {
      final bool okFilter = switch (_filter) {
        TaskFilter.all => true,
        TaskFilter.pending => !t.isCompleted,
        TaskFilter.done => t.isCompleted,
      };
      final bool okQuery =
          q.isEmpty ||
          t.title.toLowerCase().contains(q) ||
          t.subject.toLowerCase().contains(q);
      return okFilter && okQuery;
    }).toList();
  }

  void _snack(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), action: action));
  }

  Future<void> _toggle(TaskModel task) async {
    try {
      await context.read<TaskProvider>().toggleCompleted(task);
    } catch (_) {
      if (mounted) _snack('Impossible de mettre à jour le devoir.');
    }
  }

  Future<void> _add() async {
    final String? ownerId = context.read<AuthProvider>().user?.id;
    if (ownerId == null) return;
    final TaskModel? created = await Navigator.push<TaskModel>(
      context,
      MaterialPageRoute(builder: (_) => TaskFormScreen(ownerId: ownerId)),
    );
    if (created == null || !mounted) return;
    try {
      await context.read<TaskProvider>().addTask(created);
      if (mounted) _snack('Devoir ajouté.');
    } catch (_) {
      if (mounted) _snack("Impossible d'ajouter le devoir.");
    }
  }

  Future<void> _edit(TaskModel task) async {
    final TaskModel? updated = await Navigator.push<TaskModel>(
      context,
      MaterialPageRoute(
        builder: (_) => TaskFormScreen(ownerId: task.ownerId, task: task),
      ),
    );
    if (updated == null || !mounted) return;
    try {
      await context.read<TaskProvider>().updateTask(updated);
      if (mounted) _snack('Devoir modifié.');
    } catch (_) {
      if (mounted) _snack('Impossible de modifier le devoir.');
    }
  }

  Future<void> _delete(TaskModel task) async {
    final TaskProvider provider = context.read<TaskProvider>();
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer ce devoir ?'),
        content: Text('« ${task.title} » sera supprimé.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await provider.deleteTask(task);
    } catch (_) {
      if (mounted) _snack('Impossible de supprimer le devoir.');
      return;
    }
    if (!mounted) return;
    _snack(
      'Devoir supprimé.',
      action: SnackBarAction(
        label: 'Rétablir',
        onPressed: () => provider.addTask(task),
      ),
    );
  }

  Future<void> _openDetails(TaskModel task) async {
    final String? action = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => TaskDetailsScreen(task: task)),
    );
    if (!mounted) return;
    // Le détail peut avoir changé le devoir (case cochée) : version à jour.
    final TaskModel current = context.read<TaskProvider>().tasks.firstWhere(
      (t) => t.id == task.id,
      orElse: () => task,
    );
    if (action == 'edit') {
      await _edit(current);
    } else if (action == 'delete') {
      await _delete(current);
    }
  }

  void _showMenu(TaskModel task) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                task.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.subtitle,
              ),
              subtitle: Text(task.subject),
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Modifier'),
              onTap: () {
                Navigator.pop(ctx);
                _edit(task);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.error,
              ),
              title: const Text('Supprimer'),
              onTap: () {
                Navigator.pop(ctx);
                _delete(task);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final TaskProvider provider = context.watch<TaskProvider>();
    final DateTime now = DateTime.now();

    Widget body;
    if (provider.error != null) {
      body = Center(
        child: ErrorView(message: provider.error!, onRetry: provider.reload),
      );
    } else if (!provider.hasLoaded) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      final List<TaskModel> tasks = _visible(provider.tasks);
      body = ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
        children: [
          _ProgressHeader(provider: provider),
          const SizedBox(height: 12),
          TextField(
            controller: _search,
            onChanged: (v) => setState(() => _query = v),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Rechercher un devoir ou une matière',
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
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              for (final f in TaskFilter.values)
                ChoiceChip(
                  label: Text(f.label),
                  selected: _filter == f,
                  onSelected: (_) => setState(() => _filter = f),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (tasks.isEmpty)
            EmptyState(
              icon: provider.tasks.isEmpty
                  ? Icons.checklist_rounded
                  : Icons.search_off_rounded,
              title: provider.tasks.isEmpty
                  ? 'Aucun devoir'
                  : 'Aucun résultat',
              message: provider.tasks.isEmpty
                  ? 'Appuyez sur « Nouveau devoir » pour en ajouter un.'
                  : 'Essayez un autre filtre ou une autre recherche.',
            )
          else
            for (final TaskModel task in tasks)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TaskTile(
                  key: ValueKey(task.id),
                  task: task,
                  now: now,
                  onToggle: () => _toggle(task),
                  onOpen: () => _openDetails(task),
                  onLongPress: () => _showMenu(task),
                ),
              ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Mes devoirs')),
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nouveau devoir'),
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.provider});

  final TaskProvider provider;

  @override
  Widget build(BuildContext context) {
    final int total = provider.completedCount + provider.pendingCount;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            SizedBox(
              width: 56,
              height: 56,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: provider.progress,
                    strokeWidth: 6,
                    color: AppColors.success,
                    backgroundColor: AppColors.success.withValues(alpha: 0.15),
                  ),
                  Center(
                    child: Text(
                      '${(provider.progress * 100).round()}%',
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Progression',
                    style: AppTextStyles.subtitle.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    '${provider.completedCount} sur $total devoirs terminés',
                    style: AppTextStyles.body,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
