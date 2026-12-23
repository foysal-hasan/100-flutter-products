import 'package:forumly/core/core.dart';

import '../../domain/feed.dart';
import '../../domain/forum.dart';
import '../../domain/forum_view.dart';
import '../../domain/moderation.dart';
import '../forum_scope.dart';
import '../widgets/community_badge.dart';
import '../widgets/thread_card.dart';
import 'compose_page.dart';
import 'edit_community_page.dart';
import 'member_page.dart';
import 'moderation_page.dart';
import 'search_page.dart';

class CommunityPage extends StatefulWidget {
  const CommunityPage({super.key, required this.communityId});

  final String communityId;

  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  ThreadSort _sort = ThreadSort.hot;
  Flair? _flair;

  @override
  Widget build(BuildContext context) {
    final forum = context.watchForum();
    final community = forum.community(widget.communityId);
    if (community == null) return const Scaffold();
    final threads = sortThreads(
      forum.visibleThreads.where(
        (t) =>
            t.communityId == community.id &&
            (_flair == null || t.flair == _flair),
      ),
      _sort,
      DateTime.now(),
      replyCount: forum.replyCount,
      pinnedFirst: true,
    );
    final queue = moderationQueue(forum.reports, [community], forum.meId);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Search ${community.name}',
            onPressed: () =>
                context.push<void>(SearchPage(communityId: community.id)),
            icon: const Icon(Icons.search_rounded),
          ),
          if (community.isModerator(forum.meId))
            IconButton(
              tooltip: 'Edit community',
              onPressed: () =>
                  context.push<void>(EditCommunityPage(editing: community)),
              icon: const Icon(Icons.edit_outlined),
            ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'compose_${community.id}',
        onPressed: () =>
            context.push<void>(ComposePage(communityId: community.id)),
        icon: const Icon(Icons.edit_rounded),
        label: const Text('Post here'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        children: [
          _Header(community),
          if (queue.isNotEmpty) ...[
            const SizedBox(height: Gap.md),
            AppCard(
              color: context.colors.error.withValues(alpha: 0.08),
              onTap: () => context.push<void>(const ModerationPage()),
              child: Row(
                children: [
                  Icon(Icons.gavel_rounded, color: context.colors.error),
                  const SizedBox(width: Gap.md),
                  Expanded(
                    child: Text(
                      queue.length == 1
                          ? '1 post is waiting for review'
                          : '${queue.length} posts are waiting for review',
                      style: context.text.titleSmall,
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ],
          const SizedBox(height: Gap.md),
          _About(community: community, forum: forum),
          const SizedBox(height: Gap.lg),
          SegmentedButton<ThreadSort>(
            showSelectedIcon: false,
            segments: [
              for (final s in ThreadSort.values.take(3))
                ButtonSegment(value: s, label: Text(s.label)),
            ],
            selected: {_sort},
            onSelectionChanged: (s) => setState(() => _sort = s.first),
          ),
          const SizedBox(height: Gap.md),
          ChoiceChips<Flair?>(
            values: const [null, ...Flair.values],
            selected: _flair,
            labelOf: (f) => f?.label ?? 'All',
            onSelected: (f) => setState(() => _flair = f),
          ),
          const SizedBox(height: Gap.md),
          if (threads.isEmpty)
            EmptyState(
              icon: Icons.forum_outlined,
              title: _flair == null
                  ? 'No threads yet'
                  : 'Nothing with this flair',
              message: 'Be the one who starts the conversation.',
              actionLabel: _flair == null ? null : 'Show all',
              onAction: () => setState(() => _flair = null),
            ),
          for (final t in threads)
            ThreadCard(
              key: ValueKey(t.id),
              thread: t,
              forum: forum,
              showCommunity: false,
            ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.community);

  final Community community;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      CommunityBadge(community, size: 60),
      const SizedBox(width: Gap.lg),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              community.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.text.headlineSmall,
            ),
            Text(
              '${Fmt.number(community.memberCount)} members',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(width: Gap.sm),
      JoinButton(community),
    ],
  );
}

class _About extends StatelessWidget {
  const _About({required this.community, required this.forum});

  final Community community;
  final ForumView forum;

  @override
  Widget build(BuildContext context) => Card(
    child: Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        title: Text(community.about, style: context.text.bodyMedium),
        subtitle: Text(
          'Rules and moderators',
          style: context.text.labelMedium?.copyWith(
            color: context.colors.primary,
          ),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, rule) in community.rules.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 24,
                    child: Text(
                      '${i + 1}',
                      style: context.text.titleSmall?.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                  ),
                  Expanded(child: Text(rule)),
                ],
              ),
            ),
          const Divider(height: 20),
          Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.sm,
            children: [
              for (final id in community.moderatorIds)
                ActionChip(
                  avatar: Avatar(context.nameOf(forum, id), size: 24),
                  label: Text(context.nameOf(forum, id)),
                  onPressed: () => context.push<void>(MemberPage(memberId: id)),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}
