import 'package:snapgrid/core/core.dart';

import '../../domain/creator.dart';
import '../../domain/post.dart';
import '../../domain/story.dart';
import '../cubits/stories_cubit.dart';
import '../pages/story_viewer.dart';
import '../pages/studio_page.dart';
import '../safety/safety_cubit.dart';
import 'lookups.dart';

class StoryRail extends StatelessWidget {
  const StoryRail({super.key});

  @override
  Widget build(BuildContext context) {
    final safety = context.watch<SafetyCubit>();
    final creators = context.watch<CreatorsCubit>();
    final stories = railStories(
      context.watch<StoriesCubit>().items,
      DateTime.now(),
      isHidden: (id) =>
          safety.isBlocked(id) ||
          safety.isMuted(id) ||
          (id != me && !(creators.byId(id)?.isFollowed ?? false)),
    );
    final hasOwn = stories.any((s) => s.authorId == me);
    return SizedBox(
      height: 122,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
        children: [
          if (!hasOwn)
            _RailItem(
              label: 'Your story',
              ring: null,
              onTap: () => context.push<void>(const StudioPage(forStory: true)),
              child: CircleAvatar(
                radius: 32,
                backgroundColor: context.colors.primary.withValues(alpha: 0.12),
                child: Icon(Icons.add_rounded, color: context.colors.primary),
              ),
            ),
          for (final (i, story) in stories.indexed)
            _RailItem(
              label: story.authorId == me
                  ? 'Your story'
                  : context.nameOf(story.authorId).split(' ').first,
              ring: story.isSeen
                  ? [
                      context.colors.outlineVariant,
                      context.colors.outlineVariant,
                    ]
                  : story.audience == Audience.closeFriends
                  ? const [Color(0xFF16A34A), Color(0xFF4ADE80)]
                  : [context.colors.tertiary, context.colors.primary],
              onTap: () =>
                  context.push<void>(StoryViewer(stories: stories, initial: i)),
              child: Avatar(context.nameOf(story.authorId), size: 64),
            ),
        ],
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  const _RailItem({
    required this.label,
    required this.ring,
    required this.onTap,
    required this.child,
  });

  final String label;
  final List<Color>? ring;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$label story',
    excludeSemantics: true,
    onTap: onTap,
    child: GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: SizedBox(
          width: 76,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: ring == null ? null : LinearGradient(colors: ring!),
                ),
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.colors.surface,
                  ),
                  child: child,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelMedium,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
