import 'package:forumly/core/core.dart';

import '../../domain/forum.dart';
import '../../domain/forum_view.dart';
import '../cubits/settings_cubit.dart';
import '../forum_actions.dart';
import '../forum_scope.dart';
import '../pages/thread_page.dart';
import 'community_badge.dart';
import 'vote_control.dart';

class ThreadCard extends StatelessWidget {
  const ThreadCard({
    super.key,
    required this.thread,
    required this.forum,
    this.showCommunity = true,
  });

  final ForumThread thread;
  final ForumView forum;
  final bool showCommunity;

  @override
  Widget build(BuildContext context) {
    final compact = context.select((SettingsCubit c) => c.state.compact);
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
        onTap: () => context.push<void>(ThreadPage(threadId: thread.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _Byline(
                thread: thread,
                community: showCommunity
                    ? forum.community(thread.communityId)
                    : null,
                author: context.nameOf(forum, thread.authorId),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                thread.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
            ),
            if (!compact) ...[
              const SizedBox(height: Gap.xs),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  thread.body.replaceAll('\n\n', ' '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                VoteControl(
                  score: thread.score,
                  vote: thread.vote,
                  onVote: thread.removed
                      ? null
                      : (direction) => context.voteThread(thread, direction),
                ),
                const SizedBox(width: Gap.md),
                Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 16,
                  color: context.colors.onSurfaceVariant,
                ),
                const SizedBox(width: 5),
                Text('${forum.replyCount(thread.id)}', style: muted),
                const SizedBox(width: Gap.md),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FlairLabel(thread),
                  ),
                ),
                IconButton(
                  tooltip: thread.saved ? 'Remove from saved' : 'Save',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => context.toggleSaved(thread),
                  icon: Icon(
                    thread.saved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    size: 20,
                    color: thread.saved
                        ? context.colors.primary
                        : context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Byline extends StatelessWidget {
  const _Byline({
    required this.thread,
    required this.community,
    required this.author,
  });

  final ForumThread thread;
  final Community? community;
  final String author;

  @override
  Widget build(BuildContext context) {
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Row(
      children: [
        if (community case final c?) ...[
          CommunityBadge(c, size: 22),
          const SizedBox(width: Gap.sm),
        ] else ...[
          Avatar(author, size: 22),
          const SizedBox(width: Gap.sm),
        ],
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                if (community case final c?)
                  TextSpan(
                    text: c.name,
                    style: context.text.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                TextSpan(
                  text:
                      '${community == null ? '' : '  '}$author · ${Fmt.ago(thread.createdAt)}',
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: muted,
          ),
        ),
        if (thread.pinned)
          Tooltip(
            message: 'Pinned',
            child: Icon(
              Icons.push_pin_rounded,
              size: 15,
              color: context.colors.primary,
            ),
          ),
        if (thread.locked)
          Tooltip(
            message: 'Locked',
            child: Icon(
              Icons.lock_rounded,
              size: 15,
              color: context.colors.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

/// Flair of a thread, or its state when removed or answered.
class FlairLabel extends StatelessWidget {
  const FlairLabel(this.thread, {super.key});

  final ForumThread thread;

  @override
  Widget build(BuildContext context) {
    if (thread.removed) {
      return Pill(
        'Removed',
        icon: Icons.block_rounded,
        color: context.colors.error,
      );
    }
    if (thread.answerId != null) {
      return const Pill(
        'Answered',
        icon: Icons.check_circle_rounded,
        color: Color(0xFF16A34A),
      );
    }
    final flair = thread.flair;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Pill(
      flair.label,
      icon: flair.icon,
      color: isDark ? Color.lerp(flair.color, Colors.white, 0.4) : flair.color,
    );
  }
}
