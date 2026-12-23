import 'package:newswire/core/core.dart';

import '../../domain/article.dart';
import '../../domain/follow.dart';
import '../reader_context.dart';
import '../widgets/article_widgets.dart';
import '../widgets/follow_button.dart';

/// Every story of a section or topic.
class TopicPage extends StatelessWidget {
  const TopicPage({super.key, required this.kind, required this.topic});

  final FollowKind kind;

  /// Section name or topic title.
  final String topic;

  @override
  Widget build(BuildContext context) {
    final isTopic = kind == FollowKind.topic;
    final stories = edition(context.all<Article>())
        .where(
          (a) => isTopic ? a.topics.contains(topic) : a.category.name == topic,
        )
        .toList();
    final title = isTopic ? topic : NewsCategory.values.byName(topic).label;
    final isMuted = context.interests.follows(FollowKind.muted, topic);
    final reporters = {for (final a in stories) a.author};
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (isTopic)
            IconButton(
              tooltip: isMuted ? 'Unmute topic' : 'Mute topic',
              onPressed: () {
                context
                  ..toggleFollow(FollowKind.muted, topic)
                  ..toast(
                    isMuted
                        ? '$topic can appear in your feed again'
                        : '$topic is hidden from your feed and briefing',
                  );
              },
              icon: Icon(
                isMuted
                    ? Icons.visibility_off_rounded
                    : Icons.visibility_off_outlined,
                color: isMuted ? context.colors.primary : null,
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: context.text.displaySmall)),
              if (!isMuted) FollowButton(kind: kind, topic: topic),
            ],
          ),
          const SizedBox(height: Gap.xs),
          Text(
            isMuted
                ? 'Muted: hidden from For you, briefings and alerts'
                : '${stories.length} stories by ${reporters.length} reporters',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.md),
          Divider(color: context.colors.onSurface, thickness: 2),
          if (stories.isEmpty)
            const EmptyState(
              icon: Icons.newspaper_rounded,
              title: 'No stories yet',
            )
          else ...[
            const SizedBox(height: Gap.lg),
            LeadStory(stories.first),
            for (final story in stories.skip(1)) ArticleRow(story),
          ],
        ],
      ),
    );
  }
}
