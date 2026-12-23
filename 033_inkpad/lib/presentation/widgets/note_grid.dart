import 'package:inkpad/core/core.dart';

import '../../domain/markup.dart';
import '../../domain/note.dart';
import '../cubits/prefs_cubit.dart';
import 'markup_view.dart';
import 'note_actions.dart';
import 'note_visuals.dart';

/// Notes as a two-column masonry or a list, following the user's preference.
class NoteGrid extends StatelessWidget {
  const NoteGrid({
    super.key,
    required this.notes,
    this.selected = const {},
    this.onSelect,
  });

  final List<Note> notes;
  final Set<String> selected;

  /// Called on long press, and on every tap while a selection exists.
  final ValueChanged<Note>? onSelect;

  /// Estimated height, to balance the columns.
  static int _weight(Note note) {
    final blocks = parseBlocks(
      note.body,
    ).where((b) => b.text.trim().isNotEmpty).take(NoteCard.previewBlocks);
    return 4 +
        (note.labels.isEmpty && note.reminder == null ? 0 : 2) +
        blocks.fold(0, (sum, b) => sum + 1 + (b.text.length ~/ 22).clamp(0, 3));
  }

  Widget _card(BuildContext context, Note note) => NoteCard(
    key: ValueKey(note.id),
    note: note,
    selected: selected.contains(note.id),
    onTap: selected.isEmpty || onSelect == null
        ? () => context.openNote(note)
        : () => onSelect!(note),
    onLongPress: onSelect == null ? null : () => onSelect!(note),
  );

  @override
  Widget build(BuildContext context) {
    final grid = context.select((PrefsCubit c) => c.state.grid);
    if (!grid) {
      return Column(
        spacing: 10,
        children: [for (final note in notes) _card(context, note)],
      );
    }
    final columns = [<Note>[], <Note>[]];
    final heights = [0, 0];
    for (final note in notes) {
      final target = heights[0] <= heights[1] ? 0 : 1;
      columns[target].add(note);
      heights[target] += _weight(note);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Gap.md,
      children: [
        for (final column in columns)
          Expanded(
            child: Column(
              spacing: Gap.md,
              children: [for (final note in column) _card(context, note)],
            ),
          ),
      ],
    );
  }
}

class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    this.onLongPress,
    this.selected = false,
  });

  static const previewBlocks = 7;

  final Note note;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final grid = context.select((PrefsCubit c) => c.state.grid);
    final notebook = note.notebookId == null
        ? null
        : context.watch<CollectionCubit<Notebook>>().byId(note.notebookId!);
    final radius = BorderRadius.circular(20);
    return Semantics(
      selected: selected,
      child: Material(
        color: note.color.tone(context),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            width: selected ? 2.5 : 1,
            color: selected
                ? context.colors.primary
                : note.color == NoteColor.paper
                ? context.colors.outlineVariant
                : Colors.transparent,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (note.title.isNotEmpty) ...[
                  Text(
                    note.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
                if (note.body.isNotEmpty)
                  ExcludeSemantics(
                    child: MarkupView(
                      note.body,
                      maxBlocks: grid ? previewBlocks : 2,
                    ),
                  ),
                _CardFooter(note: note, notebook: notebook),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CardFooter extends StatelessWidget {
  const _CardFooter({required this.note, required this.notebook});

  final Note note;
  final Notebook? notebook;

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.onSurfaceVariant;
    final reminder = note.reminder;
    final late = reminder != null && reminder.at.isBefore(DateTime.now());
    if (notebook == null && reminder == null && note.labels.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: Gap.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          if (reminder != null)
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                Icon(
                  Icons.alarm_rounded,
                  size: 14,
                  color: late ? context.colors.error : muted,
                ),
                Flexible(
                  child: Text(
                    Fmt.pattern('d MMM, HH:mm', reminder.at),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.labelMedium?.copyWith(
                      color: late ? context.colors.error : muted,
                    ),
                  ),
                ),
              ],
            ),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (notebook != null)
                Pill(
                  notebook!.name,
                  icon: Icons.book_rounded,
                  color: context.colors.onSurface,
                ),
              for (final label in note.labels)
                Pill('#$label', color: context.colors.onSurface),
            ],
          ),
        ],
      ),
    );
  }
}
