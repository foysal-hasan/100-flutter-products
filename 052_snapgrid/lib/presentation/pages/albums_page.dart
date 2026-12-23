import 'package:snapgrid/core/core.dart';

import '../../domain/album.dart';
import '../../domain/post.dart';
import '../cubits/albums_cubit.dart';
import '../cubits/posts_cubit.dart';
import '../safety/undo_toast.dart';
import '../widgets/album_picker.dart';
import '../widgets/lookups.dart';
import '../widgets/photo_grid.dart';
import '../widgets/photo_view.dart';

/// Saved posts of [album] that are still visible, newest save first.
List<Post> _postsOf(BuildContext context, Album album) {
  final posts = context.watch<PostsCubit>();
  final rules = context.watchRules();
  return [
    for (final id in album.postIds)
      if (posts.byId(id) case final post? when rules.canSee(post)) post,
  ];
}

/// Saved collections.
class AlbumsPage extends StatelessWidget {
  const AlbumsPage({super.key});

  Future<void> _create(BuildContext context) async {
    final cubit = context.read<AlbumsCubit>();
    final name = await askAlbumName(context);
    if (name != null) await cubit.create(name);
  }

  @override
  Widget build(BuildContext context) {
    final albums = [...context.watch<AlbumsCubit>().items]
      ..sort((a, b) {
        if (a.isDefault != b.isDefault) return a.isDefault ? -1 : 1;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
    return Scaffold(
      appBar: AppBar(
        title: const Text('Albums'),
        actions: [
          IconButton(
            tooltip: 'New album',
            onPressed: () => _create(context),
            icon: const Icon(Icons.add_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(16),
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 14,
        childAspectRatio: 0.8,
        children: [for (final album in albums) _AlbumTile(album)],
      ),
    );
  }
}

class _AlbumTile extends StatelessWidget {
  const _AlbumTile(this.album);

  final Album album;

  @override
  Widget build(BuildContext context) {
    final posts = _postsOf(context, album);
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: () => context.push<void>(AlbumPage(id: album.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: posts.isEmpty
                    ? ColoredBox(
                        color: context.colors.primary.withValues(alpha: 0.10),
                        child: Center(
                          child: Icon(
                            Icons.bookmark_border_rounded,
                            size: 34,
                            color: context.colors.primary,
                          ),
                        ),
                      )
                    : Row(
                        spacing: 3,
                        children: [
                          Expanded(
                            flex: 2,
                            child: PhotoView(posts.first.photos.first),
                          ),
                          if (posts.length > 2)
                            Expanded(
                              child: Column(
                                spacing: 3,
                                children: [
                                  for (final post in posts.skip(1).take(2))
                                    Expanded(
                                      child: PhotoView(post.photos.first),
                                    ),
                                ],
                              ),
                            ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              album.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleSmall,
            ),
            Text(
              posts.length == 1 ? '1 photo' : '${posts.length} photos',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AlbumPage extends StatelessWidget {
  const AlbumPage({super.key, required this.id});

  final String id;

  Future<void> _rename(BuildContext context, Album album) async {
    final cubit = context.read<AlbumsCubit>();
    final name = await askAlbumName(context, album: album);
    if (name != null) await cubit.update(album.rename(name));
  }

  void _delete(BuildContext context, Album album) {
    final cubit = context.read<AlbumsCubit>();
    final messenger = ScaffoldMessenger.of(context);
    context.pop();
    cubit.remove(album.id);
    showUndo(messenger, '${album.name} deleted', () => cubit.add(album));
  }

  @override
  Widget build(BuildContext context) {
    final album = context.select((AlbumsCubit c) => c.byId(id));
    final posts = album == null ? const <Post>[] : _postsOf(context, album);
    return Scaffold(
      appBar: AppBar(
        title: Text(album?.name ?? 'Album'),
        actions: [
          if (album != null && !album.isDefault) ...[
            IconButton(
              tooltip: 'Rename album',
              onPressed: () => _rename(context, album),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Delete album',
              onPressed: () => _delete(context, album),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
          const SizedBox(width: 8),
        ],
      ),
      body: posts.isEmpty
          ? const EmptyState(
              icon: Icons.bookmark_border_rounded,
              title: 'Nothing saved here',
              message: 'Open the menu of a post and choose Save to album.',
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [PhotoGrid(posts)],
            ),
    );
  }
}
