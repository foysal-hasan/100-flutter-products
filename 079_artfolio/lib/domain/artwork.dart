import 'package:artfolio/core/core.dart';

import 'recipe.dart';

/// Identifier of the signed-in artist in every collection.
const meId = 'me';

class Artist extends Entity {
  const Artist({
    required this.id,
    required this.name,
    required this.city,
    required this.bio,
    required this.followers,
  });

  @override
  final String id;
  final String name;
  final String city;
  final String bio;
  final int followers;

  @override
  List<Object?> get props => [id, name, city, bio, followers];
}

class Artwork extends Entity {
  const Artwork({
    required this.id,
    required this.title,
    required this.artistId,
    required this.recipe,
    required this.createdAt,
    this.statement = '',
    this.likes = 0,
    this.isDraft = false,
    this.parentId,
    this.challengeId,
  });

  @override
  final String id;
  final String title;
  final String artistId;
  final ArtRecipe recipe;
  final DateTime createdAt;
  final String statement;

  /// Likes from other people.
  final int likes;

  /// Visible to its artist only.
  final bool isDraft;

  /// The work this one was remixed from.
  final String? parentId;
  final String? challengeId;

  bool get isMine => artistId == meId;

  Artwork copyWith({
    String? title,
    String? statement,
    ArtRecipe? recipe,
    bool? isDraft,
    String? Function()? challengeId,
  }) => Artwork(
    id: id,
    title: title ?? this.title,
    artistId: artistId,
    recipe: recipe ?? this.recipe,
    createdAt: createdAt,
    statement: statement ?? this.statement,
    likes: likes,
    isDraft: isDraft ?? this.isDraft,
    parentId: parentId,
    challengeId: challengeId == null ? this.challengeId : challengeId(),
  );

  @override
  List<Object?> get props => [
    id,
    title,
    artistId,
    recipe,
    createdAt,
    statement,
    likes,
    isDraft,
    parentId,
    challengeId,
  ];
}

/// A like by the user; the id is the artwork's.
class Like extends Entity {
  const Like({required this.id});

  @override
  final String id;

  @override
  List<Object?> get props => [id];
}

/// A followed artist; the id is the artist's.
class Follow extends Entity {
  const Follow({required this.id});

  @override
  final String id;

  @override
  List<Object?> get props => [id];
}

class Comment extends Entity {
  const Comment({
    required this.id,
    required this.artworkId,
    required this.authorId,
    required this.text,
    required this.createdAt,
  });

  @override
  final String id;
  final String artworkId;
  final String authorId;
  final String text;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, artworkId, authorId, text, createdAt];
}

/// The user's named selection of works.
class Folio extends Entity {
  const Folio({
    required this.id,
    required this.name,
    required this.note,
    required this.artworkIds,
  });

  @override
  final String id;
  final String name;
  final String note;
  final List<String> artworkIds;

  Folio copyWith({String? name, String? note, List<String>? artworkIds}) =>
      Folio(
        id: id,
        name: name ?? this.name,
        note: note ?? this.note,
        artworkIds: artworkIds ?? this.artworkIds,
      );

  Folio toggle(String artworkId) => copyWith(
    artworkIds: artworkIds.contains(artworkId)
        ? artworkIds.where((id) => id != artworkId).toList()
        : [...artworkIds, artworkId],
  );

  @override
  List<Object?> get props => [id, name, note, artworkIds];
}
