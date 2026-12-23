import 'package:inkpad/core/core.dart';

import '../../domain/markup.dart';
import '../../domain/note.dart';
import '../../domain/note_query.dart';
import '../pages/collection_page.dart';
import 'note_actions.dart';

/// Edited time, length, checklist progress, notebook, reminder and labels.
class NoteDetails extends StatelessWidget {
  const NoteDetails({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final notebook = note.notebookId == null
        ? null
        : context.watch<CollectionCubit<Notebook>>().byId(note.notebookId!);
    final (:done, :total) = checklistProgress(note.body);
    final reminder = note.reminder;
    final late = reminder != null && reminder.at.isBefore(DateTime.now());
    final ink = context.colors.onSurface;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          [
            'Edited ${Fmt.ago(note.updatedAt)}',
            '${note.words} words',
            if (total > 0) '$done of $total done',
          ].join('  ·  '),
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        if (notebook != null || reminder != null || note.labels.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: Gap.md),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (notebook != null)
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => context.push<void>(
                      CollectionPage(notebookId: notebook.id),
                    ),
                    child: Pill(
                      notebook.name,
                      icon: Icons.book_rounded,
                      color: ink,
                    ),
                  ),
                if (reminder != null)
                  Pill(
                    Fmt.pattern('EEE d MMM, HH:mm', reminder.at),
                    icon: reminder.repeat == ReminderRepeat.never
                        ? Icons.alarm_rounded
                        : Icons.repeat_rounded,
                    color: late ? context.colors.error : ink,
                  ),
                for (final label in note.labels)
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () =>
                        context.push<void>(CollectionPage(label: label)),
                    child: Pill('#$label', color: ink),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Notes that link here.
class LinkedNotes extends StatelessWidget {
  const LinkedNotes({super.key, required this.notes});

  final List<Note> notes;

  @override
  Widget build(BuildContext context) => notes.isEmpty
      ? const SizedBox.shrink()
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeader('Linked from (${notes.length})'),
            for (final note in notes)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.sm),
                child: AppCard(
                  padding: const EdgeInsets.all(14),
                  onTap: () => context.openNote(note),
                  child: Row(
                    children: [
                      const Icon(Icons.subdirectory_arrow_right_rounded),
                      const SizedBox(width: Gap.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              note.displayTitle,
                              style: context.text.titleSmall,
                            ),
                            Text(
                              snippet(note.body, const [], length: 60),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.bodySmall?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
}
