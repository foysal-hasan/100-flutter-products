import 'package:inkpad/core/core.dart';

import '../../domain/markup.dart';
import '../../domain/note.dart';
import '../../domain/note_query.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/note_actions.dart';
import '../widgets/note_grid.dart';
import '../widgets/notebook_form.dart';

/// Notes of one notebook or one label.
class CollectionPage extends StatelessWidget {
  const CollectionPage({super.key, this.notebookId, this.label})
    : assert((notebookId == null) != (label == null));

  final String? notebookId;
  final String? label;

  /// Notes stay when their notebook goes; undo puts them back into it.
  Future<void> _delete(BuildContext context, Notebook notebook) async {
    final confirmed = await context.confirm(
      title: 'Delete ${notebook.name}?',
      message: 'Its notes are kept and stay under Notes.',
      action: 'Delete',
    );
    if (!confirmed || !context.mounted) return;
    final notebooks = context.read<CollectionCubit<Notebook>>();
    final notes = context.read<CollectionCubit<Note>>();
    final inside = notes.items
        .where((n) => n.notebookId == notebook.id)
        .toList();
    context
      ..undoToast('Notebook deleted', () async {
        await notebooks.add(notebook);
        for (final note in inside) {
          await notes.update(note);
        }
      })
      ..pop<void>();
    for (final note in inside) {
      await notes.update(note.copyWith(notebookId: () => null));
    }
    await notebooks.remove(notebook.id);
  }

  @override
  Widget build(BuildContext context) {
    final notebook = notebookId == null
        ? null
        : context.watch<CollectionCubit<Notebook>>().byId(notebookId!);
    if (notebookId != null && notebook == null) return const Scaffold();
    final notes = NoteQuery(
      status: notebook == null ? null : NoteStatus.active,
      notebookId: notebookId,
      labels: {?label},
      sort: context.select((PrefsCubit c) => c.state.sort),
    ).apply(context.watch<CollectionCubit<Note>>().state.items);
    final words = notes.fold<int>(0, (sum, n) => sum + n.words);
    final open = notes.fold<int>(0, (sum, n) {
      final (:done, :total) = checklistProgress(n.body);
      return sum + total - done;
    });
    return Scaffold(
      appBar: AppBar(
        title: Text(notebook?.name ?? '#$label'),
        actions: [
          if (notebook != null) ...[
            IconButton(
              tooltip: 'Edit notebook',
              onPressed: () =>
                  context.sheet<void>((_) => NotebookForm(notebook: notebook)),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Delete notebook',
              onPressed: () => _delete(context, notebook),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'new_in_collection',
        tooltip: 'New note here',
        onPressed: () =>
            context.writeNote(notebookId: notebookId, labels: [?label]),
        child: const Icon(Icons.edit_rounded),
      ),
      body: notes.isEmpty
          ? const EmptyState(
              icon: Icons.menu_book_rounded,
              title: 'Nothing here yet',
              message: 'Write a note, or move existing ones in.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
              children: [
                if (notebook != null && notebook.description.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      notebook.description,
                      style: context.text.bodyLarge?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                Text(
                  [
                    '${notes.length} ${notes.length == 1 ? 'note' : 'notes'}',
                    '${Fmt.number(words)} words',
                    if (open > 0) '$open open items',
                  ].join('  ·  '),
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Gap.lg),
                NoteGrid(notes: notes),
              ],
            ),
    );
  }
}
