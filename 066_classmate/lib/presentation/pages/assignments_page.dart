import 'package:classmate/core/core.dart';

import '../../domain/assignment.dart';
import '../planner_context.dart';
import '../widgets/assignment_tile.dart';
import 'assignment_form_page.dart';

class AssignmentsPage extends StatefulWidget {
  const AssignmentsPage({super.key});

  @override
  State<AssignmentsPage> createState() => _AssignmentsPageState();
}

class _AssignmentsPageState extends State<AssignmentsPage> {
  final _search = TextEditingController();
  TaskFilter _filter = TaskFilter.open;
  TaskSort _sort = TaskSort.due;
  String? _courseId;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _search.clear();
    _filter = TaskFilter.open;
    _courseId = null;
  });

  @override
  Widget build(BuildContext context) {
    final planner = context.watchPlanner();
    final now = planner.now;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        actions: [
          PopupMenuButton<TaskSort>(
            tooltip: 'Sort',
            icon: const Icon(Icons.sort_rounded),
            initialValue: _sort,
            onSelected: (s) => setState(() => _sort = s),
            itemBuilder: (_) => [
              for (final s in TaskSort.values)
                PopupMenuItem(
                  value: s,
                  child: Text('Sort by ${s.label.toLowerCase()}'),
                ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_assignment',
        onPressed: () => context.push<void>(const AssignmentFormPage()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Task'),
      ),
      body: CollectionView<Assignment>(
        empty: EmptyState(
          icon: Icons.checklist_rounded,
          title: 'No tasks yet',
          message: 'Add homework, readings and projects as you get them.',
          actionLabel: 'Add task',
          onAction: () => context.push<void>(const AssignmentFormPage()),
        ),
        builder: (context, all) {
          final query = _search.text.trim().toLowerCase();
          final shown =
              all
                  .where(
                    (a) =>
                        _filter.matches(a, now) &&
                        (_courseId == null || a.courseId == _courseId) &&
                        (query.isEmpty ||
                            a.title.toLowerCase().contains(query) ||
                            a.notes.toLowerCase().contains(query)),
                  )
                  .toList()
                ..sort(_sort.compare);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            children: [
              SearchField(
                controller: _search,
                hint: 'Search titles and notes',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              ChoiceChips<TaskFilter>(
                values: TaskFilter.values,
                selected: _filter,
                labelOf: (f) =>
                    '${f.label} ${all.where((a) => f.matches(a, now)).length}',
                onSelected: (f) => setState(() => _filter = f),
              ),
              const SizedBox(height: 8),
              ChoiceChips<String?>(
                values: [null, for (final c in planner.courses) c.id],
                selected: _courseId,
                labelOf: (id) => id == null
                    ? 'All courses'
                    : planner.course(id)?.code ?? 'Course',
                onSelected: (id) => setState(() => _courseId = id),
              ),
              const SizedBox(height: 16),
              if (shown.isEmpty)
                EmptyState(
                  icon: Icons.task_alt_rounded,
                  title: 'Nothing here',
                  message: 'No task matches these filters.',
                  actionLabel: 'Clear filters',
                  onAction: _clear,
                ),
              for (final a in shown)
                AssignmentTile(
                  key: ValueKey(a.id),
                  assignment: a,
                  course: planner.course(a.courseId),
                ),
            ],
          );
        },
      ),
    );
  }
}
