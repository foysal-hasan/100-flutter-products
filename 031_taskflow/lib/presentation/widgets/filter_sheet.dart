import 'package:taskflow/core/core.dart';

import '../../domain/project.dart';
import '../../domain/task.dart';
import '../../domain/task_filter.dart';
import 'toggle_chip.dart';

class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key, required this.initial});

  final TaskFilter initial;

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late TaskFilter _filter = widget.initial;

  Set<T> _toggle<T>(Set<T> values, T value) => values.contains(value)
      ? ({...values}..remove(value))
      : {...values, value};

  @override
  Widget build(BuildContext context) {
    final projects = context.watch<CollectionCubit<Project>>().state.items;
    final labels = context.watch<CollectionCubit<Label>>().state.items;
    final known = projects.any((p) => p.id == _filter.projectId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Filter and sort', style: context.text.titleLarge),
        const _Heading('Due'),
        ChoiceChips<DueWindow>(
          values: DueWindow.values,
          selected: _filter.window,
          labelOf: (w) => w.label,
          onSelected: (w) =>
              setState(() => _filter = _filter.copyWith(window: w)),
        ),
        const _Heading('Priority'),
        Wrap(
          spacing: Gap.sm,
          runSpacing: Gap.sm,
          children: [
            for (final p in TaskPriority.values)
              ToggleChip(
                label: p.label,
                selected: _filter.priorities.contains(p),
                onTap: () => setState(
                  () => _filter = _filter.copyWith(
                    priorities: _toggle(_filter.priorities, p),
                  ),
                ),
              ),
          ],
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
                  selected: _filter.labelIds.contains(label.id),
                  onTap: () => setState(
                    () => _filter = _filter.copyWith(
                      labelIds: _toggle(_filter.labelIds, label.id),
                    ),
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: Gap.lg),
        DropdownButtonFormField<String?>(
          initialValue: known ? _filter.projectId : null,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Project'),
          items: [
            const DropdownMenuItem(child: Text('Any project')),
            for (final p in projects)
              DropdownMenuItem(value: p.id, child: Text(p.name)),
          ],
          onChanged: (id) => _filter = _filter.copyWith(projectId: () => id),
        ),
        const SizedBox(height: Gap.md),
        DropdownButtonFormField<TaskSort>(
          initialValue: _filter.sort,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Sort by'),
          items: [
            for (final sort in TaskSort.values)
              DropdownMenuItem(value: sort, child: Text(sort.label)),
          ],
          onChanged: (sort) => _filter = _filter.copyWith(sort: sort),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Include completed'),
          value: _filter.includeDone,
          onChanged: (v) =>
              setState(() => _filter = _filter.copyWith(includeDone: v)),
        ),
        const SizedBox(height: Gap.sm),
        FilledButton(
          onPressed: () => context.pop(_filter),
          child: const Text('Show tasks'),
        ),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Gap.lg, bottom: Gap.sm),
    child: Text(label, style: context.text.titleSmall),
  );
}
