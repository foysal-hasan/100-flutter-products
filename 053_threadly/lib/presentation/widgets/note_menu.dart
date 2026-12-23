import 'package:flutter/services.dart';
import 'package:threadly/core/core.dart';

import '../../domain/note.dart';
import '../../domain/timeline.dart';
import '../cubits/notes_cubit.dart';
import '../pages/compose_page.dart';
import '../pages/note_history_page.dart';
import '../pages/reader_page.dart';
import '../safety/report_page.dart';
import '../safety/safety_actions.dart';
import '../safety/undo_toast.dart';
import 'lookups.dart';

/// Blocks a writer and ends any follow in both directions.
Future<void> blockWriter(BuildContext context, String id) async {
  final writers = context.read<WritersCubit>();
  final writer = writers.byId(id);
  if (writer == null) return;
  if (await confirmBlock(context, id, writer.name)) {
    await writers.update(writer.severed());
  }
}

Future<ReplyRule?> pickReplyRule(BuildContext context, ReplyRule current) =>
    context.sheet<ReplyRule>(
      (sheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Who can reply', style: sheet.text.titleLarge),
          for (final rule in ReplyRule.values)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(rule.label),
              trailing: rule == current
                  ? const Icon(Icons.check_rounded)
                  : null,
              onTap: () => sheet.pop(rule),
            ),
        ],
      ),
    );

Future<void> showNoteMenu(BuildContext context, Note note) async {
  final cubit = context.read<NotesCubit>();
  final messenger = ScaffoldMessenger.of(context);
  final author = context.nameOf(note.authorId);
  final chain = unroll(cubit.items, note);
  final parent = note.parentId == null ? null : cubit.byId(note.parentId!);

  void delete(List<Note> notes, String message) {
    cubit.removeAll(notes);
    showUndo(messenger, message, () => cubit.restoreAll(notes));
  }

  final actions = <(IconData, String, VoidCallback)>[
    if (chain.length > 1)
      (
        Icons.menu_book_rounded,
        'Read as one page',
        () => context.push<void>(ReaderPage(noteId: note.id)),
      ),
    (
      Icons.copy_rounded,
      'Copy text',
      () {
        Clipboard.setData(ClipboardData(text: note.body));
        context.toast('Copied');
      },
    ),
    if (note.isEdited)
      (
        Icons.history_rounded,
        'Edit history',
        () => context.push<void>(NoteHistoryPage(noteId: note.id)),
      ),
    if (note.isMine) ...[
      if (note.canEdit(DateTime.now()))
        (
          Icons.edit_outlined,
          'Edit',
          () => context.push<void>(ComposePage(editing: note)),
        ),
      if (note.parentId == null)
        (
          Icons.push_pin_outlined,
          note.isPinned ? 'Unpin from profile' : 'Pin to profile',
          () => cubit.togglePin(note.id),
        ),
      (
        Icons.mark_chat_read_outlined,
        'Who can reply',
        () async {
          final rule = await pickReplyRule(context, note.replyRule);
          if (rule != null) cubit.setReplyRule(note.id, rule);
        },
      ),
      (
        Icons.delete_outline_rounded,
        'Delete',
        () => delete([note], 'Note deleted'),
      ),
      if (chain.length > 1)
        (
          Icons.delete_sweep_outlined,
          'Delete thread of ${chain.length}',
          () => delete(chain, 'Thread deleted'),
        ),
    ] else ...[
      if (parent?.isMine ?? false)
        (
          note.isHidden
              ? Icons.visibility_outlined
              : Icons.visibility_off_outlined,
          note.isHidden ? 'Show reply' : 'Hide reply for everyone',
          () => cubit.toggleHidden(note.id),
        ),
      (
        Icons.volume_off_outlined,
        'Mute $author',
        () => showMuteSheet(context, note.authorId, author),
      ),
      (
        Icons.flag_outlined,
        'Report',
        () => context.push<void>(
          ReportPage(
            targetId: note.id,
            targetName: 'Note by $author',
            quote: note.body,
            blockId: note.authorId,
            blockName: author,
          ),
        ),
      ),
      (
        Icons.block_rounded,
        'Block $author',
        () => blockWriter(context, note.authorId),
      ),
    ],
  ];
  final run = await context.sheet<VoidCallback>(
    (sheet) => Column(
      children: [
        for (final (icon, label, action) in actions)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(icon),
            title: Text(label),
            onTap: () => sheet.pop(action),
          ),
      ],
    ),
  );
  if (context.mounted) run?.call();
}
