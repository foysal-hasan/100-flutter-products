import 'package:taskflow/core/core.dart';

import '../../domain/planning.dart';
import '../../domain/project.dart';
import '../../domain/recurrence.dart';
import '../../domain/task.dart';
import '../cubits/planner_cubit.dart';
import '../widgets/recurrence_field.dart';
import '../widgets/toggle_chip.dart';

/// Creates a task, or edits [task]. [draft] prefills a new one.
class TaskFormPage extends StatefulWidget {
  const TaskFormPage({
    super.key,
    this.task,
    this.draft,
    this.projectId,
    this.section,
    this.initialDue,
  });

  final Task? task;
  final Task? draft;
  final String? projectId;
  final String? section;
  final DateTime? initialDue;

  @override
  State<TaskFormPage> createState() => _TaskFormPageState();
}

class _TaskFormPageState extends State<TaskFormPage> {
  final _form = GlobalKey<FormState>();
  late Task _task = widget.task ?? widget.draft ?? _blank();
  late final _title = TextEditingController(text: _task.title);
  late final _notes = TextEditingController(text: _task.notes);

  Task _blank() {
    final now = DateTime.now();
    final today = context.read<PlannerCubit>().state.newTasksToday;
    return Task(
      id: newId(),
      title: '',
      createdAt: now,
      projectId: widget.projectId,
      section: widget.section,
      due: widget.initialDue ?? (today ? now.dateOnly : null),
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _set(Task task) => setState(() => _task = task);

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final first = DateTime(now.year - 2);
    final due = _task.due ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: due.isBefore(first) ? now : due,
      firstDate: first,
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null && mounted) _set(_task.rescheduled(picked));
  }

  Future<void> _pickTime() async {
    final due = _task.due!;
    final picked = await showTimePicker(
      context: context,
      initialTime: _task.hasTime
          ? TimeOfDay.fromDateTime(due)
          : const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked == null || !mounted) return;
    _set(
      _task.copyWith(
        hasTime: true,
        due: () =>
            DateTime(due.year, due.month, due.day, picked.hour, picked.minute),
      ),
    );
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Task>>();
    final task = _task.copyWith(
      title: _title.text.trim(),
      notes: _notes.text.trim(),
    );
    widget.task == null ? cubit.add(task) : cubit.update(task);
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final projects = context
        .watch<CollectionCubit<Project>>()
        .state
        .items
        .where((p) => !p.archived || p.id == _task.projectId)
        .toList();
    final labels = context.watch<CollectionCubit<Label>>().state.items;
    final project = projects.where((p) => p.id == _task.projectId).firstOrNull;
    final due = _task.due;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task == null ? 'New task' : 'Edit task'),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(Gap.lg),
        child: FilledButton(onPressed: _save, child: const Text('Save task')),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            TextFormField(
              controller: _title,
              maxLength: 80,
              textCapitalization: TextCapitalization.sentences,
              validator: Validators.required,
              decoration: const InputDecoration(
                labelText: 'What needs to be done?',
              ),
            ),
            const SizedBox(height: Gap.sm),
            TextFormField(
              controller: _notes,
              minLines: 2,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Notes',
                alignLabelWithHint: true,
              ),
            ),
            const _Heading('When'),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.event_rounded, size: 20),
                    label: FittedBox(
                      child: Text(
                        due == null ? 'Set a date' : Fmt.weekday(due),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: Gap.sm),
                Expanded(
                  flex: 2,
                  child: OutlinedButton(
                    onPressed: due == null ? null : _pickTime,
                    child: Text(_task.hasTime ? Fmt.time(due!) : 'Any time'),
                  ),
                ),
                if (due != null)
                  IconButton(
                    tooltip: 'Remove date',
                    onPressed: () => _set(_task.rescheduled(null)),
                    icon: const Icon(Icons.close_rounded),
                  ),
              ],
            ),
            const SizedBox(height: Gap.md),
            RecurrenceField(
              value: _task.recurrence,
              enabled: due != null,
              onChanged: (rule) => _set(
                _task.copyWith(
                  recurrence: () => rule?.unit == RecurrenceUnit.month
                      ? Recurrence(
                          rule!.unit,
                          every: rule.every,
                          anchorDay: due!.day,
                        )
                      : rule,
                ),
              ),
            ),
            const _Heading('Where'),
            DropdownButtonFormField<String?>(
              initialValue: project?.id,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Project'),
              items: [
                const DropdownMenuItem(child: Text('Inbox')),
                for (final p in projects)
                  DropdownMenuItem(value: p.id, child: Text(p.name)),
              ],
              onChanged: (id) => _set(
                _task.copyWith(projectId: () => id, section: () => null),
              ),
            ),
            if (project != null && project.sections.isNotEmpty) ...[
              const SizedBox(height: Gap.md),
              ChoiceChips<String?>(
                values: [null, ...project.sections],
                selected: project.sections.contains(_task.section)
                    ? _task.section
                    : null,
                labelOf: (s) => s ?? 'General',
                onSelected: (s) => _set(_task.copyWith(section: () => s)),
              ),
            ],
            const _Heading('Priority'),
            ChoiceChips<TaskPriority>(
              values: TaskPriority.values,
              selected: _task.priority,
              labelOf: (p) => p.label,
              onSelected: (p) => _set(_task.copyWith(priority: p)),
            ),
            const _Heading('Estimate'),
            ChoiceChips<int>(
              values: {
                0,
                10,
                15,
                30,
                45,
                60,
                90,
                120,
                180,
                _task.estimate,
              }.toList()..sort(),
              selected: _task.estimate,
              labelOf: (m) => m == 0 ? 'None' : formatMinutes(m),
              onSelected: (m) => _set(_task.copyWith(estimate: m)),
            ),
            if (labels.isNotEmpty) ...[
              const _Heading('Labels'),
              Wrap(
                spacing: Gap.sm,
                runSpacing: Gap.sm,
                children: [
                  for (final label in labels)
                    ToggleChip(
                      label: label.name,
                      selected: _task.labelIds.contains(label.id),
                      onTap: () => _set(
                        _task.copyWith(
                          labelIds: _task.labelIds.contains(label.id)
                              ? [
                                  for (final id in _task.labelIds)
                                    if (id != label.id) id,
                                ]
                              : [..._task.labelIds, label.id],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 10),
    child: Text(label, style: context.text.titleSmall),
  );
}
