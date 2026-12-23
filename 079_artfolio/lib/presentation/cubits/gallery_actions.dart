import 'package:artfolio/core/core.dart';

import '../../domain/gallery.dart';
import 'gallery_prefs.dart';

extension GalleryContext on BuildContext {
  /// Rebuilds the caller whenever any joined collection changes. The signed-in
  /// user appears among the artists.
  Gallery watchGallery() {
    final user = watch<AccountCubit>().state.user;
    return Gallery(
      artworks: watch<CollectionCubit<Artwork>>().items,
      artists: [
        ...watch<CollectionCubit<Artist>>().items,
        Artist(
          id: meId,
          name: user?.name ?? 'You',
          city: '',
          bio: watch<GalleryPrefsCubit>().state.bio,
          followers: 0,
        ),
      ],
      likes: watch<CollectionCubit<Like>>().items,
      follows: watch<CollectionCubit<Follow>>().items,
      comments: watch<CollectionCubit<Comment>>().items,
      folios: watch<CollectionCubit<Folio>>().items,
      exhibitions: watch<CollectionCubit<Exhibition>>().items,
      challenges: watch<CollectionCubit<Challenge>>().items,
      orders: watch<CollectionCubit<PrintOrder>>().items,
    );
  }

  void toggleLike(Artwork work) {
    final likes = read<CollectionCubit<Like>>();
    likes.byId(work.id) == null
        ? likes.add(Like(id: work.id))
        : likes.remove(work.id);
  }

  void toggleFollow(Artist artist) {
    final follows = read<CollectionCubit<Follow>>();
    follows.byId(artist.id) == null
        ? follows.add(Follow(id: artist.id))
        : follows.remove(artist.id);
  }

  /// Snack bar with an Undo action.
  void undoable(String message, VoidCallback undo) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        persist: false,
        duration: const Duration(seconds: 5),
        action: SnackBarAction(label: 'Undo', onPressed: undo),
      ),
    );
}
