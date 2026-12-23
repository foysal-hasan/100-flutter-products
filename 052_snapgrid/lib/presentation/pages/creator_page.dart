import 'package:snapgrid/core/core.dart';

import '../../domain/creator.dart';
import '../../domain/feed.dart';
import '../safety/report_page.dart';
import '../safety/safety_actions.dart';
import '../safety/safety_cubit.dart';
import '../widgets/creator_tile.dart';
import '../widgets/lookups.dart';
import '../widgets/photo_grid.dart';
import '../widgets/post_menu.dart';
import '../widgets/posts_view.dart';
import '../widgets/profile_header.dart';

/// Profile of somebody else.
class CreatorPage extends StatelessWidget {
  const CreatorPage({super.key, required this.id});

  final String id;

  Future<void> _menu(BuildContext context, Creator creator) async {
    final safety = context.read<SafetyCubit>();
    final muted = safety.isMuted(id);
    final run = await context.sheet<VoidCallback>(
      (sheet) => Column(
        children: [
          for (final (icon, label, action)
              in <(IconData, String, VoidCallback)>[
                if (creator.isFollowed)
                  (
                    Icons.stars_rounded,
                    creator.isCloseFriend
                        ? 'Remove from close friends'
                        : 'Add to close friends',
                    () => context.read<CreatorsCubit>().update(
                      creator.toggleCloseFriend(),
                    ),
                  ),
                (
                  Icons.volume_off_outlined,
                  muted ? 'Unmute' : 'Mute',
                  () => muted
                      ? safety.unmute(id)
                      : showMuteSheet(context, id, creator.name),
                ),
                (
                  Icons.flag_outlined,
                  'Report',
                  () => context.push<void>(
                    ReportPage(
                      targetId: id,
                      targetName: creator.name,
                      blockId: id,
                      blockName: creator.name,
                    ),
                  ),
                ),
                (Icons.block_rounded, 'Block', () => blockCreator(context, id)),
              ])
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(icon),
              title: Text(label),
              onTap: () => sheet.pop(action),
            ),
        ],
      ),
    );
    if (context.mounted) run?.call();
  }

  @override
  Widget build(BuildContext context) {
    final creator = context.select((CreatorsCubit c) => c.byId(id));
    final safety = context.watch<SafetyCubit>();
    if (creator == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off_outlined,
          title: 'This account is no longer available',
        ),
      );
    }
    final blocked = safety.isBlocked(id);
    return Scaffold(
      appBar: AppBar(
        title: Text('@${creator.handle}'),
        actions: [
          IconButton(
            tooltip: 'Account options',
            onPressed: () => _menu(context, creator),
            icon: const Icon(Icons.more_horiz_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: PostsView(
        builder: (context, all) {
          final own = all.where((p) => p.authorId == id && !p.isArchived);
          final posts = profileOrder(own);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              ProfileHeader(
                name: creator.name,
                bio: creator.bio,
                home: creator.home,
                stats: [
                  ('Posts', posts.length, null),
                  ('Followers', creator.followerCount, null),
                ],
              ),
              const SizedBox(height: 16),
              if (blocked)
                OutlinedButton(
                  onPressed: () => safety.unblock(id),
                  child: const Text('Unblock'),
                )
              else
                FollowButton(creator, isLarge: true),
              if (creator.followsMeSince != null && !blocked)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    'Follows you',
                    textAlign: TextAlign.center,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              if (blocked)
                const EmptyState(
                  icon: Icons.block_rounded,
                  title: 'You blocked this account',
                )
              else if (!creator.isVisible)
                EmptyState(
                  icon: Icons.lock_outline_rounded,
                  title: 'This account is private',
                  message: creator.follow == FollowState.requested
                      ? 'You will see their photos once they accept.'
                      : 'Follow to ask for access to their photos.',
                )
              else if (posts.isEmpty)
                const EmptyState(
                  icon: Icons.photo_outlined,
                  title: 'No posts yet',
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
