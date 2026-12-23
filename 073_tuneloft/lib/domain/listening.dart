import 'package:tuneloft/core/core.dart';

import 'music.dart';

/// One counted play of a song.
class Play extends Entity {
  const Play({required this.id, required this.trackId, required this.at});

  @override
  final String id;
  final String trackId;
  final DateTime at;

  /// A play counts after 30 seconds, or half of a shorter song.
  static bool counts(Duration listened, Duration length) =>
      listened >= const Duration(seconds: 30) || listened * 2 >= length;

  @override
  List<Object?> get props => [id, trackId, at];
}

enum ReplayRange {
  week('7 days', 7),
  month('30 days', 30),
  all('All time', null);

  const ReplayRange(this.label, this.days);

  final String label;
  final int? days;
}

class Ranked<T> extends Equatable {
  const Ranked(this.item, this.plays);

  final T item;
  final int plays;

  @override
  List<Object?> get props => [item, plays];
}

/// Listening facts for one time range.
class Replay {
  Replay(
    List<Play> plays,
    List<Track> tracks, {
    ReplayRange range = ReplayRange.all,
    DateTime? now,
  }) : _tracks = {for (final t in tracks) t.id: t} {
    final at = now ?? DateTime.now();
    final days = range.days;
    // The range covers whole days, today included.
    final from = days == null
        ? null
        : DateTime(at.year, at.month, at.day - days + 1);
    this.plays = [
      for (final p in plays)
        if (_tracks.containsKey(p.trackId) &&
            (from == null || !p.at.isBefore(from)))
          p,
    ]..sort((a, b) => b.at.compareTo(a.at));
  }

  final Map<String, Track> _tracks;

  /// Newest first.
  late final List<Play> plays;

  Track trackOf(Play play) => _tracks[play.trackId]!;

  Duration get listened =>
      plays.fold(Duration.zero, (sum, p) => sum + trackOf(p).duration);

  List<Ranked<T>> _rank<T>(T Function(Track) keyOf) {
    final counts = <T, int>{};
    for (final p in plays) {
      final key = keyOf(trackOf(p));
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return [for (final e in counts.entries) Ranked(e.key, e.value)]
      ..sort((a, b) => b.plays.compareTo(a.plays));
  }

  List<Ranked<Track>> get topTracks => _rank((t) => t);
  List<Ranked<String>> get topArtistIds => _rank((t) => t.artistId);
  List<Ranked<String>> get topGenres => _rank((t) => t.genre);

  /// Plays per three-hour block of the day, midnight first.
  List<int> get byTimeOfDay {
    final blocks = List.filled(8, 0);
    for (final p in plays) {
      blocks[p.at.hour ~/ 3]++;
    }
    return blocks;
  }

  /// Distinct songs, latest first.
  List<Track> get recent => {for (final p in plays) trackOf(p)}.toList();
}
