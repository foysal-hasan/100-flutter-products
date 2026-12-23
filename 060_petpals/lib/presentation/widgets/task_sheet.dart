import 'package:petpals/core/core.dart';

import '../../domain/care.dart';
import '../pet_actions.dart';

/// Plans a reminder for a pet, or changes [editing].
Future<void> showTaskSheet(
  BuildContext context, {
  required String petId,
  CareTask? editing,
}) async {
  final cubit = context.read<CollectionCubit<CareTask>>();
  final result = await context.sheet<Object>(
    (_) => _TaskForm(petId: petId, editing: editing),
  );
  if (!context.mounted) return;
  switch (result) {
    case final CareTask task:
      editing == null ? cubit.add(task) : cubit.update(task);
    case final int days:
      context.postponeTask(editing!, days);
    case false:
      context.deleteTask(editing!);
  }
}

/// Pops with a [CareTask] to save, days to postpone, or false to delete.
class _TaskForm extends StatefulWidget {
  const _TaskForm({required this.petId, required this.editing});

  final String petId;
  final CareTask? editing;

  @override
  State<_TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<_TaskForm> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.editing?.title);
  late CareType _type = widget.editing?.type ?? CareType.medicine;
  late DateTime _due = widget.editing?.due ?? _tomorrow();
  late int _every = widget.editing?.everyDays ?? 0;

  static DateTime _tomorrow() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 1, 9);
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now().dateOnly;
    final picked = await showDatePicker(
      context: context,
      initialDate: _due.isBefore(now) ? now : _due,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null && mounted) setState(() => _due = picked);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.pop<Object>(
      CareTask(
        id: widget.editing?.id ?? newId(),
        petId: widget.petId,
        type: _type,
        title: _title.text.trim(),
        due: _due,
        everyDays: _every,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.editing != null;
    final intervals = {0, 7, 14, 30, 90, 365, _every}.toList()..sort();
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isEditing ? 'Edit reminder' : 'New reminder',
                  style: context.text.headlineSmall,
                ),
              ),
              if (isEditing)
                IconButton(
                  tooltip: 'Delete reminder',
                  onPressed: () => context.pop<Object>(false),
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          ChoiceChips<CareType>(
            values: CareType.values,
            selected: _type,
            labelOf: (t) => t.label,
            onSelected: (t) => setState(() => _type = t),
          ),
          const SizedBox(height: Gap.lg),
          TextFormField(
            controller: _title,
            maxLength: 50,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'What needs doing?'),
            validator: Validators.required,
          ),
          const SizedBox(height: Gap.sm),
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.event_rounded),
            label: Text(Fmt.weekday(_due)),
          ),
          if (isEditing)
            Row(
              children: [
                const Expanded(child: Text('Not now?')),
                TextButton(
                  onPressed: () => context.pop<Object>(1),
                  child: const Text('Tomorrow'),
                ),
                TextButton(
                  onPressed: () => context.pop<Object>(7),
                  child: const Text('In a week'),
                ),
              ],
            ),
          const SizedBox(height: Gap.lg),
          Text('Repeat', style: context.text.labelLarge),
          const SizedBox(height: Gap.sm),
          ChoiceChips<int>(
            values: intervals,
            selected: _every,
            labelOf: (d) => switch (d) {
              0 => 'Never',
              7 => 'Weekly',
              365 => 'Yearly',
              _ => 'Every $d days',
            },
            onSelected: (d) => setState(() => _every = d),
          ),
          const SizedBox(height: Gap.xl),
          FilledButton(onPressed: _save, child: const Text('Save reminder')),
        ],
      ),
    );
  }
}
