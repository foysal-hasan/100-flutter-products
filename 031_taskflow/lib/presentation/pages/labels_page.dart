import 'package:taskflow/core/core.dart';

import '../../domain/task.dart';
import '../../domain/task_filter.dart';
import '../widgets/color_picker.dart';
import '../widgets/task_actions.dart';
import 'search_page.dart';

class LabelsPage extends StatelessWidget {
  const LabelsPage({super.key});

  /// Removes the label and detaches it from its tasks; undo restores both.
  Future<void> _delete(BuildContext context, Label label) async {
    final labels = context.read<CollectionCubit<Label>>();
    final tasks = context.read<CollectionCubit<Task>>();
    final affected = tasks.items
        .where((t) => t.labelIds.contains(label.id))
        .toList();
    context.undoToast('Deleted @${label.name}', () async {
      await labels.add(label);
      for (final task in affected) {
        await tasks.update(task);
      }
    });
    for (final task in affected) {
      await tasks.update(
        task.copyWith(
          labelIds: task.labelIds.where((id) => id != label.id).toList(),
        ),
      );
    }
    await labels.remove(label.id);
  }

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<CollectionCubit<Task>>().state.items;
    return Scaffold(
      appBar: AppBar(title: const Text('Labels')),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_label',
        tooltip: 'New label',
        onPressed: () => context.sheet<void>((_) => const LabelForm()),
        child: const Icon(Icons.add_rounded),
      ),
      body: CollectionView<Label>(
        empty: const EmptyState(
          icon: Icons.sell_outlined,
          title: 'No labels yet',
          message: 'Labels group tasks across projects, such as calls.',
        ),
        builder: (context, labels) => ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          itemCount: labels.length,
          separatorBuilder: (_, _) => const SizedBox(height: Gap.sm),
          itemBuilder: (context, i) {
            final label = labels[i];
            final open = tasks
                .where((t) => !t.isDone && t.labelIds.contains(label.id))
                .length;
            return AppCard(
              padding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
              onTap: () => context.push<void>(
                SearchPage(filter: TaskFilter(labelIds: {label.id})),
              ),
              child: Row(
                children: [
                  Icon(Icons.sell_rounded, color: Color(label.color)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleMedium,
                        ),
                        Text(
                          open == 0
                              ? 'No open tasks'
                              : '$open open ${open == 1 ? 'task' : 'tasks'}',
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit ${label.name}',
                    onPressed: () =>
                        context.sheet<void>((_) => LabelForm(label: label)),
                    icon: const Icon(Icons.edit_outlined, size: 20),
                  ),
                  IconButton(
                    tooltip: 'Delete ${label.name}',
                    onPressed: () => _delete(context, label),
                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class LabelForm extends StatefulWidget {
  const LabelForm({super.key, this.label});

  final Label? label;

  @override
  State<LabelForm> createState() => _LabelFormState();
}

class _LabelFormState extends State<LabelForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.label?.name);
  late int _color = widget.label?.color ?? ColorPicker.colors.first;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final name = value?.trim().toLowerCase() ?? '';
    if (name.isEmpty) return 'Required';
    final taken = context.read<CollectionCubit<Label>>().items.any(
      (l) => l.id != widget.label?.id && l.name.toLowerCase() == name,
    );
    return taken ? 'You already have this label' : null;
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Label>>();
    final label = Label(
      id: widget.label?.id ?? newId(),
      name: _name.text.trim(),
      color: _color,
    );
    widget.label == null ? cubit.add(label) : cubit.update(label);
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.label == null ? 'New label' : 'Edit label',
          style: context.text.titleLarge,
        ),
        const SizedBox(height: Gap.lg),
        TextFormField(
          controller: _name,
          maxLength: 24,
          validator: _validate,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        const SizedBox(height: Gap.sm),
        ColorPicker(
          value: _color,
          onChanged: (color) => setState(() => _color = color),
        ),
        const SizedBox(height: Gap.xl),
        FilledButton(onPressed: _save, child: const Text('Save label')),
      ],
    ),
  );
}
