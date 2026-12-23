import 'package:metricly/core/core.dart';

import '../../domain/access.dart';
import '../../domain/library.dart';
import '../board.dart';
import '../widgets/metric_widgets.dart';
import 'note_form.dart';

class NotesPage extends StatelessWidget {
  const NotesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final canEdit = Board.watch(context).can(Permission.annotate);
    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      floatingActionButton: canEdit
          ? FloatingActionButton.extended(
              heroTag: 'new_note',
              onPressed: () => context.sheet<void>((_) => const NoteForm()),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Note'),
            )
          : null,
      body: CollectionView<Annotation>(
        empty: const EmptyState(
          icon: Icons.sticky_note_2_outlined,
          title: 'No notes yet',
          message: 'Mark campaigns and incidents so charts explain themselves.',
        ),
        builder: (context, items) {
          final notes = [...items]..sort((a, b) => b.date.compareTo(a.date));
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
            children: [
              if (!canEdit) const RoleNotice('Viewers cannot change notes.'),
              for (final n in notes)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      title: Text(n.text),
                      subtitle: Text('${Fmt.date(n.date)} · ${n.author}'),
                      onTap: canEdit
                          ? () => context.sheet<void>((_) => NoteForm(note: n))
                          : null,
                      trailing: canEdit
                          ? IconButton(
                              tooltip: 'Delete note',
                              onPressed: () =>
                                  context.removeWithUndo<Annotation>(
                                    n,
                                    'the note "${n.text}"',
                                  ),
                              icon: const Icon(Icons.delete_outline_rounded),
                            )
                          : null,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
