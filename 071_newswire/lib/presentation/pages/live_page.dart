import 'package:newswire/core/core.dart';

import '../../domain/follow.dart';
import '../../domain/live_story.dart';
import '../reader_context.dart';
import '../widgets/live_badge.dart';
import 'article_page.dart';

class LivePage extends StatefulWidget {
  const LivePage({super.key, required this.storyId});

  final String storyId;

  @override
  State<LivePage> createState() => _LivePageState();
}

class _LivePageState extends State<LivePage> {
  bool _keyOnly = false;

  @override
  Widget build(BuildContext context) {
    final story = context.watch<CollectionCubit<LiveStory>>().byId(
      widget.storyId,
    );
    if (story == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.sensors_off_rounded,
          title: 'Coverage unavailable',
        ),
      );
    }
    final updates = story.timeline(keyOnly: _keyOnly);
    final isFollowing = context.interests.follows(FollowKind.live, story.id);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: isFollowing ? 'Stop alerts' : 'Alert me to key moments',
            onPressed: () {
              context
                ..toggleFollow(FollowKind.live, story.id)
                ..toast(
                  isFollowing
                      ? 'Alerts for this story are off'
                      : 'Key moments will appear in your alerts',
                );
            },
            icon: Icon(
              isFollowing
                  ? Icons.notifications_active_rounded
                  : Icons.notification_add_outlined,
              color: isFollowing ? context.colors.primary : null,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Row(
            children: [
              LiveBadge(isActive: story.isActive),
              const SizedBox(width: Gap.sm),
              Expanded(
                child: Text(
                  'Updated ${Fmt.ago(story.timeline().first.at)}',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.sm),
          Text(story.title, style: context.text.headlineLarge),
          const SizedBox(height: Gap.sm),
          Text(story.summary, style: context.text.bodyLarge),
          if (story.articleId != null) ...[
            const SizedBox(height: Gap.lg),
            OutlinedButton.icon(
              onPressed: () =>
                  context.push<void>(ArticlePage(articleId: story.articleId!)),
              icon: const Icon(Icons.article_outlined),
              label: const Text('Read the full report'),
            ),
          ],
          const SizedBox(height: Gap.lg),
          ChoiceChips<bool>(
            values: const [false, true],
            selected: _keyOnly,
            labelOf: (keyOnly) => keyOnly ? 'Key moments' : 'All updates',
            onSelected: (v) => setState(() => _keyOnly = v),
          ),
          const SizedBox(height: Gap.lg),
          for (final (i, update) in updates.indexed)
            _TimelineEntry(update, isLast: i == updates.length - 1),
        ],
      ),
    );
  }
}

class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry(this.update, {required this.isLast});

  final LiveUpdate update;
  final bool isLast;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 20,
          child: Column(
            children: [
              const SizedBox(height: 4),
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: update.isKey ? context.colors.primary : null,
                  border: Border.all(
                    color: update.isKey
                        ? context.colors.primary
                        : context.colors.outline,
                    width: 2,
                  ),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: context.colors.outlineVariant,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: Gap.md),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: Gap.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${Fmt.time(update.at)} · ${Fmt.ago(update.at)}',
                  style: context.text.labelMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  update.title,
                  style: context.text.titleLarge?.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 4),
                Text(update.body, style: context.text.bodyLarge),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
