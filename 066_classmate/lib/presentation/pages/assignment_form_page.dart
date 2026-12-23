import 'package:classmate/core/core.dart';

import '../../domain/assignment.dart';
import '../planner_context.dart';
import '../widgets/labeled_value.dart';

class AssignmentFormPage extends StatefulWidget {
  const AssignmentFormPage({super.key, this.assignment, this.courseId});

  final Assignment? assignment;
  final String? courseId;

  @override
  State<AssignmentFormPage> createState() => _AssignmentFormPageState();
}

class _AssignmentFormPageState extends State<AssignmentFormPage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.assignment?.title);
  late final _notes = TextEditingController(text: widget.assignment?.notes);
  late String? _courseId = widget.assignment?.courseId ?? widget.courseId;
  late DateTime _due =
      widget.assignment?.due ?? DateTime.now().add(const Duration(days: 1));
  late Priority _priority = widget.assignment?.priority ?? Priority.medium;
  late int _repeat = widget.assignment?.repeatWeeks ?? 0;

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _due,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null && mounted) setState(() => _due = picked);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final existing = widget.assignment;
    final item = Assignment(
      id: existing?.id ?? newId(),
      title: _title.text.trim(),
      courseId: _courseId!,
      due: _due,
      notes: _notes.text.trim(),
      priority: _priority,
      isDone: existing?.isDone ?? false,
      steps: existing?.steps ?? const [],
      repeatWeeks: _repeat,
    );
    final cubit = context.read<CollectionCubit<Assignment>>();
    existing == null ? cubit.add(item) : cubit.update(item);
    context
      ..pop<void>()
      ..toast(existing == null ? 'Task added' : 'Task updated');
  }

  @override
  Widget build(BuildContext context) {
    final courses = context.watchPlanner().courses;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.assignment == null ? 'New task' : 'Edit task'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Title'),
              validator: Validators.required,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: courses.any((c) => c.id == _courseId)
                  ? _courseId
                  : null,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Course'),
              items: [
                for (final c in courses)
                  DropdownMenuItem(value: c.id, child: Text(c.name)),
              ],
              onChanged: (v) => _courseId = v,
              validator: (v) => v == null ? 'Choose a course' : null,
            ),
            const SizedBox(height: 14),
            PickerField(
              label: 'Due date',
              value: Fmt.pattern('EEEE, d MMMM y', _due),
              icon: Icons.event_rounded,
              onTap: _pickDate,
            ),
            const FieldLabel('Priority'),
            SegmentedButton<Priority>(
              showSelectedIcon: false,
              segments: [
                for (final p in Priority.values)
                  ButtonSegment(value: p, label: Text(p.label)),
              ],
              selected: {_priority},
              onSelectionChanged: (s) => setState(() => _priority = s.first),
            ),
            const FieldLabel('Repeat'),
            ChoiceChips<int>(
              values: const [0, 1, 2, 4],
              selected: _repeat,
              labelOf: (w) => switch (w) {
                0 => 'Never',
                1 => 'Weekly',
                _ => 'Every $w weeks',
              },
              onSelected: (w) => setState(() => _repeat = w),
            ),
            const FieldLabel('Notes'),
            TextFormField(
              controller: _notes,
              minLines: 4,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Instructions, page numbers, links',
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: const Text('Save task')),
          ],
        ),
      ),
    );
  }
}
