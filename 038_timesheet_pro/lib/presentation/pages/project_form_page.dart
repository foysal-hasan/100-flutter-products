import 'package:timesheet_pro/core/core.dart';

import '../../domain/project.dart';
import '../work_context.dart';

const _palette = [
  0xFF0F766E,
  0xFFEA580C,
  0xFF7C3AED,
  0xFF2563EB,
  0xFFDB2777,
  0xFFCA8A04,
  0xFF64748B,
];

class ProjectFormPage extends StatefulWidget {
  const ProjectFormPage({super.key, this.project, this.clientId});

  final Project? project;
  final String? clientId;

  @override
  State<ProjectFormPage> createState() => _ProjectFormPageState();
}

class _ProjectFormPageState extends State<ProjectFormPage> {
  final _form = GlobalKey<FormState>();
  final _task = TextEditingController();
  late final _name = TextEditingController(text: widget.project?.name);
  late final _rate = TextEditingController(
    text: widget.project == null
        ? ''
        : (widget.project!.rateCents / 100).toStringAsFixed(2),
  );
  late final _budget = TextEditingController(
    text: widget.project?.budgetHours?.toString(),
  );
  late String? _clientId = widget.project?.clientId ?? widget.clientId;
  late int _color = widget.project?.color ?? _palette.first;
  late final List<String> _tasks = [...?widget.project?.tasks];

  @override
  void dispose() {
    for (final c in [_task, _name, _rate, _budget]) {
      c.dispose();
    }
    super.dispose();
  }

  void _addTask() {
    final task = _task.text.trim();
    if (task.isEmpty) return;
    _task.clear();
    if (!_tasks.contains(task)) setState(() => _tasks.add(task));
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    _addTask();
    final cubit = context.read<CollectionCubit<Project>>();
    final project = Project(
      id: widget.project?.id ?? newId(),
      name: _name.text.trim(),
      clientId: _clientId!,
      rateCents: (double.parse(_rate.text.trim()) * 100).round(),
      color: _color,
      tasks: _tasks,
      budgetHours: int.tryParse(_budget.text.trim()),
      archived: widget.project?.archived ?? false,
    );
    widget.project == null ? cubit.add(project) : cubit.update(project);
    context.pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.project == null ? 'New project' : 'Edit project'),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.all(16),
      child: FilledButton(onPressed: _save, child: const Text('Save project')),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          TextFormField(
            key: const ValueKey('project_name'),
            controller: _name,
            validator: Validators.required,
            decoration: const InputDecoration(labelText: 'Project name'),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _clientId,
            decoration: const InputDecoration(labelText: 'Client'),
            validator: (v) => v == null ? 'Choose a client' : null,
            items: [
              for (final c in context.all<Client>())
                DropdownMenuItem(value: c.id, child: Text(c.name)),
            ],
            onChanged: (v) => setState(() => _clientId = v),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Expanded(
                child: TextFormField(
                  key: const ValueKey('project_rate'),
                  controller: _rate,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: Validators.number(min: 0, max: 10000),
                  decoration: InputDecoration(
                    labelText: 'Hourly rate',
                    helperText: '0 is not billable',
                    prefixText: context.prefs.currency,
                  ),
                ),
              ),
              Expanded(
                child: TextFormField(
                  controller: _budget,
                  keyboardType: TextInputType.number,
                  validator: (v) =>
                      (v ?? '').trim().isEmpty || (int.tryParse(v!) ?? 0) > 0
                      ? null
                      : 'Whole hours',
                  decoration: const InputDecoration(
                    labelText: 'Budget (hours)',
                    helperText: 'Optional',
                  ),
                ),
              ),
            ],
          ),
          const SectionHeader('Colour'),
          Wrap(
            children: [
              for (final (i, c) in _palette.indexed)
                IconButton(
                  tooltip: 'Colour ${i + 1}',
                  onPressed: () => setState(() => _color = c),
                  icon: Icon(
                    c == _color ? Icons.check_circle_rounded : Icons.circle,
                    size: 32,
                    color: Color(c),
                  ),
                ),
            ],
          ),
          const SectionHeader('Tasks'),
          TextField(
            controller: _task,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _addTask(),
            decoration: InputDecoration(
              hintText: 'Design, meetings, testing',
              suffixIcon: IconButton(
                tooltip: 'Add task',
                onPressed: _addTask,
                icon: const Icon(Icons.add_rounded),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in _tasks)
                InputChip(
                  label: Text(t),
                  onDeleted: () => setState(() => _tasks.remove(t)),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}
