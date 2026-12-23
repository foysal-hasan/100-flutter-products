import 'package:pollster/core/core.dart';

import '../../domain/people.dart';
import '../../domain/poll.dart';
import '../../domain/poll_view.dart';
import '../pages/member_page.dart';
import '../poll_actions.dart';
import '../poll_scope.dart';
import 'report_sheet.dart';

/// Discussion below a poll. Writers show which side they are on.
class CommentsSection extends StatefulWidget {
  const CommentsSection({super.key, required this.poll, required this.view});

  final Poll poll;
  final PollView view;

  @override
  State<CommentsSection> createState() => _CommentsSectionState();
}

class _CommentsSectionState extends State<CommentsSection> {
  final _input = TextEditingController();
  bool _topFirst = true;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _send() {
    final body = _input.text.trim();
    if (body.isEmpty) return;
    context.read<CollectionCubit<PollComment>>().add(
      PollComment(
        id: newId(),
        pollId: widget.poll.id,
        authorId: context.meId,
        body: body,
        createdAt: DateTime.now(),
        side: widget.poll.myPicks.firstOrNull,
      ),
    );
    _input.clear();
    FocusScope.of(context).unfocus();
    setState(() => _topFirst = false);
  }

  @override
  Widget build(BuildContext context) {
    final comments = widget.view.commentsOf(widget.poll.id)
      ..sort(
        (a, b) => _topFirst && a.likes != b.likes
            ? b.likes.compareTo(a.likes)
            : b.createdAt.compareTo(a.createdAt),
      );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          'Comments (${comments.length})',
          actionLabel: comments.length < 2
              ? null
              : _topFirst
              ? 'Top'
              : 'Newest',
          onAction: () => setState(() => _topFirst = !_topFirst),
        ),
        TextField(
          controller: _input,
          minLines: 1,
          maxLines: 4,
          maxLength: 280,
          textCapitalization: TextCapitalization.sentences,
          buildCounter:
              (_, {required currentLength, required isFocused, maxLength}) =>
                  null,
          decoration: InputDecoration(
            hintText: widget.poll.hasVoted
                ? 'Defend your vote'
                : 'Say something',
            suffixIcon: IconButton(
              tooltip: 'Send comment',
              onPressed: _send,
              icon: const Icon(Icons.send_rounded),
            ),
          ),
        ),
        const SizedBox(height: Gap.lg),
        for (final c in comments)
          _CommentTile(
            key: ValueKey(c.id),
            comment: c,
            poll: widget.poll,
            view: widget.view,
          ),
      ],
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({
    super.key,
    required this.comment,
    required this.poll,
    required this.view,
  });

  final PollComment comment;
  final Poll poll;
  final PollView view;

  void _openAuthor(BuildContext context) =>
      context.push<void>(MemberPage(memberId: comment.authorId));

  @override
  Widget build(BuildContext context) {
    final name = context.nameOf(view, comment.authorId);
    final side = comment.side;
    final muted = context.colors.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => _openAuthor(context),
            child: Avatar(name, size: 36),
          ),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    text: name,
                    style: context.text.titleSmall,
                    children: [
                      TextSpan(
                        text: '  ${Fmt.ago(comment.createdAt)}',
                        style: context.text.bodySmall?.copyWith(color: muted),
                      ),
                    ],
                  ),
                ),
                if (side != null && side < poll.options.length)
                  Text(
                    'Voted ${poll.options[side].label}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.labelMedium?.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                const SizedBox(height: 3),
                Text(comment.body, style: context.text.bodyMedium),
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                tooltip: comment.liked ? 'Unlike' : 'Like',
                visualDensity: VisualDensity.compact,
                onPressed: () => context
                    .read<CollectionCubit<PollComment>>()
                    .update(comment.toggleLike()),
                icon: Icon(
                  comment.liked
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  size: 18,
                  color: comment.liked ? context.colors.error : muted,
                ),
              ),
              Text('${comment.likes}', style: context.text.labelSmall),
            ],
          ),
          _CommentMenu(comment: comment, view: view),
        ],
      ),
    );
  }
}

class _CommentMenu extends StatelessWidget {
  const _CommentMenu({required this.comment, required this.view});

  final PollComment comment;
  final PollView view;

  @override
  Widget build(BuildContext context) {
    final member = view.member(comment.authorId);
    return SizedBox(
      width: 32,
      child: PopupMenuButton<VoidCallback>(
        tooltip: 'Comment options',
        padding: EdgeInsets.zero,
        icon: const Icon(Icons.more_vert_rounded, size: 18),
        onSelected: (run) => run(),
        itemBuilder: (_) => [
          if (comment.authorId == view.meId)
            PopupMenuItem(
              value: () => context.deleteComment(comment),
              child: const Text('Delete'),
            )
          else ...[
            PopupMenuItem(
              value: () => showReportSheet(
                context,
                target: ReportTarget.comment,
                targetId: comment.id,
              ),
              child: const Text('Report'),
            ),
            if (member != null)
              PopupMenuItem(
                value: () => context.confirmBlock(member),
                child: Text('Block ${member.name}'),
              ),
          ],
        ],
      ),
    );
  }
}
