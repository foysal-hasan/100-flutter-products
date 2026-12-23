import 'package:newswire/core/core.dart';

import '../../domain/article.dart';
import '../../domain/briefing.dart';
import '../../domain/live_story.dart';
import '../reader_context.dart';
import '../widgets/article_widgets.dart';
import '../widgets/live_badge.dart';
import 'alerts_page.dart';
import 'article_page.dart';
import 'briefing_page.dart';
import 'live_page.dart';

class FrontPage extends StatefulWidget {
  const FrontPage({super.key});

  @override
  State<FrontPage> createState() => _FrontPageState();
}

class _FrontPageState extends State<FrontPage> {
  NewsCategory? _category;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          const _Masthead(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Gap.md),
            child: ChoiceChips<NewsCategory?>(
              values: const [null, ...NewsCategory.values],
              selected: _category,
              labelOf: (c) => c?.label ?? 'Top stories',
              onSelected: (c) => setState(() => _category = c),
              padding: const EdgeInsets.symmetric(horizontal: 20),
            ),
          ),
          Expanded(
            child: CollectionView<Article>(
              builder: (context, items) {
                final articles = edition(items, category: _category);
                if (articles.isEmpty) {
                  return const EmptyState(
                    icon: Icons.newspaper,
                    title: 'No stories yet',
                  );
                }
                return RefreshIndicator(
                  onRefresh: () => Future.wait([
                    context.store<Article>().load(),
                    context.store<LiveStory>().load(),
                  ]),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    children: [
                      if (_category == null) ...[
                        const _LiveBanner(),
                        LeadStory(articles.first),
                        _BriefingCard(articles),
                        const _ContinueReading(),
                        const RuledHeader('Latest'),
                      ] else
                        LeadStory(articles.first),
                      for (final article in articles.skip(1))
                        ArticleRow(article),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

class _Masthead extends StatelessWidget {
  const _Masthead();

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final unseen = context.alerts.where(prefs.isUnseen).length;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.only(top: Gap.sm, bottom: 6),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: context.colors.onSurface, width: 2),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Newswire', style: context.text.displaySmall),
                Text(
                  Fmt.pattern('EEEE, d MMMM y', DateTime.now()),
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Alerts',
            onPressed: () => context.push<void>(const AlertsPage()),
            icon: Badge.count(
              count: unseen,
              isLabelVisible: unseen > 0,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveBanner extends StatelessWidget {
  const _LiveBanner();

  @override
  Widget build(BuildContext context) {
    final story = context.all<LiveStory>().where((s) => s.isActive).firstOrNull;
    if (story == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.lg),
      child: AppCard(
        padding: const EdgeInsets.all(Gap.md),
        onTap: () => context.push<void>(LivePage(storyId: story.id)),
        child: Row(
          children: [
            const LiveBadge(isActive: true),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(story.title, style: context.text.titleSmall),
                  Text(
                    story.timeline().first.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}

class _BriefingCard extends StatelessWidget {
  const _BriefingCard(this.articles);

  final List<Article> articles;

  @override
  Widget build(BuildContext context) {
    final stories = dailyBriefing(
      articles,
      context.interests,
      size: context.prefs.briefingSize,
      now: DateTime.now(),
    );
    if (stories.isEmpty) return const SizedBox.shrink();
    final hour = DateTime.now().hour;
    final part = hour < 12
        ? 'morning'
        : hour < 18
        ? 'afternoon'
        : 'evening';
    final onCard = context.colors.onTertiary;
    return Padding(
      padding: const EdgeInsets.only(top: Gap.lg),
      child: AppCard(
        color: context.colors.tertiary,
        onTap: () => context.push<void>(BriefingPage(stories: stories)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your $part briefing',
              style: context.text.titleLarge?.copyWith(color: onCard),
            ),
            const SizedBox(height: Gap.xs),
            Text(
              '${stories.length} stories in two minutes, chosen across sections',
              style: context.text.bodyMedium?.copyWith(
                color: onCard.withValues(alpha: .82),
              ),
            ),
            const SizedBox(height: Gap.md),
            Row(
              children: [
                for (final story in stories)
                  Padding(
                    padding: const EdgeInsets.only(right: Gap.md),
                    child: Icon(story.category.icon, size: 20, color: onCard),
                  ),
                const Spacer(),
                Text(
                  'Start',
                  style: context.text.labelLarge?.copyWith(color: onCard),
                ),
                Icon(Icons.arrow_forward_rounded, size: 18, color: onCard),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ContinueReading extends StatelessWidget {
  const _ContinueReading();

  @override
  Widget build(BuildContext context) {
    final log = context.readingLog;
    final unfinished = log.unfinished;
    if (unfinished.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const RuledHeader('Continue reading'),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            spacing: Gap.md,
            children: [
              for (final article in unfinished)
                SizedBox(
                  width: 250,
                  height: 112,
                  child: AppCard(
                    padding: const EdgeInsets.all(Gap.md),
                    onTap: () =>
                        context.push<void>(ArticlePage(articleId: article.id)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            article.headline,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleLarge?.copyWith(
                              fontSize: 16,
                              height: 1.25,
                            ),
                          ),
                        ),
                        Text(
                          '${(log.progressOf(article.id) * 100).round()}% read',
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        LinearProgressIndicator(
                          value: log.progressOf(article.id),
                          minHeight: 4,
                          backgroundColor: context.colors.outlineVariant,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
