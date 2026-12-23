import 'package:flutter/services.dart';
import 'package:inkpad/core/core.dart';

import '../../domain/markup.dart';
import '../../domain/note.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/markup_view.dart';
import '../widgets/note_actions.dart';
import '../widgets/note_details.dart';
import '../widgets/note_sheets.dart';
import '../widgets/note_visuals.dart';
import 'editor_page.dart';
import 'history_page.dart';

enum _Action {
  labels('Labels'),
  notebook('Move to notebook'),
  color('Colour'),
  history('Version history'),
  copy('Copy as Markdown'),
  template('Save as template'),
  archive('Archive'),
  trash('Move to trash');

  const _Action(this.label);

  final String label;
}

/// Reads a note: formatted text, tappable checklists and links.
class NotePage extends StatelessWidget {
  const NotePage({super.key, required this.noteId});

  final String noteId;

  Future<void> _remind(BuildContext context, Note note) async {
    final cubit = context.read<CollectionCubit<Note>>();
    final result = await context.sheet<(Reminder?,)>(
      (_) => ReminderSheet(initial: note.reminder),
    );
    if (result == null) return;
    await cubit.update(note.copyWith(reminder: () => result.$1));
    if (context.mounted) {
      context.toast(
        result.$1 == null
            ? 'Reminder removed'
            : 'Reminder set for ${Fmt.weekday(result.$1!.at)}',
      );
    }
  }

  Future<void> _run(BuildContext context, _Action action, Note note) async {
    final cubit = context.read<CollectionCubit<Note>>();
    switch (action) {
      case _Action.labels:
        final labels = await context.sheet<List<String>>(
          (_) => LabelSheet(selected: note.labels),
        );
        if (labels != null) await cubit.update(note.copyWith(labels: labels));
      case _Action.notebook:
        final picked = await context.sheet<(String?,)>(
          (_) => NotebookSheet(current: note.notebookId),
        );
        if (picked != null) {
          await cubit.update(note.copyWith(notebookId: () => picked.$1));
        }
      case _Action.color:
        final color = await context.sheet<NoteColor>(
          (context) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Colour', style: context.text.titleLarge),
              const SizedBox(height: Gap.lg),
              ColorDots(selected: {note.color}, onTap: context.pop),
            ],
          ),
        );
        if (color != null) await cubit.update(note.copyWith(color: color));
      case _Action.history:
        context.push<void>(HistoryPage(noteId: note.id));
      case _Action.copy:
        final heading = note.title.isEmpty ? '' : '# ${note.title}\n\n';
        await Clipboard.setData(ClipboardData(text: '$heading${note.body}'));
        if (context.mounted) context.toast('Copied as Markdown');
      case _Action.template:
        await context.read<CollectionCubit<NoteTemplate>>().add(
          NoteTemplate(
            id: newId(),
            name: note.displayTitle,
            body: note.body.replaceAll(RegExp(r'\[[xX]\]'), '[ ]'),
            color: note.color,
          ),
        );
        if (context.mounted) context.toast('Saved to templates');
      case _Action.archive:
        final next = note.status == NoteStatus.archived
            ? NoteStatus.active
            : NoteStatus.archived;
        context
          ..moveNotes([note], next)
          ..pop<void>();
      case _Action.trash:
        context
          ..moveNotes([note], NoteStatus.trashed)
          ..pop<void>();
    }
  }

  /// Opens the linked note, or starts it when it does not exist yet.
  void _follow(BuildContext context, String title) {
    final target = resolveLink(
      title,
      context.read<CollectionCubit<Note>>().items,
    );
    target == null ? context.writeNote(title: title) : context.openNote(target);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<Note>>();
    final note = cubit.byId(noteId);
    if (note == null) return const Scaffold();
    final background = note.color.tone(context);
    final scale = context.select((PrefsCubit c) => c.state.textSize.scale);
    final trashed = note.status == NoteStatus.trashed;
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        actions: [
          if (note.status == NoteStatus.active && !note.isJournal)
            IconButton(
              tooltip: note.pinned ? 'Unpin' : 'Pin',
              onPressed: () =>
                  cubit.update(note.copyWith(pinned: !note.pinned)),
              icon: Icon(
                note.pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
              ),
            ),
          if (!trashed) ...[
            IconButton(
              tooltip: 'Reminder',
              onPressed: () => _remind(context, note),
              icon: Icon(
                note.reminder == null
                    ? Icons.add_alarm_rounded
                    : Icons.alarm_on_rounded,
              ),
            ),
            PopupMenuButton<_Action>(
              tooltip: 'Note menu',
              onSelected: (action) => _run(context, action, note),
              itemBuilder: (_) => [
                for (final action in _Action.values)
                  PopupMenuItem(
                    value: action,
                    child: Text(
                      action == _Action.archive &&
                              note.status == NoteStatus.archived
                          ? 'Unarchive'
                          : action.label,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
      floatingActionButton: trashed
          ? FloatingActionButton.extended(
              heroTag: 'restore_note',
              onPressed: () => context.moveNotes([note], NoteStatus.active),
              icon: const Icon(Icons.restore_rounded),
              label: const Text('Restore'),
            )
          : FloatingActionButton(
              heroTag: 'edit_note',
              tooltip: 'Edit note',
              onPressed: () => context.push<void>(EditorPage(note: note)),
              child: const Icon(Icons.edit_rounded),
            ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
        children: [
          Text(
            note.isJournal
                ? Fmt.pattern('EEEE, d MMMM', note.journalDay!)
                : note.displayTitle,
            style: context.text.headlineMedium,
          ),
          const SizedBox(height: Gap.sm),
          NoteDetails(note: note),
          const SizedBox(height: Gap.lg),
          if (note.body.isEmpty)
            Text(
              'This note has no text yet.',
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            )
          else
            MarkupView(
              note.body,
              scale: scale,
              onToggle: trashed
                  ? null
                  : (line) => cubit.update(
                      note.copyWith(body: toggleCheck(note.body, line)),
                    ),
              onLink: (title) => _follow(context, title),
            ),
          LinkedNotes(notes: backlinks(note, cubit.items)),
        ],
      ),
    );
  }
}
