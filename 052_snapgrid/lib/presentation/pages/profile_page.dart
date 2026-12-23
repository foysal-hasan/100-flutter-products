import 'package:snapgrid/core/core.dart';

import '../../domain/creator.dart';
import '../../domain/feed.dart';
import '../../domain/story.dart';
import '../cubits/stories_cubit.dart';
import '../widgets/lookups.dart';
import '../widgets/photo_grid.dart';
import '../widgets/photo_view.dart';
import '../widgets/posts_view.dart';
import '../widgets/profile_header.dart';
import 'albums_page.dart';
import 'profile_form_page.dart';
import 'insights_page.dart';
import 'people_page.dart';
import 'shelf_page.dart';
import 'snap_settings_page.dart';
import 'story_viewer.dart';
import 'studio_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final creators = context.watch<CreatorsCubit>();
    final profile = creators.byId(me);
    final name = context.select((AccountCubit c) => c.state.user?.name ?? '');
    final followers =
        (profile?.followers ?? 0) +
        creators.items.where((c) => c.followsMeSince != null).length;
    final following = creators.items.where((c) => c.isFollowed).length;
    return Scaffold(
      appBar: AppBar(
        title: Text(profile == null ? 'Profile' : '@${profile.handle}'),
        actions: [
          IconButton(
            tooltip: 'Insights',
            onPressed: () => context.push<void>(const InsightsPage()),
            icon: const Icon(Icons.insights_rounded),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const SnapSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: PostsView(
        builder: (context, all) {
          final posts = profileOrder(
            all.where((p) => p.isMine && !p.isArchived),
          );
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              ProfileHeader(
                name: name,
                bio: profile?.bio ?? '',
                home: profile?.home ?? '',
                stats: [
                  ('Posts', posts.length, null),
                  (
                    'Followers',
                    followers,
                    () => context.push<void>(
                      const PeoplePage(kind: PeopleKind.followers),
                    ),
                  ),
                  (
                    'Following',
                    following,
                    () => context.push<void>(
                      const PeoplePage(kind: PeopleKind.following),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: profile == null
                          ? null
                          : () => context.push<void>(
                              ProfileFormPage(profile: profile),
                            ),
                      child: const Text('Edit profile'),
                    ),
                  ),
                  IconButton.outlined(
                    tooltip: 'Albums',
                    onPressed: () => context.push<void>(const AlbumsPage()),
                    icon: const Icon(Icons.bookmarks_outlined),
                  ),
                  IconButton.outlined(
                    tooltip: 'Drafts and archive',
                    onPressed: () => context.push<void>(const ShelfPage()),
                    icon: const Icon(Icons.inventory_2_outlined),
                  ),
                ],
              ),
              const _Highlights(),
              if (posts.isEmpty)
                EmptyState(
                  icon: Icons.photo_camera_outlined,
                  title: 'Share your first photo',
                  actionLabel: 'Create post',
                  onAction: () => context.push<void>(const StudioPage()),
                )
              else
                PhotoGrid(posts, showsPins: true),
            ],
          );
        },
      ),
    );
  }
}

class _Highlights extends StatelessWidget {
  const _Highlights();

  Future<void> _remove(BuildContext context, Story story) async {
    final cubit = context.read<StoriesCubit>();
    if (await context.confirm(
      title: 'Remove ${story.highlight}?',
      action: 'Remove',
    )) {
      await cubit.remove(story.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final highlights = context
        .watch<StoriesCubit>()
        .items
        .where((s) => s.authorId == me && s.isHighlight)
        .toList();
    return SizedBox(
      height: 128,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(vertical: 18),
        children: [
          for (final (i, story) in highlights.indexed)
            _Circle(
              label: story.highlight,
              onTap: () => context.push<void>(
                StoryViewer(stories: highlights, initial: i),
              ),
              onLongPress: () => _remove(context, story),
              child: PhotoView(story.frames.first.photo),
            ),
          _Circle(
            label: 'New story',
            onTap: () => context.push<void>(const StudioPage(forStory: true)),
            child: Icon(Icons.add_rounded, color: context.colors.primary),
          ),
        ],
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({
    required this.label,
    required this.onTap,
    required this.child,
    this.onLongPress,
  });

  final String label;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.only(right: 14),
        child: SizedBox(
          width: 68,
          child: Column(
            spacing: 6,
            children: [
              Container(
                width: 64,
                height: 64,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: context.colors.outlineVariant,
                    width: 1.5,
                  ),
                ),
                child: ClipOval(child: child),
              ),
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
