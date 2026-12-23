import 'package:inkpad/core/core.dart';

import '../../domain/note.dart';
import '../pages/editor_page.dart';
import '../pages/note_page.dart';

extension NoteActions on BuildContext {
  void undoToast(String message, VoidCallback onUndo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 5),
            persist: false,
            action: SnackBarAction(label: 'Undo', onPressed: onUndo),
          ),
        );

  void openNote(Note note) => push<void>(NotePage(noteId: note.id));

  /// Opens the editor for a note that is saved once it has content.
  Future<void> writeNote({
    String title = '',
    String? notebookId,
    List<String> labels = const [],
    DateTime? journalDay,
  }) {
    final now = DateTime.now();
    return push<void>(
      EditorPage(
        isNew: true,
        note: Note(
          id: newId(),
          title: title,
          notebookId: notebookId,
          labels: labels,
          journalDay: journalDay,
          createdAt: now,
          updatedAt: now,
        ),
      ),
    );
  }

  /// Moves [notes] to [status] and offers to undo it.
  Future<void> moveNotes(List<Note> notes, NoteStatus status) async {
    if (notes.isEmpty) return;
    final cubit = read<CollectionCubit<Note>>();
    final count = notes.length == 1 ? 'Note' : '${notes.length} notes';
    undoToast(
      switch (status) {
        NoteStatus.active => '$count restored',
        NoteStatus.archived => '$count archived',
        NoteStatus.trashed => '$count moved to trash',
      },
      () async {
        for (final note in notes) {
          await cubit.update(note);
        }
      },
    );
    final now = DateTime.now();
    for (final note in notes) {
      await cubit.update(note.moveTo(status, now));
    }
  }
}
