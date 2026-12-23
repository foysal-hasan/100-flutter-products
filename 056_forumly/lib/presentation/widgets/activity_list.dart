import 'package:forumly/core/core.dart';

import '../../domain/forum.dart';
import '../../domain/forum_view.dart';
import '../pages/thread_page.dart';
import 'thread_card.dart';

/// Threads and replies of one member behind a switch.
class ActivityList extends StatefulWidget {
  const ActivityList({super.key, required this.userId, required this.forum});

  final String userId;
  final ForumView forum;

  @override
  State<ActivityList> createState() => _ActivityListState();
}

class _ActivityListState extends State<ActivityList> {
  bool _showThreads = true;

  @override
  Widget build(BuildContext context) {
    final forum = widget.forum;
    final isMe = widget.userId == forum.meId;
    final threads = [
      for (final t in forum.threads)
        if (t.authorId == widget.userId && (isMe || !t.removed)) t,
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final replies = [
      for (final r in forum.replies)
        if (r.authorId == widget.userId && !r.isGone) r,
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: Gap.lg),
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: true,
              label: Text('Threads ${threads.length}'),
            ),
            ButtonSegment(
              value: false,
              label: Text('Replies ${replies.length}'),
            ),
          ],
          selected: {_showThreads},
          onSelectionChanged: (s) => setState(() => _showThreads = s.first),
        ),
        const SizedBox(height: Gap.md),
        if (_showThreads ? threads.isEmpty : replies.isEmpty)
          Padding(
            padding: const EdgeInsets.all(Gap.xl),
            child: Text(
              _showThreads ? 'No threads yet.' : 'No replies yet.',
              textAlign: TextAlign.center,
            ),
          ),
        if (_showThreads)
          for (final t in threads) ThreadCard(thread: t, forum: forum)
        else
          for (final r in replies)
            _ReplyRow(reply: r, thread: forum.thread(r.threadId)),
      ],
    );
  }
}

class _ReplyRow extends StatelessWidget {
  const _ReplyRow({required this.reply, required this.thread});

  final Reply reply;
  final ForumThread? thread;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: AppCard(
      onTap: thread == null
          ? null
          : () => context.push<void>(ThreadPage(threadId: thread!.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            thread?.title ?? 'Deleted thread',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.labelMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.xs),
          Text(reply.body, maxLines: 4, overflow: TextOverflow.ellipsis),
          const SizedBox(height: Gap.sm),
          Text(
            '${reply.score} points · ${Fmt.ago(reply.createdAt)}'
            '${thread?.answerId == reply.id ? ' · Accepted answer' : ''}',
            style: context.text.bodySmall?.copyWith(
              color: thread?.answerId == reply.id
                  ? const Color(0xFF16A34A)
                  : context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    ),
  );
}
