import 'package:radiogarden/core/core.dart';

import 'station.dart';

class Track extends Entity {
  const Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.genre,
  });

  @override
  final String id;
  final String title;
  final String artist;
  final String genre;

  @override
  List<Object?> get props => [id, title, artist, genre];
}

/// A track with the time it went on air.
class Play extends Equatable {
  const Play(this.track, this.at);

  final Track track;
  final DateTime at;

  @override
  List<Object?> get props => [track, at];
}

/// A track the user kept.
class SavedSong extends Entity {
  const SavedSong({
    required this.track,
    required this.stationId,
    required this.savedAt,
  });

  final Track track;
  final String stationId;
  final DateTime savedAt;

  @override
  String get id => track.id;

  @override
  List<Object?> get props => [track, stationId, savedAt];
}

/// Station playlist, repeatable for any moment so "what was that song" works
/// after the fact.
abstract final class Playlist {
  static const slot = Duration(minutes: 4);

  /// Null when the station has no music, such as talk radio.
  static Play? at(Station station, DateTime time, List<Track> tracks) {
    final library = tracks.where((t) => t.genre == station.genre).toList();
    if (library.isEmpty) return null;
    final index = time.millisecondsSinceEpoch ~/ slot.inMilliseconds;
    final offset = station.id.codeUnits.fold(0, (a, b) => (a * 31 + b) % 997);
    return Play(
      library[(index + offset) % library.length],
      DateTime.fromMillisecondsSinceEpoch(index * slot.inMilliseconds),
    );
  }

  /// The [count] most recent plays, newest first.
  static List<Play> recent(
    Station station,
    DateTime now,
    List<Track> tracks, {
    int count = 8,
  }) => [
    for (var i = 0; i < count; i++)
      ?at(station, now.subtract(slot * i), tracks),
  ];
}
