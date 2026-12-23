import 'package:newswire/core/core.dart';

import '../../domain/alerts.dart';
import '../../domain/archive_query.dart';
import '../../domain/article.dart';
import '../../domain/follow.dart';
import '../../domain/live_story.dart';
import '../cubits/preferences_cubit.dart';
import '../reader_context.dart';
import '../widgets/article_widgets.dart';
import '../widgets/live_badge.dart';
import '../widgets/search_filter_sheet.dart';
import 'live_page.dart';
import 'topic_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();
  ArchiveQuery _query = const ArchiveQuery();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _searchFor(String text) {
    _controller.text = text;
    setState(() => _query = _query.copyWith(text: text));
  }

  Future<void> _editFilters() async {
    final next = await context.sheet<ArchiveQuery>(
      (_) => SearchFilterSheet(query: _query),
    );
    if (next != null && mounted) setState(() => _query = next);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Search the archive')),
    body: CollectionView<Article>(
      builder: (context, items) {
        final log = context.readingLog;
        final results = _query.run(
          items,
          isRead: log.isRead,
          now: DateTime.now(),
        );
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Focus(
                    onFocusChange: (hasFocus) {
                      if (!hasFocus && results.isNotEmpty) {
                        context.read<PreferencesCubit>().rememberSearch(
                          _query.text,
                        );
                      }
                    },
                    child: SearchField(
                      controller: _controller,
                      hint: 'Words, topics or reporters',
                      onChanged: (q) =>
                          setState(() => _query = _query.copyWith(text: q)),
                    ),
                  ),
                ),
                const SizedBox(width: Gap.sm),
                IconButton.outlined(
                  tooltip: 'Filters',
                  onPressed: _editFilters,
                  icon: Badge.count(
                    count: _query.filterCount,
                    isLabelVisible: _query.filterCount > 0,
                    child: const Icon(Icons.tune_rounded),
                  ),
                ),
              ],
            ),
            if (_query.isIdle)
              _Explore(onSearch: _searchFor)
            else ...[
              const SizedBox(height: Gap.md),
              _ResultBar(
                query: _query,
                count: results.length,
                onClear: () {
                  _controller.clear();
                  setState(() => _query = const ArchiveQuery());
                },
              ),
              if (results.isEmpty)
                EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No matches',
                  message: _query.filterCount > 0
                      ? 'Your filters may be hiding stories.'
                      : 'Try a shorter word or a section name.',
                  actionLabel: _query.filterCount > 0 ? 'Clear filters' : null,
                  onAction: () =>
                      setState(() => _query = _query.clearFilters()),
                )
              else
                for (final article in results) ArticleRow(article),
            ],
          ],
        );
      },
    ),
  );
}

class _ResultBar extends StatelessWidget {
  const _ResultBar({
    required this.query,
    required this.count,
    required this.onClear,
  });

  final ArchiveQuery query;
  final int count;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final phrase = query.text.trim();
    final canAlert =
        KeywordAlert.validate(phrase, context.all<KeywordAlert>()) == null;
    return Row(
      children: [
        Expanded(
          child: Text(
            '$count found · ${query.sort.label}',
            style: context.text.labelLarge,
          ),
        ),
        if (canAlert)
          IconButton(
            tooltip: 'Alert me about this search',
            onPressed: () {
              context
                ..store<KeywordAlert>().add(
                  KeywordAlert(id: newId(), phrase: phrase),
                )
                ..toast('You will be alerted about "$phrase"');
            },
            icon: const Icon(Icons.notification_add_outlined),
          ),
        TextButton(onPressed: onClear, child: const Text('Clear')),
      ],
    );
  }
}

class _Explore extends StatelessWidget {
  const _Explore({required this.onSearch});

  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    final recent = context.prefs.recentSearches;
    final counts = <String, int>{};
    for (final a in context.all<Article>()) {
      for (final t in a.topics) {
        counts[t] = (counts[t] ?? 0) + 1;
      }
    }
    final trending = counts.keys.toList()
      ..sort((a, b) => counts[b]!.compareTo(counts[a]!));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (recent.isNotEmpty) ...[
          SectionHeader(
            'Recent searches',
            actionLabel: 'Clear',
            onAction: context.read<PreferencesCubit>().clearSearches,
          ),
          for (final text in recent)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.history_rounded),
              title: Text(text, style: context.text.bodyLarge),
              onTap: () => onSearch(text),
            ),
        ],
        const SectionHeader('Sections'),
        GridView(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220,
            mainAxisExtent: 64,
            mainAxisSpacing: Gap.sm,
            crossAxisSpacing: Gap.sm,
          ),
          children: [
            for (final c in NewsCategory.values)
              Material(
                color: c.color,
                child: InkWell(
                  onTap: () => context.push<void>(
                    TopicPage(kind: FollowKind.section, topic: c.name),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            c.label,
                            style: context.text.titleLarge?.copyWith(
                              fontSize: 17,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Icon(c.icon, color: Colors.white70),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SectionHeader('Most covered topics'),
        Wrap(
          spacing: Gap.sm,
          runSpacing: Gap.sm,
          children: [
            for (final topic in trending.take(9))
              ActionChip(
                label: Text('$topic  ${counts[topic]}'),
                onPressed: () => context.push<void>(
                  TopicPage(kind: FollowKind.topic, topic: topic),
                ),
              ),
          ],
        ),
        const SectionHeader('Rolling coverage'),
        for (final story in context.all<LiveStory>())
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(story.title),
            subtitle: Text('${story.updates.length} updates'),
            trailing: LiveBadge(isActive: story.isActive),
            onTap: () => context.push<void>(LivePage(storyId: story.id)),
          ),
      ],
    );
  }
}
