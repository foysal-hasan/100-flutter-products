import 'package:packlight/core/core.dart';

import '../../domain/trip.dart';
import '../pack_context.dart';

/// Things to do at home, by the day they are due.
class TasksPage extends StatelessWidget {
  const TasksPage({super.key, required this.tripId});

  final String tripId;

  Future<void> _edit(BuildContext context, [PrepTask? task]) async {
    final result = await context.sheet<PrepTask>((_) => _TaskSheet(task: task));
    if (result != null && context.mounted) {
      await context.updateTrip(tripId, (t) => t.withTask(result));
    }
  }

  Future<void> _remove(BuildContext context, PrepTask task) async {
    final cubit = context.read<TripCubit>();
    context.undoable('${task.title} removed', () async {
      final trip = cubit.byId(tripId);
      if (trip != null) await cubit.update(trip.withTask(task));
    });
    await context.updateTrip(
      tripId,
      (t) => t.copyWith(tasks: t.tasks.where((k) => k.id != task.id).toList()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trip = context.watchTrip(tripId);
    if (trip == null) return const Scaffold();
    final wait = trip.daysUntil(DateTime.now());
    final done = trip.tasks.where((t) => t.isDone).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Before you go')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'addTask',
        onPressed: () => _edit(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add task'),
      ),
      body: trip.tasks.isEmpty
          ? const EmptyState(
              icon: Icons.checklist_rounded,
              title: 'Nothing to do',
              message: 'Plants, mail, fridge: add it and we remind you.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
              children: [
                Text(
                  '$done of ${trip.tasks.length} done',
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: done / trip.tasks.length,
                  minHeight: 9,
                  borderRadius: BorderRadius.circular(3),
                ),
                const SizedBox(height: 18),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (final (i, task) in trip.tasks.indexed) ...[
                        if (i > 0) const Divider(indent: 56),
                        _TaskTile(
                          task: task,
                          due: DateTime(
                            trip.departs.year,
                            trip.departs.month,
                            trip.departs.day - task.daysBefore,
                          ),
                          isLate: !task.isDone && wait < task.daysBefore,
                          onToggle: () => context.updateTrip(
                            tripId,
                            (t) => t.withTask(task.toggled()),
                          ),
                          onEdit: () => _edit(context, task),
                          onRemove: () => _remove(context, task),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({
    required this.task,
    required this.due,
    required this.isLate,
    required this.onToggle,
    required this.onEdit,
    required this.onRemove,
  });

  final PrepTask task;
  final DateTime due;
  final bool isLate;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.only(left: 4, right: 4),
    leading: Checkbox(value: task.isDone, onChanged: (_) => onToggle()),
    title: Text(
      task.title,
      style: context.text.bodyLarge?.copyWith(
        decoration: task.isDone ? TextDecoration.lineThrough : null,
      ),
    ),
    subtitle: Text(
      isLate ? 'Was due ${Fmt.weekday(due)}' : 'By ${Fmt.weekday(due)}',
      style: context.text.bodySmall?.copyWith(
        color: isLate ? context.colors.error : context.colors.onSurfaceVariant,
      ),
    ),
    trailing: IconButton(
      tooltip: 'Remove ${task.title}',
      onPressed: onRemove,
      icon: const Icon(Icons.close_rounded, size: 18),
    ),
    onTap: onEdit,
  );
}

class _TaskSheet extends StatefulWidget {
  const _TaskSheet({this.task});

  final PrepTask? task;

  @override
  State<_TaskSheet> createState() => _TaskSheetState();
}

class _TaskSheetState extends State<_TaskSheet> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.task?.title);
  late int _daysBefore = widget.task?.daysBefore ?? 1;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.pop(
      PrepTask(
        id: widget.task?.id ?? newId(),
        title: _title.text.trim(),
        daysBefore: _daysBefore,
        isDone: widget.task?.isDone ?? false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(
          widget.task == null ? 'New task' : 'Edit task',
          style: context.text.titleLarge,
        ),
        TextFormField(
          controller: _title,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          validator: Validators.required,
          decoration: const InputDecoration(labelText: 'What needs doing?'),
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                _daysBefore == 0
                    ? 'On the day you leave'
                    : '${plural(_daysBefore, 'day')} before',
                style: context.text.titleSmall,
              ),
            ),
            QuantityStepper(
              value: _daysBefore,
              min: 0,
              max: 60,
              onChanged: (v) => setState(() => _daysBefore = v),
            ),
          ],
        ),
        FilledButton(onPressed: _save, child: const Text('Save task')),
      ],
    ),
  );
}
