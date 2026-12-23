import 'package:taskflow/core/core.dart';

import '../../domain/project.dart';
import '../../domain/task.dart';
import '../../domain/task_filter.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/name_dialog.dart';
import '../widgets/task_row.dart';

/// Search over every task, optionally opened with a saved [filter].
class SearchPage extends StatefulWidget {
  const SearchPage({super.key, this.filter = const TaskFilter()});

  final TaskFilter filter;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late TaskFilter _filter = widget.filter;
  late final _query = TextEditingController(text: _filter.query);

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _openFilters() async {
    final next = await context.sheet<TaskFilter>(
      (_) => FilterSheet(initial: _filter),
    );
    if (next != null && mounted) setState(() => _filter = next);
  }

  void _clear() {
    _query.clear();
    setState(
      () => _filter = TaskFilter(
        id: _filter.id,
        name: _filter.name,
        sort: _filter.sort,
      ),
    );
  }

  Future<void> _save() async {
    final cubit = context.read<CollectionCubit<TaskFilter>>();
    if (_filter.id.isNotEmpty) {
      await cubit.update(_filter);
      if (mounted) context.toast('Filter updated');
      return;
    }
    final name = await askName(context, title: 'Save filter', label: 'Name');
    if (name == null || !mounted) return;
    final saved = _filter.copyWith(id: newId(), name: name);
    setState(() => _filter = saved);
    await cubit.add(saved);
    if (mounted) context.toast('Saved under Browse');
  }

  Future<void> _delete() async {
    final confirmed = await context.confirm(
      title: 'Delete "${_filter.name}"?',
      message: 'The tasks it shows are kept.',
      action: 'Delete',
    );
    if (!confirmed || !mounted) return;
    context.read<CollectionCubit<TaskFilter>>().remove(_filter.id);
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final project = _filter.projectId == null
        ? null
        : context.watch<CollectionCubit<Project>>().byId(_filter.projectId!);
    final labels = context.watch<CollectionCubit<Label>>();
    final hasCriteria = _filter.criteria > 0 || _filter.query.isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        title: Text(_filter.name.isEmpty ? 'Search' : _filter.name),
        actions: [
          if (hasCriteria)
            IconButton(
              tooltip: _filter.id.isEmpty ? 'Save filter' : 'Update filter',
              onPressed: _filter == widget.filter && _filter.id.isNotEmpty
                  ? null
                  : _save,
              icon: const Icon(Icons.bookmark_add_outlined),
            ),
          if (_filter.id.isNotEmpty)
            IconButton(
              tooltip: 'Delete filter',
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: SearchField(
                    controller: _query,
                    hint: 'Titles, notes and comments',
                    onChanged: (text) =>
                        setState(() => _filter = _filter.copyWith(query: text)),
                  ),
                ),
                const SizedBox(width: Gap.sm),
                IconButton.filledTonal(
                  tooltip: 'Filters',
                  onPressed: _openFilters,
                  icon: Badge.count(
                    count: _filter.criteria,
                    isLabelVisible: _filter.criteria > 0,
                    child: const Icon(Icons.tune_rounded),
                  ),
                ),
              ],
            ),
          ),
          if (_filter.criteria > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  if (_filter.window != DueWindow.any)
                    Pill(_filter.window.label, icon: Icons.event_rounded),
                  for (final p in _filter.priorities)
                    Pill(p.label, icon: Icons.flag_rounded, color: p.color),
                  if (project != null)
                    Pill(project.name, color: Color(project.color)),
                  for (final id in _filter.labelIds)
                    if (labels.byId(id) case final label?)
                      Pill('@${label.name}', color: Color(label.color)),
                  if (_filter.includeDone)
                    const Pill('With completed', icon: Icons.check_rounded),
                ],
              ),
            ),
          Expanded(
            child: CollectionView<Task>(
              builder: (context, tasks) {
                final found = _filter.apply(tasks, DateTime.now());
                if (found.isEmpty) {
                  return EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No tasks match',
                    message: 'Try fewer words or include completed tasks.',
                    actionLabel: hasCriteria ? 'Clear filters' : null,
                    onAction: _clear,
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: found.length + 1,
                  itemBuilder: (context, i) => i == 0
                      ? Padding(
                          padding: const EdgeInsets.only(bottom: Gap.sm),
                          child: Text(
                            '${found.length} ${found.length == 1 ? 'task' : 'tasks'}, sorted by ${_filter.sort.label.toLowerCase()}',
                            style: context.text.bodySmall?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        )
                      : TaskRow(
                          key: ValueKey(found[i - 1].id),
                          task: found[i - 1],
                          showDate: true,
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
