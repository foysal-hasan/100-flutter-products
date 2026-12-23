import 'package:forumly/core/core.dart';

import '../../domain/feed.dart';
import '../../domain/forum_view.dart';
import '../cubits/settings_cubit.dart';
import '../forum_scope.dart';
import '../widgets/community_badge.dart';
import '../widgets/search_filters.dart';
import '../widgets/thread_card.dart';
import 'community_page.dart';
import 'member_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key, this.communityId});

  /// Preselects a community filter.
  final String? communityId;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _text = TextEditingController();
  late ThreadQuery _query = ThreadQuery(communityId: widget.communityId);
  ThreadSort _sort = ThreadSort.top;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _setText(String text) => setState(
    () => _query = ThreadQuery(
      text: text.trim(),
      communityId: _query.communityId,
      flair: _query.flair,
      period: _query.period,
      unansweredOnly: _query.unansweredOnly,
    ),
  );

  Future<void> _openFilters(ForumView forum) async {
    final result = await context.sheet<(ThreadQuery, ThreadSort)>(
      (_) => SearchFilters(
        query: _query,
        sort: _sort,
        communities: forum.communities,
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      _query = result.$1;
      _sort = result.$2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final forum = context.watchForum();
    final isIdle = _query.text.isEmpty && _query.filterCount == 0;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 4),
          child: TextField(
            controller: _text,
            autofocus: widget.communityId == null,
            textInputAction: TextInputAction.search,
            onChanged: _setText,
            onSubmitted: context.read<SettingsCubit>().rememberSearch,
            decoration: const InputDecoration(
              hintText: 'Threads, people, communities',
            ),
          ),
        ),
        actions: [
          Badge.count(
            count: _query.filterCount,
            isLabelVisible: _query.filterCount > 0,
            offset: const Offset(-4, 4),
            child: IconButton(
              tooltip: 'Filters',
              onPressed: () => _openFilters(forum),
              icon: const Icon(Icons.tune_rounded),
            ),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: isIdle
          ? _Recent(
              onPick: (text) {
                _text.text = text;
                _setText(text);
              },
            )
          : _Results(
              forum: forum,
              query: _query,
              sort: _sort,
              onClear: () => setState(() {
                _text.clear();
                _query = const ThreadQuery();
              }),
            ),
    );
  }
}

class _Recent extends StatelessWidget {
  const _Recent({required this.onPick});

  final ValueChanged<String> onPick;

  static const _ideas = ['basil', 'dark mode', 'tests', 'winter', 'rice'];

  @override
  Widget build(BuildContext context) {
    final recent = context.select((SettingsCubit c) => c.state.recentSearches);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        if (recent.isNotEmpty) ...[
          SectionHeader(
            'Recent',
            actionLabel: 'Clear',
            onAction: context.read<SettingsCubit>().clearSearches,
          ),
          for (final text in recent)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.history_rounded),
              title: Text(text),
              onTap: () => onPick(text),
            ),
        ],
        const SectionHeader('Try searching for'),
        Wrap(
          spacing: Gap.sm,
          runSpacing: Gap.sm,
          children: [
            for (final idea in _ideas)
              ActionChip(label: Text(idea), onPressed: () => onPick(idea)),
          ],
        ),
      ],
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({
    required this.forum,
    required this.query,
    required this.sort,
    required this.onClear,
  });

  final ForumView forum;
  final ThreadQuery query;
  final ThreadSort sort;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final needle = query.text.toLowerCase();
    final showOthers = query.filterCount == 0 && needle.isNotEmpty;
    final communities = [
      if (showOthers)
        ...forum.communities.where(
          (c) => '${c.name} ${c.about}'.toLowerCase().contains(needle),
        ),
    ];
    final people = [
      if (showOthers)
        ...forum.members.where(
          (m) =>
              !forum.isBlocked(m.id) &&
              '${m.name} ${m.handle}'.toLowerCase().contains(needle),
        ),
    ];
    final threads = sortThreads(
      forum.visibleThreads.where(
        (t) => query.matches(t, now, author: context.nameOf(forum, t.authorId)),
      ),
      sort,
      now,
      replyCount: forum.replyCount,
    );
    if (communities.isEmpty && people.isEmpty && threads.isEmpty) {
      return EmptyState(
        icon: Icons.search_off_rounded,
        title: 'Nothing found',
        message: query.filterCount > 0
            ? 'Your filters may be too narrow.'
            : 'Check the spelling or try fewer words.',
        actionLabel: 'Clear search and filters',
        onAction: onClear,
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        if (communities.isNotEmpty) const SectionHeader('Communities'),
        for (final c in communities)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CommunityBadge(c, size: 40),
            title: Text(c.name),
            subtitle: Text('${Fmt.compact(c.memberCount)} members'),
            onTap: () => context.push<void>(CommunityPage(communityId: c.id)),
          ),
        if (people.isNotEmpty) const SectionHeader('People'),
        for (final m in people)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Avatar(m.name, size: 40),
            title: Text(m.name),
            subtitle: Text('@${m.handle}'),
            onTap: () => context.push<void>(MemberPage(memberId: m.id)),
          ),
        if (threads.isNotEmpty)
          SectionHeader(
            threads.length == 1 ? '1 thread' : '${threads.length} threads',
            padding: const EdgeInsets.only(top: 16, bottom: 12),
          ),
        for (final t in threads) ThreadCard(thread: t, forum: forum),
      ],
    );
  }
}
