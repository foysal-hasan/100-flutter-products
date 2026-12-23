import 'package:inkpad/core/core.dart';

import '../../domain/note.dart';
import 'note_actions.dart';
import 'note_sheets.dart';
import 'note_visuals.dart';

/// App bar with bulk actions for the selected [notes].
class SelectionBar extends StatelessWidget implements PreferredSizeWidget {
  const SelectionBar({
    super.key,
    required this.notes,
    required this.onDone,
    required this.onSelectAll,
  });

  final List<Note> notes;
  final VoidCallback onDone;
  final VoidCallback onSelectAll;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  Future<void> _update(
    BuildContext context,
    String message,
    Note Function(Note note) change,
  ) async {
    final cubit = context.read<CollectionCubit<Note>>();
    final before = notes;
    context.undoToast(message, () async {
      for (final note in before) {
        await cubit.update(note);
      }
    });
    onDone();
    for (final note in before) {
      await cubit.update(change(note));
    }
  }

  Future<void> _color(BuildContext context) async {
    final color = await context.sheet<NoteColor>(
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Colour', style: context.text.titleLarge),
          const SizedBox(height: Gap.lg),
          ColorDots(selected: const {}, onTap: context.pop),
        ],
      ),
    );
    if (color == null || !context.mounted) return;
    await _update(context, 'Colour changed', (n) => n.copyWith(color: color));
  }

  Future<void> _notebook(BuildContext context) async {
    final picked = await context.sheet<(String?,)>(
      (_) => const NotebookSheet(),
    );
    if (picked == null || !context.mounted) return;
    await _update(
      context,
      '${notes.length} moved',
      (n) => n.copyWith(notebookId: () => picked.$1),
    );
  }

  void _move(BuildContext context, NoteStatus status) {
    context.moveNotes(notes, status);
    onDone();
  }

  @override
  Widget build(BuildContext context) {
    final allPinned = notes.every((n) => n.pinned);
    return AppBar(
      backgroundColor: context.colors.primary.withValues(alpha: 0.14),
      titleSpacing: 0,
      leading: IconButton(
        tooltip: 'Clear selection',
        onPressed: onDone,
        icon: const Icon(Icons.close_rounded),
      ),
      title: Text('${notes.length}'),
      actions: [
        IconButton(
          tooltip: allPinned ? 'Unpin selected' : 'Pin selected',
          onPressed: () => _update(
            context,
            allPinned ? 'Unpinned' : 'Pinned',
            (n) => n.copyWith(pinned: !allPinned),
          ),
          icon: Icon(
            allPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
          ),
        ),
        IconButton(
          tooltip: 'Colour selected',
          onPressed: () => _color(context),
          icon: const Icon(Icons.palette_outlined),
        ),
        IconButton(
          tooltip: 'Move selected',
          onPressed: () => _notebook(context),
          icon: const Icon(Icons.drive_file_move_outline),
        ),
        IconButton(
          tooltip: 'Trash selected',
          onPressed: () => _move(context, NoteStatus.trashed),
          icon: const Icon(Icons.delete_outline_rounded),
        ),
        PopupMenuButton<VoidCallback>(
          tooltip: 'More for selection',
          onSelected: (action) => action(),
          itemBuilder: (_) => [
            PopupMenuItem(
              value: () => _move(context, NoteStatus.archived),
              child: const Text('Archive'),
            ),
            PopupMenuItem(value: onSelectAll, child: const Text('Select all')),
          ],
        ),
      ],
    );
  }
}
