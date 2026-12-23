import 'package:timesheet_pro/core/core.dart';

import '../../domain/project.dart';
import '../../domain/time_entry.dart';
import '../cubits/prefs_cubit.dart';
import '../pages/entry_editor_page.dart';
import '../work_context.dart';
import 'entry_tile.dart';

/// Entries of one project on one day, with quick ways to add time.
Future<void> showDaySheet(
  BuildContext context, {
  required DateTime day,
  required String projectId,
  required bool locked,
}) => context.sheet<void>(
  (_) => _DaySheet(day: day, projectId: projectId, locked: locked),
);

class _DaySheet extends StatelessWidget {
  const _DaySheet({
    required this.day,
    required this.projectId,
    required this.locked,
  });

  final DateTime day;
  final String projectId;
  final bool locked;

  void _add(BuildContext context, int minutes) {
    final cubit = context.read<CollectionCubit<TimeEntry>>();
    cubit.add(
      TimeEntry(
        id: newId(),
        projectId: projectId,
        start: nextFreeStart(
          day,
          cubit.items,
          workStart: context.read<PrefsCubit>().state.workStart,
        ),
        duration: Duration(minutes: minutes),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final project = context.find<Project>(projectId);
    final entries = entriesOn(
      day,
      context.all<TimeEntry>(),
    ).where((e) => e.projectId == projectId).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(project?.name ?? 'Project', style: context.text.titleLarge),
        Text(
          '${Fmt.weekday(day)}, ${formatHours(totalTime(entries))}',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        if (entries.isNotEmpty)
          ListCard(children: [for (final e in entries) EntryTile(entry: e)]),
        if (locked || (project?.archived ?? true))
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text(
              locked
                  ? 'This week is submitted. Reopen it to add time.'
                  : 'This project is archived.',
              style: context.text.bodyMedium,
            ),
          )
        else ...[
          const SizedBox(height: 16),
          Text('Add after the last entry', style: context.text.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final minutes in const [15, 30, 60, 120])
                ActionChip(
                  avatar: const Icon(Icons.add_rounded, size: 18),
                  label: Text(formatHours(Duration(minutes: minutes))),
                  onPressed: () => _add(context, minutes),
                ),
            ],
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => EntryEditorPage(day: day, projectId: projectId),
              ),
            ),
            icon: const Icon(Icons.edit_note_rounded),
            label: const Text('Add with details'),
          ),
        ],
      ],
    );
  }
}
