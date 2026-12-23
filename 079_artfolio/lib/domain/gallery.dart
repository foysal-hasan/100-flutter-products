import 'artwork.dart';
import 'prints.dart';
import 'recipe.dart';
import 'shows.dart';

export 'artwork.dart';
export 'prints.dart';
export 'recipe.dart';
export 'shows.dart';

/// Read-only view joining every collection the screens need.
class Gallery {
  Gallery({
    required this.artworks,
    this.artists = const [],
    this.likes = const [],
    this.follows = const [],
    this.comments = const [],
    this.folios = const [],
    this.exhibitions = const [],
    this.challenges = const [],
    this.orders = const [],
  });

  final List<Artwork> artworks;
  final List<Artist> artists;
  final List<Like> likes;
  final List<Follow> follows;
  final List<Comment> comments;
  final List<Folio> folios;
  final List<Exhibition> exhibitions;
  final List<Challenge> challenges;
  final List<PrintOrder> orders;

  late final Map<String, Artwork> _byId = {for (final a in artworks) a.id: a};
  late final Set<String> _liked = {for (final l in likes) l.id};
  late final Set<String> _followed = {for (final f in follows) f.id};

  Artwork? artwork(String? id) => _byId[id];

  Artist? artist(String id) => artists.where((a) => a.id == id).firstOrNull;

  String artistName(String id) => artist(id)?.name ?? 'Unknown artist';

  Challenge? challenge(String? id) =>
      challenges.where((c) => c.id == id).firstOrNull;

  Exhibition? exhibition(String id) =>
      exhibitions.where((e) => e.id == id).firstOrNull;

  /// Works anyone can see.
  List<Artwork> get published => artworks.where((a) => !a.isDraft).toList();

  /// Artworks for [ids] that still exist, in the given order.
  List<Artwork> resolve(List<String> ids) => [for (final id in ids) ?_byId[id]];

  /// Published works by [artistId], newest first. Drafts only for the user.
  List<Artwork> worksBy(String artistId, {bool includeDrafts = false}) =>
      artworks
          .where((a) => a.artistId == artistId && (includeDrafts || !a.isDraft))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  bool isLiked(String artworkId) => _liked.contains(artworkId);

  bool isFollowed(String artistId) => _followed.contains(artistId);

  int likesOf(Artwork work) => work.likes + (isLiked(work.id) ? 1 : 0);

  int followersOf(Artist artist) =>
      artist.followers + (isFollowed(artist.id) ? 1 : 0);

  List<Comment> commentsOn(String artworkId) =>
      comments.where((c) => c.artworkId == artworkId).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  List<Artwork> remixesOf(String artworkId) =>
      published.where((a) => a.parentId == artworkId).toList();

  /// Parent, grandparent and so on. Stops at a deleted work or a cycle.
  List<Artwork> lineageOf(Artwork work) {
    final line = <Artwork>[];
    final seen = {work.id};
    var parent = artwork(work.parentId);
    while (parent != null && seen.add(parent.id)) {
      line.add(parent);
      parent = artwork(parent.parentId);
    }
    return line;
  }

  /// Entries by likes; earlier entries win ties.
  List<Artwork> entriesOf(String challengeId) =>
      published.where((a) => a.challengeId == challengeId).toList()
        ..sort((a, b) {
          final byLikes = likesOf(b).compareTo(likesOf(a));
          return byLikes != 0 ? byLikes : a.createdAt.compareTo(b.createdAt);
        });

  List<Exhibition> showing(String artworkId) =>
      exhibitions.where((e) => e.artworkIds.contains(artworkId)).toList();

  /// Number of the user's published works per style, most used first.
  List<MapEntry<ArtStyle, int>> get myStyles {
    final counts = <ArtStyle, int>{};
    for (final work in worksBy(meId)) {
      counts.update(work.recipe.style, (n) => n + 1, ifAbsent: () => 1);
    }
    return counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  }
}
