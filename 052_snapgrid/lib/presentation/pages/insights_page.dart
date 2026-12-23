import 'package:snapgrid/core/core.dart';

import '../../domain/creator.dart';
import '../../domain/insights.dart';
import '../../domain/post.dart';
import '../widgets/lookups.dart';
import '../widgets/photo_view.dart';
import '../widgets/posts_view.dart';
import 'post_page.dart';
import 'topic_page.dart';

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _fullWeekdays = [
  'Mondays',
  'Tuesdays',
  'Wednesdays',
  'Thursdays',
  'Fridays',
  'Saturdays',
  'Sundays',
];

/// How the user's own posts are doing.
class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  var _days = 30;

  @override
  Widget build(BuildContext context) {
    final creators = context.watch<CreatorsCubit>().items;
    return Scaffold(
      appBar: AppBar(title: const Text('Insights')),
      body: PostsView(
        builder: (context, posts) {
          final data = Insights.of(
            posts: posts,
            creators: creators,
            followers:
                (creators.where((c) => c.id == me).firstOrNull?.followers ??
                    0) +
                creators.where((c) => c.followsMeSince != null).length,
            days: _days,
            now: DateTime.now(),
          );
          final best = data.bestWeekday;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: [
              ChoiceChips<int>(
                values: const [7, 30, 90],
                selected: _days,
                labelOf: (d) => 'Last $d days',
                onSelected: (d) => setState(() => _days = d),
              ),
              const SizedBox(height: 16),
              if (best == null)
                const EmptyState(
                  icon: Icons.insights_rounded,
                  title: 'No posts in this period',
                  message: 'Pick a longer period or share something new.',
                )
              else ...[
                Row(
                  spacing: 10,
                  children: [
                    for (final (label, value, icon) in [
                      ('Likes', data.likes, Icons.favorite_rounded),
                      ('Comments', data.comments, Icons.mode_comment_rounded),
                      (
                        'New followers',
                        data.newFollowers,
                        Icons.person_add_rounded,
                      ),
                    ])
                      Expanded(
                        child: StatTile(
                          label: label,
                          value: Fmt.compact(value),
                          icon: icon,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_fullWeekdays[best]} work best',
                        style: context.text.titleLarge,
                      ),
                      Text(
                        'Average likes per post by weekday',
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      BarChart(
                        highlight: best,
                        format: (v) => v == 0 ? '' : Fmt.compact(v.round()),
                        points: [
                          for (final (i, value) in data.byWeekday.indexed)
                            ChartPoint(_weekdays[i], value),
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 14, 4, 0),
                  child: Text(
                    '${Fmt.percent(data.engagement, decimals: 1)} of your '
                    'followers like or comment on a typical post.',
                    style: context.text.bodyMedium,
                  ),
                ),
                const SectionHeader('Top posts'),
                for (final (i, post) in data.top.take(3).indexed)
                  _TopPost(rank: i + 1, post: post),
                if (data.tags.isNotEmpty) const SectionHeader('Tags that work'),
                for (final (tag, average) in data.tags.take(5))
                  _TagBar(
                    tag: tag,
                    average: average,
                    share: average / data.tags.first.$2,
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _TopPost extends StatelessWidget {
  const _TopPost({required this.rank, required this.post});

  final int rank;
  final Post post;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push<void>(PostPage(id: post.id)),
    borderRadius: BorderRadius.circular(16),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox.square(
              dimension: 64,
              child: PhotoView(post.photos.first),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  post.caption.isEmpty ? 'No caption' : post.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                Text(
                  '${Fmt.number(post.likes)} likes, '
                  '${post.comments.length} comments',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text('$rank', style: context.text.titleLarge),
        ],
      ),
    ),
  );
}

class _TagBar extends StatelessWidget {
  const _TagBar({
    required this.tag,
    required this.average,
    required this.share,
  });

  final String tag;
  final double average;
  final double share;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push<void>(TopicPage.tag(tag)),
    borderRadius: BorderRadius.circular(12),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        spacing: 6,
        children: [
          Row(
            children: [
              Expanded(child: Text('#$tag', style: context.text.titleSmall)),
              Text(
                '${Fmt.number(average.round())} likes on average',
                style: context.text.bodySmall,
              ),
            ],
          ),
          LinearProgressIndicator(
            value: share.isFinite ? share : 0,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
            color: context.colors.tertiary,
            backgroundColor: context.colors.outlineVariant,
          ),
        ],
      ),
    ),
  );
}
