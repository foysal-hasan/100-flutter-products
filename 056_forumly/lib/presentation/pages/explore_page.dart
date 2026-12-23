import 'package:forumly/core/core.dart';

import '../../domain/forum.dart';
import '../../domain/forum_view.dart';
import '../forum_scope.dart';
import '../widgets/community_badge.dart';
import 'community_page.dart';
import 'edit_community_page.dart';

enum _Order { popular, active, newest }

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final _search = TextEditingController();
  _Order _order = _Order.popular;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Community> _visible(ForumView forum) {
    final needle = _search.text.trim().toLowerCase();
    int activity(Community c) =>
        forum.visibleThreads.where((t) => t.communityId == c.id).length;
    return forum.communities
        .where((c) => '${c.name} ${c.about}'.toLowerCase().contains(needle))
        .toList()
      ..sort(
        (a, b) => switch (_order) {
          _Order.popular => b.memberCount.compareTo(a.memberCount),
          _Order.active => activity(b).compareTo(activity(a)),
          _Order.newest => b.createdAt.compareTo(a.createdAt),
        },
      );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Communities'),
      actions: [
        IconButton(
          tooltip: 'Start a community',
          onPressed: () => context.push<void>(const EditCommunityPage()),
          icon: const Icon(Icons.add_circle_outline_rounded),
        ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: CollectionView<Community>(
      builder: (context, _) {
        final forum = context.watchForum();
        final visible = _visible(forum);
        final joined = visible.where((c) => c.joined).toList();
        final others = visible.where((c) => !c.joined).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            SearchField(
              controller: _search,
              hint: 'Find a community',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: Gap.md),
            ChoiceChips<_Order>(
              values: _Order.values,
              selected: _order,
              labelOf: (o) => switch (o) {
                _Order.popular => 'Most members',
                _Order.active => 'Most active',
                _Order.newest => 'Newest',
              },
              onSelected: (o) => setState(() => _order = o),
            ),
            if (visible.isEmpty)
              EmptyState(
                icon: Icons.travel_explore_rounded,
                title: 'No community matches',
                message: 'Start "${_search.text.trim()}" yourself?',
                actionLabel: 'Clear search',
                onAction: () => setState(_search.clear),
              ),
            if (joined.isNotEmpty) ...[
              SectionHeader('Yours (${joined.length})'),
              for (final c in joined) _CommunityRow(c, forum: forum),
            ],
            if (others.isNotEmpty) ...[
              const SectionHeader('Discover'),
              for (final c in others) _CommunityRow(c, forum: forum),
            ],
          ],
        );
      },
    ),
  );
}

class _CommunityRow extends StatelessWidget {
  const _CommunityRow(this.community, {required this.forum});

  final Community community;
  final ForumView forum;

  @override
  Widget build(BuildContext context) {
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        onTap: () =>
            context.push<void>(CommunityPage(communityId: community.id)),
        child: Row(
          children: [
            CommunityBadge(community, size: 48),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    community.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium,
                  ),
                  Text(
                    community.about,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${Fmt.compact(community.memberCount)} members'
                    '${community.isModerator(forum.meId) ? ' · You moderate' : ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                ],
              ),
            ),
            const SizedBox(width: Gap.sm),
            JoinButton(community),
          ],
        ),
      ),
    );
  }
}
