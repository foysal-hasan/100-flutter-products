import 'package:cinelog/core/core.dart';

enum Genre {
  drama('Drama'),
  sciFi('Sci-fi'),
  thriller('Thriller'),
  comedy('Comedy'),
  animation('Animation'),
  romance('Romance');

  const Genre(this.label);

  final String label;
}

class CastMember extends Equatable {
  const CastMember(this.name, this.role);

  final String name;
  final String role;

  @override
  List<Object?> get props => [name, role];
}

class Film extends Entity {
  const Film({
    required this.id,
    required this.title,
    required this.director,
    required this.releasedOn,
    required this.minutes,
    required this.genre,
    required this.synopsis,
    this.tagline = '',
    this.motif = '',
    this.colorValue = 0xFF3E5C76,
    this.cast = const [],
    this.services = const [],
    this.communityStars = 0,
    this.isFavourite = false,
    this.watchlistedAt,
  });

  @override
  final String id;
  final String title;
  final String director;
  final DateTime releasedOn;
  final int minutes;
  final Genre genre;
  final String synopsis;
  final String tagline;

  /// Names the poster illustration.
  final String motif;
  final int colorValue;
  final List<CastMember> cast;

  /// Streaming services that carry the film; empty means cinemas only.
  final List<String> services;

  /// Average of all members.
  final double communityStars;
  final bool isFavourite;

  /// When the film was added to the watchlist, or null.
  final DateTime? watchlistedAt;

  int get year => releasedOn.year;
  int get decade => year ~/ 10 * 10;
  bool get onWatchlist => watchlistedAt != null;

  bool isReleased(DateTime now) => !releasedOn.isAfter(now);

  /// Case-insensitive match on title, director and cast.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    return [
      title,
      director,
      for (final c in cast) c.name,
    ].any((s) => s.toLowerCase().contains(q));
  }

  bool involves(String person) =>
      director == person || cast.any((c) => c.name == person);

  Film toggledWatchlist(DateTime now) =>
      _with(watchlistedAt: onWatchlist ? null : now, isFavourite: isFavourite);

  Film toggledFavourite() =>
      _with(watchlistedAt: watchlistedAt, isFavourite: !isFavourite);

  Film _with({required DateTime? watchlistedAt, required bool isFavourite}) =>
      Film(
        id: id,
        title: title,
        director: director,
        releasedOn: releasedOn,
        minutes: minutes,
        genre: genre,
        synopsis: synopsis,
        tagline: tagline,
        motif: motif,
        colorValue: colorValue,
        cast: cast,
        services: services,
        communityStars: communityStars,
        isFavourite: isFavourite,
        watchlistedAt: watchlistedAt,
      );

  @override
  List<Object?> get props => [
    id,
    title,
    director,
    releasedOn,
    minutes,
    genre,
    synopsis,
    tagline,
    motif,
    colorValue,
    cast,
    services,
    communityStars,
    isFavourite,
    watchlistedAt,
  ];
}
