import 'package:snapgrid/core/core.dart';

import '../../domain/creator.dart';
import '../../domain/post.dart';
import '../cubits/albums_cubit.dart';
import '../cubits/posts_cubit.dart';
import '../cubits/snap_settings_cubit.dart';
import '../pages/creator_page.dart';
import '../pages/likers_page.dart';
import '../pages/post_page.dart';
import '../pages/topic_page.dart';
import '../safety/undo_toast.dart';
import 'lookups.dart';
import 'photo_carousel.dart';
import 'post_menu.dart';
import 'rich_caption.dart';

class PostCard extends StatelessWidget {
  const PostCard(this.post, {super.key, this.isDetail = false});

  final Post post;
  final bool isDetail;

  void _open(BuildContext context) {
    if (!isDetail) context.push<void>(PostPage(id: post.id));
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PostsCubit>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(post),
          const SizedBox(height: 10),
          PhotoCarousel(
            photos: post.photos,
            label: post.description,
            aspectRatio: 0.92,
            onTap: () => _open(context),
            onLike: () {
              if (!post.isLiked) cubit.toggleLike(post.id);
            },
          ),
          _ActionRow(post, onComments: () => _open(context)),
          _LikedBy(post),
          if (post.caption.isNotEmpty)
            RichCaption(post.caption, maxLines: isDetail ? null : 2),
          if (!isDetail && post.comments.isNotEmpty)
            InkWell(
              onTap: () => _open(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  post.comments.length == 1
                      ? 'View 1 comment'
                      : 'View all ${post.comments.length} comments',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.post);

  final Post post;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: InkWell(
          onTap: post.isMine
              ? null
              : () => context.push<void>(CreatorPage(id: post.authorId)),
          child: Row(
            children: [
              Avatar(context.nameOf(post.authorId), size: 40),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      spacing: 6,
                      children: [
                        Flexible(
                          child: Text(
                            context.nameOf(post.authorId),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleMedium,
                          ),
                        ),
                        if (post.audience == Audience.closeFriends)
                          Icon(
                            Icons.stars_rounded,
                            semanticLabel: 'Close friends',
                            size: 17,
                            color: context.colors.tertiary,
                          ),
                      ],
                    ),
                    GestureDetector(
                      onTap: post.place.isEmpty
                          ? null
                          : () =>
                                context.push<void>(TopicPage.place(post.place)),
                      child: Text(
                        [
                          if (post.place.isNotEmpty) post.place,
                          Fmt.ago(post.postedAt),
                          if (post.editedAt != null) 'edited',
                        ].join('  ·  '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      IconButton(
        tooltip: 'Post options',
        onPressed: () => showPostMenu(context, post),
        icon: const Icon(Icons.more_horiz_rounded),
      ),
    ],
  );
}

class _ActionRow extends StatelessWidget {
  const _ActionRow(this.post, {required this.onComments});

  final Post post;
  final VoidCallback onComments;

  Future<void> _save(BuildContext context) async {
    final albums = context.read<AlbumsCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final before = [...albums.items];
    final wasSaved = albums.isSaved(post.id);
    await albums.toggleSaved(post.id);
    if (wasSaved) {
      showUndo(messenger, 'Removed from saved', () {
        for (final album in before) {
          if (album.postIds.contains(post.id)) albums.update(album);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final saved = context.select((AlbumsCubit c) => c.isSaved(post.id));
    return Transform.translate(
      offset: const Offset(-8, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: post.isLiked ? 'Unlike' : 'Like',
            onPressed: () => context.read<PostsCubit>().toggleLike(post.id),
            icon: Icon(
              post.isLiked
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: post.isLiked ? context.colors.primary : null,
            ),
          ),
          if (!post.commentsOff)
            IconButton(
              tooltip: 'Comments',
              onPressed: onComments,
              icon: const Icon(Icons.mode_comment_outlined),
            ),
          const Spacer(),
          IconButton(
            tooltip: saved ? 'Remove from saved' : 'Save',
            onPressed: () => _save(context),
            icon: Icon(
              saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: saved ? context.colors.tertiary : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _LikedBy extends StatelessWidget {
  const _LikedBy(this.post);

  final Post post;

  @override
  Widget build(BuildContext context) {
    final shown = context.select(
      (SnapSettingsCubit c) => c.state.showsLikeCounts,
    );
    final count = post.likeCount;
    if (count == 0) return const SizedBox.shrink();
    final friend = post.recentLikes
        .map((l) => l.by)
        .where((id) => context.creatorOf(id)?.isFollowed ?? false)
        .firstOrNull;
    final label = shown
        ? friend != null && count > 1
              ? 'Liked by ${context.nameOf(friend)} and '
                    '${Fmt.number(count - 1)} others'
              : count == 1
              ? '1 like'
              : '${Fmt.number(count)} likes'
        : friend != null
        ? 'Liked by ${context.nameOf(friend)} and others'
        : post.isLiked
        ? 'Liked by you'
        : '';
    if (label.isEmpty) return const SizedBox.shrink();
    return InkWell(
      onTap: post.authorId == me && post.recentLikes.isNotEmpty
          ? () => context.push<void>(LikersPage(postId: post.id))
          : null,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(label, style: context.text.titleSmall),
      ),
    );
  }
}
