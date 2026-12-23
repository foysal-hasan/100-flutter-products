import 'package:tuneloft/core/core.dart';

import 'listening.dart';
import 'music.dart';

/// How well [b] follows [a], from 0 to 8: genre, tempo, energy and artist.
double similarity(Track a, Track b) {
  final tempo = 1 - ((a.bpm - b.bpm).abs() / 60).clamp(0.0, 1.0);
  final energy = 1 - (a.energy - b.energy).abs();
  return (a.genre == b.genre ? 3 : 0) +
      tempo * 2 +
      energy * 2 +
      (a.artistId == b.artistId ? 1 : 0);
}

/// Songs like [seeds], best match first. No artist appears more than
/// [perArtist] times, so a radio does not turn into one album.
List<Track> similarTo(
  List<Track> seeds,
  List<Track> library, {
  int count = 10,
  int perArtist = 3,
}) {
  if (seeds.isEmpty) return const [];
  final used = {for (final s in seeds) s.id};
  double score(Track t) =>
      seeds.fold<double>(0, (sum, s) => sum + similarity(s, t)) / seeds.length;
  final candidates = library.where((t) => !used.contains(t.id)).toList()
    ..sort((a, b) => score(b).compareTo(score(a)));
  final perArtistCount = <String, int>{};
  return candidates
      .where(
        (t) =>
            (perArtistCount[t.artistId] =
                (perArtistCount[t.artistId] ?? 0) + 1) <=
            perArtist,
      )
      .take(count)
      .toList();
}

/// A generated playlist around one genre.
class Mix extends Equatable {
  const Mix({required this.genre, required this.tracks});

  final String genre;
  final List<Track> tracks;

  String get title => '$genre mix';

  String get subtitle => {for (final t in tracks) t.artist}.take(3).join(', ');

  @override
  List<Object?> get props => [genre, tracks];
}

/// One mix for each of the listener's top genres: their most played songs,
/// then matching songs they have not played yet.
List<Mix> dailyMixes(Replay replay, List<Track> library, {int count = 4}) {
  final played = {for (final r in replay.topTracks) r.item.id};
  final genres = replay.topGenres.isEmpty
      ? {for (final t in library) t.genre}
      : {for (final g in replay.topGenres) g.item};
  return [
    for (final genre in genres.take(count))
      () {
        final favourites = [
          for (final r in replay.topTracks)
            if (r.item.genre == genre) r.item,
        ].take(5).toList();
        final seeds = favourites.isEmpty
            ? library.where((t) => t.genre == genre).take(3).toList()
            : favourites;
        final fresh = similarTo(
          seeds,
          library.where((t) => !played.contains(t.id)).toList(),
          count: 7,
        );
        return Mix(genre: genre, tracks: [...seeds, ...fresh]);
      }(),
  ];
}
