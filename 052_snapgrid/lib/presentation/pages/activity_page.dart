import 'package:snapgrid/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/creator.dart';
import '../../domain/post.dart';
import '../cubits/posts_cubit.dart';
import '../cubits/snap_settings_cubit.dart';
import '../safety/safety_cubit.dart';
import '../widgets/creator_tile.dart';
import '../widgets/lookups.dart';
import '../widgets/photo_view.dart';
import 'creator_page.dart';
import 'post_page.dart';

List<ActivityItem> _activity(BuildContext context) {
  final creators = context.watch<CreatorsCubit>();
  final words = context.watch<SnapSettingsCubit>().state.hiddenWords;
  return buildActivity(
    posts: [
      for (final post in context.watch<PostsCubit>().items)
        post.copyWith(comments: withoutHiddenWords(post.comments, words)),
    ],
    creators: creators.items,
    handle: creators.byId(me)?.handle ?? '',
    isBlocked: context.watch<SafetyCubit>().isBlocked,
  );
}

/// Everything newer counts as unread. Before the first visit that is one day.
DateTime _seenAt(SnapSettings settings) =>
    settings.activitySeenAt ?? DateTime.now().subtract(const Duration(days: 1));

/// Badge count of the activity tab.
int unseenActivity(BuildContext context) {
  final seen = _seenAt(context.watch<SnapSettingsCubit>().state);
  return _activity(context).where((i) => i.at.isAfter(seen)).length;
}

class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = _activity(context);
    final settings = context.watch<SnapSettingsCubit>();
    final seen = _seenAt(settings.state);
    bool isNew(ActivityItem i) => i.at.isAfter(seen);
    final today = DateTime.now().subtract(const Duration(days: 1));
    final week = DateTime.now().subtract(const Duration(days: 7));
    final groups = [
      ('Last 24 hours', items.where((i) => i.at.isAfter(today))),
      (
        'This week',
        items.where((i) => !i.at.isAfter(today) && i.at.isAfter(week)),
      ),
      ('Earlier', items.where((i) => !i.at.isAfter(week))),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity'),
        actions: [
          TextButton(
            onPressed: items.any(isNew) ? settings.markActivitySeen : null,
            child: const Text('Mark all read'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'Quiet so far',
              message: 'Likes, comments and new followers show up here.',
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                for (final (title, group) in groups)
                  if (group.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: SectionHeader(
                        title,
                        padding: const EdgeInsets.only(top: 14, bottom: 4),
                      ),
                    ),
                    for (final item in group)
                      _ActivityTile(item, isNew: isNew(item)),
                  ],
              ],
            ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile(this.item, {required this.isNew});

  final ActivityItem item;
  final bool isNew;

  String _sentence(BuildContext context) {
    final others = item.actorIds.length - 1;
    final tail = others == 0
        ? ''
        : others == 1
        ? ' and 1 other'
        : ' and $others others';
    return switch (item.kind) {
      ActivityKind.like => '$tail liked your photo',
      ActivityKind.comment => ' commented: ${item.text}',
      ActivityKind.reply => ' replied: ${item.text}',
      ActivityKind.mention => ' mentioned you: ${item.text}',
      ActivityKind.follow => ' started following you',
    };
  }

  @override
  Widget build(BuildContext context) {
    final actor = item.actorIds.first;
    final creator = context.creatorOf(actor);
    final post = item.post;
    return InkWell(
      onTap: () => context.push<void>(
        post == null ? CreatorPage(id: actor) : PostPage(id: post.id),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        child: Row(
          children: [
            Avatar(context.nameOf(actor), size: 46),
            const SizedBox(width: 12),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: context.nameOf(actor),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    TextSpan(text: _sentence(context)),
                    TextSpan(
                      text: '  ${Fmt.ago(item.at)}',
                      style: TextStyle(color: context.colors.onSurfaceVariant),
                    ),
                  ],
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodyMedium,
              ),
            ),
            const SizedBox(width: 10),
            if (isNew)
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Badge(
                  smallSize: 8,
                  backgroundColor: context.colors.primary,
                ),
              ),
            if (post != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox.square(
                  dimension: 46,
                  child: PhotoView(post.photos.first),
                ),
              )
            else if (creator != null)
              FollowButton(creator),
          ],
        ),
      ),
    );
  }
}
