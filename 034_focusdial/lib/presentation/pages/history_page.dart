import 'package:flutter/services.dart';
import 'package:focusdial/core/core.dart';

import '../../domain/focus.dart';
import '../../domain/insights.dart';
import '../widgets/session_tile.dart';
import '../widgets/visuals.dart';
import 'session_page.dart';

/// All sessions by day, filtered by project.
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  String? _projectId;

  Future<void> _export() async {
    final sessions = context.read<CollectionCubit<FocusSession>>().items;
    await Clipboard.setData(
      ClipboardData(
        text: sessionsCsv(
          sessions,
          context.read<CollectionCubit<FocusTask>>().byId,
          context.read<CollectionCubit<Project>>().byId,
        ),
      ),
    );
    if (mounted) context.toast('${sessions.length} sessions copied as CSV');
  }

  @override
  Widget build(BuildContext context) {
    final projects = context.watch<CollectionCubit<Project>>().state.items;
    final tasks = context.watch<CollectionCubit<FocusTask>>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          IconButton(
            tooltip: 'Copy as CSV',
            onPressed: _export,
            icon: const Icon(Icons.file_copy_outlined),
          ),
          IconButton(
            tooltip: 'Add session',
            onPressed: () => context.push<void>(const SessionPage()),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ChoiceChips<String?>(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            values: [null, for (final p in projects) p.id],
            selected: _projectId,
            labelOf: (id) => id == null
                ? 'All'
                : projects.firstWhere((p) => p.id == id).name,
            onSelected: (id) => setState(() => _projectId = id),
          ),
          Expanded(
            child: CollectionView<FocusSession>(
              builder: (context, all) {
                final sessions =
                    all
                        .where(
                          (s) =>
                              _projectId == null ||
                              tasks.byId(s.taskId ?? '')?.projectId ==
                                  _projectId,
                        )
                        .toList()
                      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
                if (sessions.isEmpty) {
                  return EmptyState(
                    icon: Icons.hourglass_empty_rounded,
                    title: 'No sessions',
                    message: 'Finish a focus round to see it here.',
                    actionLabel: _projectId == null ? null : 'Show all',
                    onAction: () => setState(() => _projectId = null),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  itemCount: sessions.length,
                  itemBuilder: (context, i) {
                    final session = sessions[i];
                    final newDay =
                        i == 0 ||
                        !session.startedAt.isSameDay(sessions[i - 1].startedAt);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (newDay)
                          Padding(
                            padding: EdgeInsets.only(
                              top: i == 0 ? 8 : 20,
                              bottom: 4,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    Fmt.weekday(session.startedAt),
                                    style: context.text.titleMedium,
                                  ),
                                ),
                                Text(
                                  formatMinutes(
                                    minutesOn(sessions, session.startedAt),
                                  ),
                                  style: context.text.labelLarge?.copyWith(
                                    color: context.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        SessionTile(session: session, showDay: false),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
