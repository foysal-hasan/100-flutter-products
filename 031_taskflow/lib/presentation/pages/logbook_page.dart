import 'package:taskflow/core/core.dart';

import '../../domain/insights.dart';
import '../../domain/project.dart';
import '../../domain/task.dart';
import '../widgets/task_row.dart';

/// Everything that was finished, grouped by day.
class LogbookPage extends StatefulWidget {
  const LogbookPage({super.key});

  @override
  State<LogbookPage> createState() => _LogbookPageState();
}

class _LogbookPageState extends State<LogbookPage> {
  String? _projectId;

  String _heading(DateTime day) {
    final now = DateTime.now();
    if (day.isSameDay(now)) return 'Today';
    if (day.isSameDay(DateTime(now.year, now.month, now.day - 1))) {
      return 'Yesterday';
    }
    return Fmt.pattern('EEEE, d MMM', day);
  }

  @override
  Widget build(BuildContext context) {
    final projects = context.watch<CollectionCubit<Project>>();
    return Scaffold(
      appBar: AppBar(title: const Text('Logbook')),
      body: CollectionView<Task>(
        builder: (context, tasks) {
          final done = tasks.where((t) => t.isDone);
          final days = logbook(
            done.where((t) => _projectId == null || t.projectId == _projectId),
          );
          final used = {for (final t in done) ?t.projectId};
          return Column(
            children: [
              if (used.isNotEmpty)
                Align(
                  alignment: Alignment.centerLeft,
                  child: ChoiceChips<String?>(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                    values: [null, ...used],
                    selected: _projectId,
                    labelOf: (id) => id == null
                        ? 'All projects'
                        : projects.byId(id)?.name ?? 'Deleted project',
                    onSelected: (id) => setState(() => _projectId = id),
                  ),
                ),
              Expanded(
                child: days.isEmpty
                    ? EmptyState(
                        icon: Icons.history_rounded,
                        title: 'Nothing finished yet',
                        message: 'Completed tasks are kept here by day.',
                        actionLabel: _projectId == null ? null : 'Show all',
                        onAction: () => setState(() => _projectId = null),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        itemCount: days.length,
                        itemBuilder: (context, i) {
                          final (day, entries) = days[i];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SectionHeader(
                                '${_heading(day)} (${entries.length})',
                              ),
                              for (final task in entries)
                                TaskRow(key: ValueKey(task.id), task: task),
                            ],
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
