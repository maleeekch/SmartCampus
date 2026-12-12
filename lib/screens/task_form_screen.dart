import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task_model.dart';
import '../providers/schedule_provider.dart';
import '../theme/app_text_styles.dart';
import '../utils/date_formatter.dart';
import '../utils/validators.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

/// Formulaire d'ajout / modification d'un devoir.
///
/// - `task == null` : création ; sinon modification du devoir reçu.
/// - Notions : Form + GlobalKey, TextFormField et validateurs,
///   DropdownButtonFormField (matière), RadioGroup + RadioListTile
///   (priorité), showDatePicker (date limite).
/// - Retour de données : `Navigator.pop(context, TaskModel)`. L'écran
///   appelant enregistre via le provider ; ce formulaire ne touche pas
///   à la base.
class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, required this.ownerId, this.task});

  final String ownerId;
  final TaskModel? task;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _title = TextEditingController(
    text: widget.task?.title ?? '',
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.task?.description ?? '',
  );

  String? _subject;
  late TaskPriority _priority = widget.task?.priority ?? TaskPriority.medium;
  DateTime? _date;
  bool _dateMissing = false;

  bool get _isEdit => widget.task != null;

  @override
  void initState() {
    super.initState();
    _subject = widget.task?.subject;
    final DateTime? d = widget.task?.deadline;
    if (d != null) _date = DateTime(d.year, d.month, d.day);
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date ?? today,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 3),
    );
    if (picked != null) {
      setState(() {
        _date = picked;
        _dateMissing = false;
      });
    }
  }

  void _submit() {
    final bool valid = _formKey.currentState!.validate();
    setState(() => _dateMissing = _date == null);
    if (!valid || _date == null) return;

    final DateTime d = _date!;
    // Fin de journée : un devoir « pour le 12 » reste valable toute la journée.
    final DateTime deadline = DateTime(d.year, d.month, d.day, 23, 59);
    final TaskModel result =
        widget.task?.copyWith(
          title: _title.text.trim(),
          description: _description.text.trim(),
          subject: _subject,
          deadline: deadline,
          priority: _priority,
        ) ??
        TaskModel(
          ownerId: widget.ownerId,
          title: _title.text.trim(),
          description: _description.text.trim(),
          subject: _subject!,
          deadline: deadline,
          priority: _priority,
        );
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final Set<String> names = {
      for (final c in context.read<ScheduleProvider>().courses) c.name,
      if (widget.task != null) widget.task!.subject,
    };
    final List<String> subjects = names.toList()..sort();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Modifier le devoir' : 'Nouveau devoir'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              CustomTextField(
                controller: _title,
                label: 'Titre',
                hint: 'Ex. : Rapport de TP',
                icon: Icons.title_rounded,
                textCapitalization: TextCapitalization.sentences,
                validator: (v) =>
                    Validators.requiredField(v, field: 'Le titre'),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 6),
                child: Text(
                  'Description (facultatif)',
                  style: AppTextStyles.subtitle.copyWith(
                    fontSize: 13,
                    color: colors.onSurface,
                  ),
                ),
              ),
              TextFormField(
                controller: _description,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Consignes, liens, remarques…',
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 6),
                child: Text(
                  'Matière',
                  style: AppTextStyles.subtitle.copyWith(
                    fontSize: 13,
                    color: colors.onSurface,
                  ),
                ),
              ),
              DropdownButtonFormField<String>(
                initialValue: _subject,
                isExpanded: true,
                decoration: const InputDecoration(
                  hintText: 'Choisissez une matière',
                  prefixIcon: Icon(Icons.menu_book_outlined, size: 20),
                ),
                items: [
                  for (final s in subjects)
                    DropdownMenuItem(value: s, child: Text(s)),
                ],
                onChanged: (v) => setState(() => _subject = v),
                validator: (v) => v == null ? 'Choisissez une matière' : null,
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 6),
                child: Text(
                  'Date limite',
                  style: AppTextStyles.subtitle.copyWith(
                    fontSize: 13,
                    color: colors.onSurface,
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.event_rounded),
                label: Text(
                  _date == null
                      ? 'Choisir une date'
                      : DateFormatter.fullDate(_date!),
                ),
              ),
              if (_dateMissing)
                Padding(
                  padding: const EdgeInsets.only(left: 12, top: 6),
                  child: Text(
                    'Choisissez une date limite',
                    style: AppTextStyles.caption.copyWith(color: colors.error),
                  ),
                ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  'Priorité',
                  style: AppTextStyles.subtitle.copyWith(
                    fontSize: 13,
                    color: colors.onSurface,
                  ),
                ),
              ),
              RadioGroup<TaskPriority>(
                groupValue: _priority,
                onChanged: (p) {
                  if (p != null) setState(() => _priority = p);
                },
                child: Column(
                  children: [
                    for (final p in TaskPriority.values.reversed)
                      RadioListTile<TaskPriority>(
                        value: p,
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(p.label),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              CustomButton(
                label: _isEdit ? 'Enregistrer' : 'Ajouter le devoir',
                icon: Icons.check_rounded,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
