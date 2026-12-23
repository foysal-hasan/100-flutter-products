import 'listening.dart';
import 'program.dart';
import 'recording.dart';
import 'song.dart';
import 'station.dart';

export 'alarm.dart';
export 'fm_band.dart';
export 'listening.dart';
export 'program.dart';
export 'recording.dart';
export 'song.dart';
export 'station.dart';

/// Read-only view joining stations with everything known about them.
class Airwaves {
  Airwaves({
    required this.stations,
    this.cities = const [],
    this.programs = const [],
    this.follows = const [],
    this.recordings = const [],
    this.songs = const [],
    this.tracks = const [],
    this.sessions = const [],
  });

  final List<Station> stations;
  final List<City> cities;
  final List<Program> programs;
  final List<Follow> follows;
  final List<Recording> recordings;
  final List<SavedSong> songs;
  final List<Track> tracks;
  final List<Session> sessions;

  Station? station(String id) => stations.where((s) => s.id == id).firstOrNull;

  City? city(String id) => cities.where((c) => c.id == id).firstOrNull;

  Program? program(String? id) => programs.where((p) => p.id == id).firstOrNull;

  bool isFollowed(String programId) => follows.any((f) => f.id == programId);

  bool isSaved(Track track) => songs.any((s) => s.id == track.id);

  /// Program on air at [now] and when it began, or null between shows.
  ({Program program, DateTime since})? onAir(String stationId, DateTime now) {
    for (final program in programs) {
      if (program.stationId != stationId) continue;
      final since = program.airingSince(now);
      if (since != null) return (program: program, since: since);
    }
    return null;
  }

  /// The next program to start on a station, or null when it has none.
  ({Program program, DateTime at})? upNext(String stationId, DateTime now) {
    final upcoming = [
      for (final p in programs)
        if (p.stationId == stationId) (program: p, at: p.nextStart(now)),
    ]..sort((a, b) => a.at.compareTo(b.at));
    return upcoming.firstOrNull;
  }

  /// Programs starting on [day], earliest first.
  List<({Program program, DateTime at})> schedule(
    DateTime day, {
    String? stationId,
  }) => [
    for (final p in programs)
      if (stationId == null || p.stationId == stationId)
        if (p.startOn(day) case final at?) (program: p, at: at),
  ]..sort((a, b) => a.at.compareTo(b.at));

  Play? playing(Station station, DateTime now) =>
      Playlist.at(station, now, tracks);

  List<Play> recentPlays(Station station, DateTime now) =>
      Playlist.recent(station, now, tracks);

  /// The recording covering the episode of [program] starting at [at].
  Recording? recordingOf(Program program, DateTime at) => recordings
      .where((r) => r.programId == program.id && r.startsAt == at)
      .firstOrNull;
}
