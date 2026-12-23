import 'package:snapgrid/core/core.dart';

import '../../domain/album.dart';

/// Saved posts. The default album always holds everything that is saved.
class AlbumsCubit extends CollectionCubit<Album> {
  AlbumsCubit(super.repository);

  Album? get everything => byId(Album.defaultId);

  bool isSaved(String postId) => everything?.postIds.contains(postId) ?? false;

  /// Saves to the default album, or removes the post from every album.
  Future<void> toggleSaved(String postId) async {
    if (!isSaved(postId)) {
      await _toggleDefault(postId);
      return;
    }
    for (final album in [...items]) {
      if (album.postIds.contains(postId)) await update(album.toggle(postId));
    }
  }

  Future<void> toggleIn(String albumId, String postId) async {
    final album = byId(albumId);
    if (album == null) return;
    final adding = !album.postIds.contains(postId);
    await update(album.toggle(postId));
    if (adding && !isSaved(postId)) await _toggleDefault(postId);
  }

  Future<void> create(String name, {String? postId}) async {
    final album = Album(id: newId(), name: name.trim());
    await add(album);
    if (postId != null) await toggleIn(album.id, postId);
  }

  Future<void> _toggleDefault(String postId) async {
    final all = everything;
    all == null
        ? await add(
            Album(id: Album.defaultId, name: 'All saved', postIds: [postId]),
          )
        : await update(all.toggle(postId));
  }
}
