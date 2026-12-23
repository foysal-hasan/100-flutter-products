import 'package:snapgrid/core/core.dart';

import '../../domain/creator.dart';
import '../../domain/feed.dart';
import '../../domain/photo.dart';
import '../../domain/post.dart';
import '../widgets/creator_tile.dart';
import '../widgets/lookups.dart';
import '../widgets/photo_grid.dart';
import '../widgets/posts_view.dart';
import 'topic_page.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final _query = TextEditingController();
  Scene? _scene;
  var _sort = ExploreSort.popular;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  bool _matches(Post post) {
    final q = _query.text.trim().toLowerCase();
    return (_scene == null || post.photos.any((p) => p.scene == _scene)) &&
        '${post.caption} ${post.place} ${context.nameOf(post.authorId)} '
                '${context.handleOf(post.authorId)}'
            .toLowerCase()
            .contains(q);
  }

  @override
  Widget build(BuildContext context) {
    final rules = context.watchRules();
    final query = _query.text.trim();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore'),
        actions: [
          PopupMenuButton<ExploreSort>(
            tooltip: 'Sort photos',
            initialValue: _sort,
            onSelected: (s) => setState(() => _sort = s),
            itemBuilder: (_) => [
              for (final sort in ExploreSort.values)
                PopupMenuItem(value: sort, child: Text(sort.label)),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                spacing: 6,
                children: [
                  Text(_sort.label, style: context.text.labelLarge),
                  const Icon(Icons.swap_vert_rounded, size: 20),
                ],
              ),
            ),
          ),
        ],
      ),
      body: PostsView(
        builder: (context, all) {
          final visible = all.where(rules.canSee).toList();
          final posts = visible.where(_matches).toList()..sort(_sort.compare);
          final people = query.isEmpty
              ? const <Creator>[]
              : context
                    .read<CreatorsCubit>()
                    .items
                    .where((c) => c.id != me && c.matches(query))
                    .where((c) => !rules.isBlocked(c.id))
                    .take(4)
                    .toList();
          return ListView(
            padding: const EdgeInsets.only(top: 4, bottom: 24),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SearchField(
                  controller: _query,
                  hint: 'People, places, #tags',
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(height: 12),
              ChoiceChips<Scene?>(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                values: const [null, ...Scene.values],
                selected: _scene,
                labelOf: (s) => s?.label ?? 'All',
                onSelected: (s) => setState(() => _scene = s),
              ),
              if (query.isEmpty && _scene == null)
                _TrendingTags(trendingTags(visible).take(6).toList())
              else
                const SizedBox(height: 14),
              for (final person in people) CreatorTile(person),
              if (posts.isEmpty && people.isEmpty)
                EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No photos found',
                  message: 'Try a place, a name or another scene.',
                  actionLabel: 'Clear filters',
                  onAction: () => setState(() {
                    _query.clear();
                    _scene = null;
                  }),
                )
              else
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: PhotoGrid(posts),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _TrendingTags extends StatelessWidget {
  const _TrendingTags(this.tags);

  final List<(String, int)> tags;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 64,
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      children: [
        for (final (tag, count) in tags)
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: InkWell(
              onTap: () => context.push<void>(TopicPage.tag(tag)),
              child: Row(
                spacing: 6,
                children: [
                  Text(
                    '#$tag',
                    style: context.text.titleSmall?.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                  Text('$count', style: context.text.labelMedium),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}
