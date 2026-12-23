import 'package:tuneloft/core/core.dart';

/// One timed line of lyrics.
class LyricLine extends Equatable {
  const LyricLine(this.at, this.text);

  final Duration at;
  final String text;

  @override
  List<Object?> get props => [at, text];
}

class Track extends Entity {
  const Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.colorValue,
    required this.duration,
    this.artistId = '',
    this.albumId = '',
    this.number = 0,
    this.genre = '',
    this.motif = '',
    this.bpm = 100,
    this.energy = .5,
    this.lyrics = const [],
    this.isLiked = false,
  });

  @override
  final String id;
  final String title;
  final String artist;
  final String artistId;
  final String album;
  final String albumId;

  /// Position on the album, starting at 1.
  final int number;
  final String genre;
  final int colorValue;

  /// Names the sleeve illustration.
  final String motif;
  final Duration duration;
  final int bpm;

  /// 0 (calm) to 1 (loud).
  final double energy;

  /// Ordered by time; empty for instrumentals.
  final List<LyricLine> lyrics;
  final bool isLiked;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    return [title, artist, album].any((s) => s.toLowerCase().contains(q));
  }

  /// Index of the line sung at [position], or -1 before the first.
  int lyricAt(Duration position) =>
      lyrics.lastIndexWhere((line) => line.at <= position);

  Track copyWith({bool? isLiked}) => Track(
    id: id,
    title: title,
    artist: artist,
    album: album,
    colorValue: colorValue,
    duration: duration,
    artistId: artistId,
    albumId: albumId,
    number: number,
    genre: genre,
    motif: motif,
    bpm: bpm,
    energy: energy,
    lyrics: lyrics,
    isLiked: isLiked ?? this.isLiked,
  );

  @override
  List<Object?> get props => [
    id,
    title,
    artist,
    artistId,
    album,
    albumId,
    number,
    genre,
    colorValue,
    motif,
    duration,
    bpm,
    energy,
    lyrics,
    isLiked,
  ];
}

class Album extends Entity {
  const Album({
    required this.id,
    required this.title,
    required this.artistId,
    required this.artist,
    required this.genre,
    required this.releasedAt,
    required this.colorValue,
    required this.motif,
    this.note = '',
    this.isSaved = false,
  });

  @override
  final String id;
  final String title;
  final String artistId;
  final String artist;
  final String genre;
  final DateTime releasedAt;
  final int colorValue;
  final String motif;
  final String note;
  final bool isSaved;

  Album copyWith({bool? isSaved}) => Album(
    id: id,
    title: title,
    artistId: artistId,
    artist: artist,
    genre: genre,
    releasedAt: releasedAt,
    colorValue: colorValue,
    motif: motif,
    note: note,
    isSaved: isSaved ?? this.isSaved,
  );

  /// This album's songs in running order.
  List<Track> tracksIn(List<Track> tracks) =>
      tracks.where((t) => t.albumId == id).toList()
        ..sort((a, b) => a.number.compareTo(b.number));

  @override
  List<Object?> get props => [
    id,
    title,
    artistId,
    artist,
    genre,
    releasedAt,
    colorValue,
    motif,
    note,
    isSaved,
  ];
}

class Artist extends Entity {
  const Artist({
    required this.id,
    required this.name,
    required this.genre,
    required this.bio,
    required this.home,
    required this.listeners,
    required this.colorValue,
    this.isFollowed = false,
  });

  @override
  final String id;
  final String name;
  final String genre;
  final String bio;
  final String home;
  final int listeners;
  final int colorValue;
  final bool isFollowed;

  Artist copyWith({bool? isFollowed}) => Artist(
    id: id,
    name: name,
    genre: genre,
    bio: bio,
    home: home,
    listeners: listeners,
    colorValue: colorValue,
    isFollowed: isFollowed ?? this.isFollowed,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    genre,
    bio,
    home,
    listeners,
    colorValue,
    isFollowed,
  ];
}

Duration totalDuration(List<Track> tracks) =>
    tracks.fold(Duration.zero, (sum, track) => sum + track.duration);

/// Albums of followed artists released within [window], newest first.
List<Album> newReleases(
  List<Album> albums,
  List<Artist> artists, {
  required DateTime now,
  Duration window = const Duration(days: 60),
}) {
  final followed = {
    for (final a in artists)
      if (a.isFollowed) a.id,
  };
  return albums.where((a) {
    final age = now.difference(a.releasedAt);
    return followed.contains(a.artistId) && !age.isNegative && age <= window;
  }).toList()..sort((a, b) => b.releasedAt.compareTo(a.releasedAt));
}
