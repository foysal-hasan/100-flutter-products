import 'package:forumly/core/core.dart';

import '../../domain/feed.dart';
import '../../domain/forum.dart';
import '../../domain/forum_view.dart';
import '../../domain/rules.dart';
import '../cubits/settings_cubit.dart';
import '../forum_actions.dart';
import '../forum_scope.dart';
import '../widgets/community_badge.dart';
import '../widgets/mention_text.dart';
import '../widgets/reply_composer.dart';
import '../widgets/reply_tile.dart';
import '../widgets/thread_card.dart';
import '../widgets/thread_menu.dart';
import '../widgets/vote_control.dart';
import 'community_page.dart';
import 'member_page.dart';

class ThreadPage extends StatefulWidget {
  const ThreadPage({super.key, required this.threadId});

  final String threadId;

  @override
  State<ThreadPage> createState() => _ThreadPageState();
}

class _ThreadPageState extends State<ThreadPage> {
  late ReplySort _sort = context.read<SettingsCubit>().state.replySort;
  final _collapsed = <String>{};
  Reply? _replyingTo;
  Reply? _editing;

  void _toggle(String id) => setState(
    () => _collapsed.contains(id) ? _collapsed.remove(id) : _collapsed.add(id),
  );

  void _send(String body) {
    final cubit = context.read<CollectionCubit<Reply>>();
    final now = DateTime.now();
    if (_editing case final current?) {
      cubit.update(
        current.copyWith(
          body: body,
          editedAt: editMark(current.createdAt, now),
        ),
      );
    } else {
      cubit.add(
        Reply(
          id: newId(),
          threadId: widget.threadId,
          parentId: _replyingTo?.id,
          authorId: context.meId,
          body: body,
          createdAt: now,
          vote: 1,
        ),
      );
    }
    setState(() {
      _replyingTo = null;
      _editing = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final forum = context.watchForum();
    final thread = forum.thread(widget.threadId);
    if (thread == null || forum.isReported(thread.id)) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.visibility_off_rounded,
          title: thread == null ? 'Thread not found' : 'You reported this',
          message: thread == null
              ? 'It may have been deleted.'
              : 'It stays hidden for you while moderators take a look.',
        ),
      );
    }
    final closed = replyProblem(thread, DateTime.now());
    final nodes = flattenReplies(
      forum.repliesOf(thread.id),
      sort: _sort,
      answerId: thread.answerId,
      collapsed: _collapsed,
    );
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: thread.saved ? 'Remove from saved' : 'Save',
            onPressed: () => context.toggleSaved(thread),
            icon: Icon(
              thread.saved
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
            ),
          ),
          ThreadMenu(thread: thread, forum: forum),
          const SizedBox(width: Gap.xs),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                _ThreadBody(thread: thread, forum: forum),
                const SizedBox(height: Gap.md),
                _RepliesHeader(
                  count: forum.replyCount(thread.id),
                  sort: _sort,
                  onSort: (s) => setState(() => _sort = s),
                ),
                if (nodes.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: Gap.xl),
                    child: Text(
                      'No replies yet. Yours can be the first.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                for (final node in nodes)
                  ReplyTile(
                    key: ValueKey(node.reply.id),
                    node: node,
                    thread: thread,
                    forum: forum,
                    onToggle: () => _toggle(node.reply.id),
                    onReply: closed != null
                        ? null
                        : (r) => setState(() {
                            _replyingTo = r;
                            _editing = null;
                          }),
                    onEdit: (r) => setState(() {
                      _editing = r;
                      _replyingTo = null;
                    }),
                  ),
              ],
            ),
          ),
          if (closed == null)
            ReplyComposer(
              key: ValueKey((_replyingTo?.id, _editing?.id)),
              initialText: _editing?.body,
              banner: _editing != null
                  ? 'Editing your reply'
                  : _replyingTo == null
                  ? null
                  : 'Replying to ${context.nameOf(forum, _replyingTo!.authorId)}',
              onCancel: () => setState(() {
                _replyingTo = null;
                _editing = null;
              }),
              onSend: _send,
            )
          else
            ClosedBar(closed),
        ],
      ),
    );
  }
}

class _ThreadBody extends StatelessWidget {
  const _ThreadBody({required this.thread, required this.forum});

  final ForumThread thread;
  final ForumView forum;

  @override
  Widget build(BuildContext context) {
    final community = forum.community(thread.communityId);
    final author = context.nameOf(forum, thread.authorId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (community != null)
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () =>
                context.push<void>(CommunityPage(communityId: community.id)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CommunityBadge(community, size: 24),
                  const SizedBox(width: Gap.sm),
                  Text(community.name, style: context.text.labelLarge),
                  const Icon(Icons.chevron_right_rounded, size: 18),
                ],
              ),
            ),
          ),
        const SizedBox(height: Gap.sm),
        Text(thread.title, style: context.text.headlineSmall),
        const SizedBox(height: Gap.md),
        InkWell(
          onTap: () =>
              context.push<void>(MemberPage(memberId: thread.authorId)),
          child: Row(
            children: [
              Avatar(author, size: 32),
              const SizedBox(width: Gap.sm),
              Expanded(
                child: Text(
                  '$author · ${Fmt.ago(thread.createdAt)}${thread.editedAt == null ? '' : ' · edited'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
              FlairLabel(thread),
            ],
          ),
        ),
        const SizedBox(height: Gap.lg),
        MentionText(
          thread.body,
          forum: forum,
          style: context.text.bodyLarge?.copyWith(height: 1.55),
        ),
        const SizedBox(height: Gap.lg),
        VoteControl(
          score: thread.score,
          vote: thread.vote,
          onVote: isArchived(thread, DateTime.now())
              ? null
              : (direction) => context.voteThread(thread, direction),
        ),
      ],
    );
  }
}

class _RepliesHeader extends StatelessWidget {
  const _RepliesHeader({
    required this.count,
    required this.sort,
    required this.onSort,
  });

  final int count;
  final ReplySort sort;
  final ValueChanged<ReplySort> onSort;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text('Replies ($count)', style: context.text.titleMedium),
      ),
      PopupMenuButton<ReplySort>(
        tooltip: 'Sort replies',
        initialValue: sort,
        onSelected: onSort,
        itemBuilder: (_) => [
          for (final s in ReplySort.values)
            PopupMenuItem(value: s, child: Text(s.label)),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Text(sort.label, style: context.text.labelLarge),
              const Icon(Icons.expand_more_rounded, size: 20),
            ],
          ),
        ),
      ),
    ],
  );
}
