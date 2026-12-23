import 'package:radiogarden/core/core.dart';

import 'recording.dart';
import 'station.dart';

/// Uninterrupted listening to one station.
class Session extends Entity {
  const Session({
    required this.id,
    required this.stationId,
    required this.startedAt,
    required this.seconds,
  });

  @override
  final String id;
  final String stationId;
  final DateTime startedAt;
  final int seconds;

  /// Shorter visits are treated as channel surfing and not kept.
  static const minimumSeconds = 30;

  @override
  List<Object?> get props => [id, stationId, startedAt, seconds];
}

/// Listening totals over the [days] calendar days ending with [now].
class ListeningStats {
  ListeningStats(
    List<Session> sessions,
    this._stations, {
    required this.days,
    required this.now,
  }) : sessions = sessions
           .where(
             (s) =>
                 !s.startedAt.isBefore(
                   DateTime(now.year, now.month, now.day - days + 1),
                 ) &&
                 !s.startedAt.isAfter(now),
           )
           .toList();

  final List<Session> sessions;
  final List<Station> _stations;
  final int days;
  final DateTime now;

  int get totalSeconds => sessions.fold(0, (sum, s) => sum + s.seconds);

  /// Seconds per day, oldest first.
  List<int> get perDay => [
    for (var back = days - 1; back >= 0; back--)
      sessions
          .where(
            (s) => s.startedAt.isSameDay(
              DateTime(now.year, now.month, now.day - back),
            ),
          )
          .fold(0, (sum, s) => sum + s.seconds),
  ];

  List<({Station station, int seconds})> get topStations {
    final totals = _sum((s) => s.id);
    return [
      for (final station in _stations)
        if (totals[station.id] case final seconds?)
          (station: station, seconds: seconds),
    ]..sort((a, b) => b.seconds.compareTo(a.seconds));
  }

  List<MapEntry<String, int>> get genres =>
      _sum((s) => s.genre).entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

  double megabytes(int kbps) =>
      megabytesFor(Duration(seconds: totalSeconds), kbps);

  Map<String, int> _sum(String Function(Station station) keyOf) {
    final byId = {for (final s in _stations) s.id: s};
    final totals = <String, int>{};
    for (final session in sessions) {
      final station = byId[session.stationId];
      if (station == null) continue;
      totals.update(
        keyOf(station),
        (total) => total + session.seconds,
        ifAbsent: () => session.seconds,
      );
    }
    return totals;
  }
}

/// `2 h 5 min` or `35 min`.
String describeSeconds(int seconds) {
  final minutes = (seconds / 60).round();
  return minutes < 60
      ? '$minutes min'
      : minutes % 60 == 0
      ? '${minutes ~/ 60} h'
      : '${minutes ~/ 60} h ${minutes % 60} min';
}
