import 'package:newswire/core/core.dart';

import '../../domain/article.dart';
import '../../domain/follow.dart';
import '../reader_context.dart';
import '../widgets/article_widgets.dart';
import 'following_page.dart';
import 'reporter_page.dart';
import 'topic_page.dart';

class ForYouPage extends StatelessWidget {
  const ForYouPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('For you'),
      actions: [
        IconButton(
          tooltip: 'Manage interests',
          onPressed: () => context.push<void>(const FollowingPage()),
          icon: const Icon(Icons.tune_rounded),
        ),
      ],
    ),
    body: CollectionView<Article>(
      builder: (context, articles) {
        final interests = context.interests;
        final feed = interests.recommend(articles, context.readingLog);
        return ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            const _InterestStrip(),
            if (feed.isEmpty)
              EmptyState(
                icon: Icons.interests_outlined,
                title: interests.isEmpty
                    ? 'Make it yours'
                    : 'Nothing matches yet',
                message:
                    'Follow sections, reporters and topics to fill this page.',
                actionLabel: 'Choose interests',
                onAction: () => context.push<void>(const FollowingPage()),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    for (final article in feed)
                      ArticleRow(article, reason: interests.reasonFor(article)),
                  ],
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _InterestStrip extends StatelessWidget {
  const _InterestStrip();

  @override
  Widget build(BuildContext context) {
    final interests = context.interests;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: Gap.xs),
      child: Row(
        spacing: Gap.sm,
        children: [
          for (final name in interests.of(FollowKind.reporter))
            ActionChip(
              avatar: Avatar(name, size: 24),
              label: Text(name),
              onPressed: () => context.push<void>(ReporterPage(name: name)),
            ),
          for (final topic in interests.of(FollowKind.topic))
            ActionChip(
              label: Text(topic),
              onPressed: () => context.push<void>(
                TopicPage(kind: FollowKind.topic, topic: topic),
              ),
            ),
          for (final section in interests.of(FollowKind.section))
            ActionChip(
              avatar: Icon(NewsCategory.values.byName(section).icon, size: 18),
              label: Text(NewsCategory.values.byName(section).label),
              onPressed: () => context.push<void>(
                TopicPage(kind: FollowKind.section, topic: section),
              ),
            ),
        ],
      ),
    );
  }
}
