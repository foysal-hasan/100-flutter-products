import 'package:recordbox/core/core.dart';

import 'record.dart';

/// One listen on the turntable.
class Spin extends Entity {
  const Spin({
    required this.id,
    required this.recordId,
    required this.at,
    required this.sides,
    required this.seconds,
  });

  @override
  final String id;
  final String recordId;
  final DateTime at;
  final List<String> sides;
  final int seconds;

  /// A shorter play is a sound check and is not logged.
  static const minimumSeconds = 60;

  @override
  List<Object?> get props => [id, recordId, at, sides, seconds];
}

/// A fitted stylus. The latest one is on the turntable.
class Stylus extends Entity {
  const Stylus({
    required this.id,
    required this.name,
    required this.fittedAt,
    required this.lifeHours,
    this.priorHours = 0,
  });

  @override
  final String id;
  final String name;
  final DateTime fittedAt;

  /// Playing hours the maker recommends before replacement.
  final int lifeHours;

  /// Hours already played when it was fitted.
  final int priorHours;

  double hoursUsed(List<Spin> spins) =>
      priorHours +
      spins
              .where((s) => !s.at.isBefore(fittedAt))
              .fold<int>(0, (sum, s) => sum + s.seconds) /
          3600;

  /// Zero when new, one when due for replacement.
  double wear(List<Spin> spins) => hoursUsed(spins) / lifeHours;

  @override
  List<Object?> get props => [id, name, fittedAt, lifeHours, priorHours];
}

/// Position of the needle on one side.
class NeedlePosition extends Equatable {
  const NeedlePosition({
    required this.track,
    required this.number,
    required this.intoTrack,
  });

  /// Finds the track playing [elapsed] seconds into [side], or null past the
  /// run-out groove.
  static NeedlePosition? at(VinylRecord record, String side, int elapsed) {
    var start = 0;
    for (final (i, track) in record.tracksOn(side).indexed) {
      if (elapsed < start + track.seconds) {
        return NeedlePosition(
          track: track,
          number: i + 1,
          intoTrack: elapsed - start,
        );
      }
      start += track.seconds;
    }
    return null;
  }

  final Track track;
  final int number;
  final int intoTrack;

  @override
  List<Object?> get props => [track, number, intoTrack];
}
