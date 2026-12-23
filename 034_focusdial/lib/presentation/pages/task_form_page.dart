import 'package:focusdial/core/core.dart';

import '../../domain/focus.dart';
import '../../domain/insights.dart';
import '../widgets/visuals.dart';

class TaskFormPage extends StatefulWidget {
  const TaskFormPage({super.key, this.task, this.projectId});

  final FocusTask? task;
  final String? projectId;

  @override
  State<TaskFormPage> createState() => _TaskFormPageState();
}

class _TaskFormPageState extends State<TaskFormPage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.task?.title);
  late final _notes = TextEditingController(text: widget.task?.notes);
  late int _estimate = widget.task?.estimate ?? 2;
  late String? _projectId = widget.task?.projectId ?? widget.projectId;

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<FocusTask>>();
    final task = (widget.task ?? FocusTask(id: newId(), title: '', estimate: 1))
        .copyWith(
          title: _title.text.trim(),
          notes: _notes.text.trim(),
          estimate: _estimate,
          projectId: () => _projectId,
        );
    widget.task == null ? cubit.add(task) : cubit.update(task);
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final projects = context.watch<CollectionCubit<Project>>().state.items;
    final ratio = estimateRatio(
      context.watch<CollectionCubit<FocusTask>>().state.items,
      context.watch<CollectionCubit<FocusSession>>().state.items,
    );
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
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            TextFormField(
              controller: _title,
              maxLength: 60,
              validator: Validators.required,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: Gap.sm),
            TextFormField(
              controller: _notes,
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Notes',
                alignLabelWithHint: true,
              ),
            ),
            const FieldLabel('Project'),
            Wrap(
              spacing: Gap.sm,
              runSpacing: Gap.sm,
              children: [
                ToggleChip(
                  label: 'None',
                  selected: _projectId == null,
                  onTap: () => setState(() => _projectId = null),
                ),
                for (final project in projects)
                  ToggleChip(
                    label: project.name,
                    selected: _projectId == project.id,
                    onTap: () => setState(() => _projectId = project.id),
                  ),
              ],
            ),
            const FieldLabel('Estimate'),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '$_estimate ${_estimate == 1 ? 'round' : 'rounds'} of focus',
                    style: context.text.bodyLarge,
                  ),
                ),
                QuantityStepper(
                  value: _estimate,
                  max: 40,
                  onChanged: (v) => setState(() => _estimate = v),
                ),
              ],
            ),
            if (ratio != null && ratio > 1.15)
              Padding(
                padding: const EdgeInsets.only(top: Gap.md),
                child: AppCard(
                  child: Row(
                    children: [
                      const Icon(Icons.tips_and_updates_outlined),
                      const SizedBox(width: Gap.md),
                      Expanded(
                        child: Text(
                          'Your finished tasks took '
                          '${ratio.toStringAsFixed(1)} times the estimate. '
                          'Consider ${(_estimate * ratio).ceil()} rounds.',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
