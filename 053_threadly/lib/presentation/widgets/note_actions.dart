import 'package:threadly/core/core.dart';

import '../../domain/note.dart';
import '../cubits/notes_cubit.dart';
import '../pages/compose_page.dart';
import 'lookups.dart';

/// Opens the reply composer, or explains why replying is not possible.
void openReply(BuildContext context, Note note) {
  final allowed = note.canReply(
    author: context.writerOf(note.authorId),
    handle: context.handleOf('me'),
  );
  allowed
      ? context.push<void>(ComposePage(replyTo: note))
      : context.toast(note.replyRule.notice);
}

class NoteActions extends StatelessWidget {
  const NoteActions({super.key, required this.note, required this.replyCount});

  final Note note;
  final int replyCount;

  Future<void> _repost(BuildContext context) async {
    final cubit = context.read<NotesCubit>();
    final run = await context.sheet<VoidCallback>(
      (sheet) => Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.repeat_rounded),
            title: Text(note.isReposted ? 'Undo repost' : 'Repost'),
            onTap: () => sheet.pop(() => cubit.toggleRepost(note.id)),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.format_quote_rounded),
            title: const Text('Quote'),
            onTap: () =>
                sheet.pop(() => context.push<void>(ComposePage(quote: note))),
          ),
        ],
      ),
    );
    if (context.mounted) run?.call();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NotesCubit>();
    final muted = context.colors.onSurfaceVariant;
    return Transform.translate(
      offset: const Offset(-8, 0),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: _Action(
                tooltip: 'Reply',
                icon: note.replyRule == ReplyRule.everyone
                    ? Icons.chat_bubble_outline_rounded
                    : Icons.mark_chat_read_outlined,
                count: replyCount,
                color: muted,
                onTap: () => openReply(context, note),
              ),
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: _Action(
                tooltip: 'Repost or quote',
                icon: Icons.repeat_rounded,
                count: note.repostCount,
                color: note.isReposted ? const Color(0xFF0D9488) : muted,
                onTap: () => _repost(context),
              ),
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: _Action(
                tooltip: note.isLiked ? 'Unlike' : 'Like',
                icon: note.isLiked
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                count: note.likeCount,
                color: note.isLiked ? context.colors.tertiary : muted,
                onTap: () => cubit.toggleLike(note.id),
              ),
            ),
          ),
          _Action(
            tooltip: note.isBookmarked ? 'Remove bookmark' : 'Bookmark',
            icon: note.isBookmarked
                ? Icons.bookmark_rounded
                : Icons.bookmark_border_rounded,
            color: note.isBookmarked ? context.colors.onSurface : muted,
            onTap: () => cubit.toggleBookmark(note.id),
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onTap,
    this.count = 0,
  });

  final String tooltip;
  final IconData icon;
  final int count;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 5,
          children: [
            Icon(icon, size: 19, color: color),
            if (count > 0)
              Text(
                Fmt.compact(count),
                style: context.text.labelMedium?.copyWith(color: color),
              ),
          ],
        ),
      ),
    ),
  );
}
