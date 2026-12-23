import 'package:forumly/core/core.dart';

import '../../domain/feed.dart';
import '../../domain/forum.dart';
import '../../domain/forum_view.dart';
import '../../domain/moderation.dart';
import '../../domain/rules.dart';
import '../forum_actions.dart';
import '../forum_scope.dart';
import '../pages/member_page.dart';
import 'mention_text.dart';
import 'report_sheet.dart';
import 'vote_control.dart';

enum _ReplyAction { accept, edit, delete, report, block }

class ReplyTile extends StatelessWidget {
  const ReplyTile({
    super.key,
    required this.node,
    required this.thread,
    required this.forum,
    required this.onReply,
    required this.onEdit,
    required this.onToggle,
  });

  final ReplyNode node;
  final ForumThread thread;
  final ForumView forum;

  /// Null when the thread is closed.
  final ValueChanged<Reply>? onReply;
  final ValueChanged<Reply> onEdit;

  /// Collapses or expands the branch below this reply.
  final VoidCallback onToggle;

  String? get _placeholder => node.reply.deleted
      ? 'Deleted by the author'
      : node.reply.removed
      ? 'Removed by moderators'
      : forum.isBlocked(node.reply.authorId)
      ? 'Reply from someone you blocked'
      : forum.isReported(node.reply.id)
      ? 'You reported this reply'
      : null;

  @override
  Widget build(BuildContext context) {
    final isAnswer = thread.answerId == node.reply.id;
    return Padding(
      padding: EdgeInsets.only(left: 14.0 * node.depth.clamp(0, 5)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isAnswer
              ? const Color(0xFF16A34A).withValues(alpha: 0.08)
              : null,
          border: Border(
            left: BorderSide(
              width: 2,
              color: isAnswer
                  ? const Color(0xFF16A34A)
                  : context.colors.primary.withValues(
                      alpha: node.depth == 0 ? 0.55 : 0.2,
                    ),
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 0, 10),
          child: _placeholder == null
              ? _content(context, isAnswer: isAnswer)
              : Text(
                  _placeholder!,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                    fontStyle: FontStyle.italic,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, {required bool isAnswer}) {
    final reply = node.reply;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isAnswer)
          const Padding(
            padding: EdgeInsets.only(bottom: 6),
            child: Pill(
              'Accepted answer',
              icon: Icons.check_circle_rounded,
              color: Color(0xFF16A34A),
            ),
          ),
        _ReplyHeader(
          reply: reply,
          name: context.nameOf(forum, reply.authorId),
          isAsker: reply.authorId == thread.authorId,
          onToggle: onToggle,
        ),
        const SizedBox(height: 4),
        MentionText(
          reply.body,
          forum: forum,
          style: context.text.bodyMedium?.copyWith(height: 1.45),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            VoteControl(
              score: reply.score,
              vote: reply.vote,
              onVote: isArchived(thread, DateTime.now())
                  ? null
                  : (direction) =>
                        context.read<CollectionCubit<Reply>>().update(
                          reply.copyWith(vote: nextVote(reply.vote, direction)),
                        ),
            ),
            if (onReply != null)
              TextButton(
                onPressed: () => onReply!(reply),
                child: const Text('Reply'),
              ),
            if (node.hiddenChildren > 0)
              Flexible(
                child: TextButton(
                  onPressed: onToggle,
                  child: Text(
                    '+${node.hiddenChildren} more',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            const Spacer(),
            _ReplyMenu(
              reply: reply,
              thread: thread,
              forum: forum,
              onEdit: () => onEdit(reply),
            ),
          ],
        ),
      ],
    );
  }
}

class _ReplyHeader extends StatelessWidget {
  const _ReplyHeader({
    required this.reply,
    required this.name,
    required this.isAsker,
    required this.onToggle,
  });

  final Reply reply;
  final String name;
  final bool isAsker;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onToggle,
    child: Row(
      children: [
        GestureDetector(
          onTap: () => context.push<void>(MemberPage(memberId: reply.authorId)),
          child: Avatar(name, size: 24),
        ),
        const SizedBox(width: Gap.sm),
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.labelLarge,
          ),
        ),
        if (isAsker)
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Text(
              'OP',
              style: context.text.labelSmall?.copyWith(
                color: context.colors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        Text(
          '  ${Fmt.ago(reply.createdAt)}${reply.editedAt == null ? '' : ' · edited'}',
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}

class _ReplyMenu extends StatelessWidget {
  const _ReplyMenu({
    required this.reply,
    required this.thread,
    required this.forum,
    required this.onEdit,
  });

  final Reply reply;
  final ForumThread thread;
  final ForumView forum;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final isMine = reply.authorId == forum.meId;
    final member = forum.member(reply.authorId);
    final canAccept =
        thread.authorId == forum.meId &&
        thread.flair == Flair.question &&
        !isMine;
    return PopupMenuButton<_ReplyAction>(
      tooltip: 'Reply options',
      icon: Icon(
        Icons.more_horiz_rounded,
        size: 20,
        color: context.colors.onSurfaceVariant,
      ),
      onSelected: (action) {
        switch (action) {
          case _ReplyAction.accept:
            context.acceptAnswer(thread, reply);
          case _ReplyAction.edit:
            onEdit();
          case _ReplyAction.delete:
            context.deleteReply(reply);
          case _ReplyAction.report:
            showReportSheet(
              context,
              target: ReportTarget.reply,
              targetId: reply.id,
              communityId: thread.communityId,
            );
          case _ReplyAction.block:
            context.confirmBlock(member!);
        }
      },
      itemBuilder: (_) => [
        if (canAccept)
          PopupMenuItem(
            value: _ReplyAction.accept,
            child: Text(
              thread.answerId == reply.id ? 'Unmark answer' : 'Accept answer',
            ),
          ),
        if (isMine) ...[
          const PopupMenuItem(value: _ReplyAction.edit, child: Text('Edit')),
          const PopupMenuItem(
            value: _ReplyAction.delete,
            child: Text('Delete'),
          ),
        ] else ...[
          const PopupMenuItem(
            value: _ReplyAction.report,
            child: Text('Report'),
          ),
          if (member != null)
            PopupMenuItem(
              value: _ReplyAction.block,
              child: Text('Block ${member.name}'),
            ),
        ],
      ],
    );
  }
}
