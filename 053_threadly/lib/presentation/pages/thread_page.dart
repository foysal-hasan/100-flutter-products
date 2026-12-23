import 'package:threadly/core/core.dart';

import '../../domain/note.dart';
import '../../domain/timeline.dart';
import '../cubits/notes_cubit.dart';
import '../widgets/lookups.dart';
import '../widgets/note_actions.dart';
import '../widgets/note_menu.dart';
import '../widgets/note_tile.dart';
import 'marks_page.dart';
import 'note_history_page.dart';
import 'reader_page.dart';

/// One note in context: what it answers above, replies below.
class ThreadPage extends StatefulWidget {
  const ThreadPage({super.key, required this.id});

  final String id;

  @override
  State<ThreadPage> createState() => _ThreadPageState();
}

class _ThreadPageState extends State<ThreadPage> {
  bool _showsHidden = false;

  @override
  Widget build(BuildContext context) {
    final notes = context.watch<NotesCubit>().items;
    final rules = context.watchRules();
    final note = notes.where((n) => n.id == widget.id).firstOrNull;
    if (note == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.notes_rounded,
          title: 'This note was deleted',
        ),
      );
    }
    final counts = replyCounts(notes);
    final above = ancestorsOf(notes, note);
    final replies = repliesTo(notes, note).where(rules.canSee).toList();
    final hidden = replies.where((n) => n.isHidden).length;
    final chain = unroll(notes, note);
    final allowed = note.canReply(
      author: context.writerOf(note.authorId),
      handle: context.handleOf('me'),
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thread'),
        actions: [
          if (chain.length > 1)
            TextButton.icon(
              onPressed: () => context.push<void>(ReaderPage(noteId: note.id)),
              icon: const Icon(Icons.menu_book_rounded, size: 20),
              label: const Text('Read'),
            ),
          IconButton(
            tooltip: 'Note options',
            onPressed: () => showNoteMenu(context, note),
            icon: const Icon(Icons.more_horiz_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: OutlinedButton(
            onPressed: allowed ? () => openReply(context, note) : null,
            child: Text(
              allowed
                  ? 'Reply to ${context.nameOf(note.authorId)}'
                  : note.replyRule.notice,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
      body: ListView(
        children: [
          if (note.parentId != null && above.isEmpty)
            const _Notice('The note this answers was deleted.'),
          for (final (i, ancestor) in above.indexed)
            if (rules.canSee(ancestor))
              NoteTile(
                note: ancestor,
                railAbove: i > 0,
                railBelow: true,
                replyCount: counts[ancestor.id] ?? 0,
              )
            else
              const _Notice('A note from someone you blocked.'),
          _FocusedNote(note, replyCount: counts[note.id] ?? 0),
          for (final reply in replies)
            if (!reply.isHidden || _showsHidden)
              NoteTile(
                note: reply,
                label: reply.isHidden ? 'Hidden by the author' : null,
                replyCount: counts[reply.id] ?? 0,
              ),
          if (hidden > 0 && !_showsHidden)
            TextButton(
              onPressed: () => setState(() => _showsHidden = true),
              child: Text(
                hidden == 1 ? 'Show 1 hidden reply' : 'Show $hidden hidden',
              ),
            ),
          if (replies.isEmpty) const _Notice('No replies yet.'),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Text(
      text,
      style: context.text.bodyMedium?.copyWith(
        color: context.colors.onSurfaceVariant,
      ),
    ),
  );
}

class _FocusedNote extends StatelessWidget {
  const _FocusedNote(this.note, {required this.replyCount});

  final Note note;
  final int replyCount;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: context.colors.outlineVariant)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: 12,
          children: [
            WriterAvatar(note.authorId),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.nameOf(note.authorId),
                    style: context.text.titleMedium,
                  ),
                  Text(
                    '@${context.handleOf(note.authorId)}',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        NoteContent(
          note,
          style: context.text.titleLarge?.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 6,
          children: [
            Text(
              Fmt.pattern('HH:mm, d MMM y', note.postedAt),
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            if (note.isEdited)
              _Link(
                'Edited',
                () => context.push<void>(NoteHistoryPage(noteId: note.id)),
              ),
            if (note.isMine && note.recentLikes.isNotEmpty)
              _Link(
                'See who reacted',
                () => context.push<void>(MarksPage(noteId: note.id)),
              ),
          ],
        ),
        const SizedBox(height: 4),
        NoteActions(note: note, replyCount: replyCount),
      ],
    ),
  );
}

class _Link extends StatelessWidget {
  const _Link(this.label, this.onTap);

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Text(
      label,
      style: context.text.bodyMedium?.copyWith(
        color: context.colors.tertiary,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
