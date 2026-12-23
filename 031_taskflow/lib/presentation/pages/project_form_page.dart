import 'package:taskflow/core/core.dart';

import '../../domain/project.dart';
import '../../domain/task.dart';
import '../widgets/color_picker.dart';
import '../widgets/name_dialog.dart';

class ProjectFormPage extends StatefulWidget {
  const ProjectFormPage({super.key, this.project});

  final Project? project;

  @override
  State<ProjectFormPage> createState() => _ProjectFormPageState();
}

class _ProjectFormPageState extends State<ProjectFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.project?.name);
  late final _goal = TextEditingController(text: widget.project?.goal);
  late int _color = widget.project?.color ?? ColorPicker.colors.first;
  late DateTime? _deadline = widget.project?.deadline;
  late final List<String> _sections = [...?widget.project?.sections];

  /// Old section name to new one, applied to the tasks on save.
  final Map<String, String> _renamed = {};

  @override
  void dispose() {
    _name.dispose();
    _goal.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final current = _deadline ?? now;
    final first = DateTime(now.year - 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isBefore(first) ? now : current,
      firstDate: first,
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null && mounted) setState(() => _deadline = picked);
  }

  Future<void> _editSection([int? index]) async {
    final old = index == null ? null : _sections[index];
    final name = await askName(
      context,
      title: old == null ? 'New section' : 'Rename section',
      label: 'Section name',
      initial: old,
    );
    if (name == null || name == old || !mounted) return;
    if (_sections.contains(name)) {
      return context.toast('There is already a section called $name');
    }
    setState(() {
      if (index == null) {
        _sections.add(name);
        return;
      }
      _sections[index] = name;
      // A section renamed twice still maps from its stored name.
      final stored = _renamed.entries
          .where((entry) => entry.value == old)
          .firstOrNull
          ?.key;
      _renamed[stored ?? old!] = name;
    });
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final projects = context.read<CollectionCubit<Project>>();
    final tasks = context.read<CollectionCubit<Task>>();
    final project =
        (widget.project ?? Project(id: newId(), name: '', color: _color))
            .copyWith(
              name: _name.text.trim(),
              goal: _goal.text.trim(),
              color: _color,
              sections: _sections,
              deadline: () => _deadline,
            );
    context.pop<void>();
    if (widget.project == null) {
      await projects.add(project);
      return;
    }
    await projects.update(project);
    for (final task in tasks.items.where((t) => t.projectId == project.id)) {
      final section = _renamed[task.section];
      if (section != null) {
        await tasks.update(task.copyWith(section: () => section));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.project == null ? 'New project' : 'Edit project'),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.all(Gap.lg),
      child: FilledButton(onPressed: _save, child: const Text('Save project')),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          TextFormField(
            controller: _name,
            maxLength: 40,
            textCapitalization: TextCapitalization.sentences,
            validator: Validators.required,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: Gap.sm),
          TextFormField(
            controller: _goal,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'What does done look like?',
              alignLabelWithHint: true,
            ),
          ),
          const SectionHeader('Colour'),
          ColorPicker(
            value: _color,
            onChanged: (color) => setState(() => _color = color),
          ),
          const SectionHeader('Deadline'),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickDeadline,
                  icon: const Icon(Icons.outlined_flag_rounded),
                  label: Text(
                    _deadline == null ? 'Set a deadline' : Fmt.date(_deadline!),
                  ),
                ),
              ),
              if (_deadline != null)
                IconButton(
                  tooltip: 'Remove deadline',
                  onPressed: () => setState(() => _deadline = null),
                  icon: const Icon(Icons.close_rounded),
                ),
            ],
          ),
          SectionHeader(
            'Sections',
            actionLabel: 'Add',
            onAction: () => _editSection(),
          ),
          if (_sections.isEmpty)
            Text(
              'Sections split a project into stages, such as Design and Build.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            )
          else
            AppCard(
              padding: EdgeInsets.zero,
              child: ReorderableListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                onReorderItem: (from, to) => setState(
                  () => _sections.insert(to, _sections.removeAt(from)),
                ),
                children: [
                  for (final (i, section) in _sections.indexed)
                    ListTile(
                      key: ValueKey(section),
                      leading: ReorderableDragStartListener(
                        index: i,
                        child: const Icon(Icons.drag_indicator_rounded),
                      ),
                      title: Text(section),
                      onTap: () => _editSection(i),
                      trailing: IconButton(
                        tooltip: 'Remove $section',
                        onPressed: () => setState(() => _sections.removeAt(i)),
                        icon: const Icon(Icons.close_rounded, size: 20),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}
