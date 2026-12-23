import 'package:snapgrid/core/core.dart';

/// Named collection of saved posts, visible only to its owner.
class Album extends Entity {
  const Album({required this.id, required this.name, this.postIds = const []});

  /// Every saved post lands here unless another album is chosen.
  static const defaultId = 'saved';

  @override
  final String id;
  final String name;

  /// Most recently saved first.
  final List<String> postIds;

  bool get isDefault => id == defaultId;

  Album rename(String value) =>
      Album(id: id, name: value.trim(), postIds: postIds);

  Album toggle(String postId) => Album(
    id: id,
    name: name,
    postIds: postIds.contains(postId)
        ? postIds.where((p) => p != postId).toList()
        : [postId, ...postIds],
  );

  @override
  List<Object?> get props => [id, name, postIds];
}

String? validateAlbumName(String? value, Iterable<Album> albums, {String? id}) {
  final name = (value ?? '').trim();
  if (name.isEmpty) return 'Required';
  final taken = albums.any(
    (a) => a.id != id && a.name.toLowerCase() == name.toLowerCase(),
  );
  return taken ? 'You already have this album' : null;
}
