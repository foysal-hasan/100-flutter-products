import 'package:inkpad/core/core.dart';

import '../../domain/note.dart';
import '../../domain/note_query.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/note_actions.dart';
import '../widgets/note_visuals.dart';

/// Archive or trash, with restore actions.
class ShelfPage extends StatelessWidget {
  const ShelfPage({super.key, required this.status});

  final NoteStatus status;

  bool get _isTrash => status == NoteStatus.trashed;

  Future<void> _delete(BuildContext context, List<Note> notes) async {
    final confirmed = await context.confirm(
      title: notes.length == 1
          ? 'Delete this note forever?'
          : 'Delete ${notes.length} notes forever?',
      message: 'This cannot be undone.',
      action: 'Delete',
    );
    if (!confirmed || !context.mounted) return;
    final cubit = context.read<CollectionCubit<Note>>();
    for (final note in notes) {
      await cubit.remove(note.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final days = context.select((PrefsCubit c) => c.state.trashDays);
    final notes = NoteQuery(
      status: status,
    ).apply(context.watch<CollectionCubit<Note>>().state.items);
    return Scaffold(
      appBar: AppBar(
        title: Text(_isTrash ? 'Trash' : 'Archive'),
        actions: [
          if (_isTrash && notes.isNotEmpty)
            TextButton(
              onPressed: () => _delete(context, notes),
              child: const Text('Empty'),
            ),
        ],
      ),
      body: notes.isEmpty
          ? EmptyState(
              icon: _isTrash
                  ? Icons.delete_outline_rounded
                  : Icons.archive_outlined,
              title: _isTrash ? 'Trash is empty' : 'Nothing archived',
              message: _isTrash
                  ? 'Deleted notes stay here for $days days.'
                  : 'Archive notes you are done with but want to keep.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: Gap.md),
                  child: Text(
                    _isTrash
                        ? 'Notes are deleted for good after $days days.'
                        : 'Archived notes stay searchable.',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
                for (final note in notes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _ShelfCard(
                      note: note,
                      retention: _isTrash ? days : null,
                      onDelete: _isTrash
                          ? () => _delete(context, [note])
                          : null,
                    ),
                  ),
              ],
            ),
    );
  }
}

class _ShelfCard extends StatelessWidget {
  const _ShelfCard({required this.note, this.retention, this.onDelete});

  final Note note;

  /// Days a trashed note is kept. Null in the archive.
  final int? retention;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final left = retention == null
        ? null
        : note.daysUntilPurge(DateTime.now(), retention!);
    final urgent = left != null && left <= 5;
    return AppCard(
      color: note.color.tone(context),
      padding: const EdgeInsets.fromLTRB(16, 10, 4, 10),
      onTap: () => context.openNote(note),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  note.displayTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
                Text(
                  snippet(note.body, const [], length: 60),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  left == null
                      ? 'Edited ${Fmt.date(note.updatedAt)}'
                      : '$left ${left == 1 ? 'day' : 'days'} left',
                  style: context.text.bodySmall?.copyWith(
                    color: urgent
                        ? context.colors.error
                        : context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Restore ${note.displayTitle}',
            onPressed: () => context.moveNotes([note], NoteStatus.active),
            icon: const Icon(Icons.restore_rounded),
          ),
          if (onDelete != null)
            IconButton(
              tooltip: 'Delete ${note.displayTitle} forever',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_forever_outlined),
            ),
        ],
      ),
    );
  }
}
