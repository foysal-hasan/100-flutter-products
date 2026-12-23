import 'package:worldclock/core/core.dart';

/// A saved countdown length such as "Green tea, 3 min".
class TimerPreset extends Entity {
  const TimerPreset({
    required this.id,
    required this.label,
    required this.seconds,
  });

  @override
  final String id;
  final String label;
  final int seconds;

  @override
  List<Object?> get props => [id, label, seconds];
}

/// A countdown that survives restarts because it stores its end instant.
class Countdown extends Equatable {
  const Countdown({
    required this.id,
    required this.label,
    required this.total,
    required this.remaining,
    this.endsAt,
  });

  final String id;
  final String label;
  final Duration total;

  /// Time left while paused.
  final Duration remaining;

  /// Set while running.
  final DateTime? endsAt;

  bool get isRunning => endsAt != null;

  Duration leftAt(DateTime now) {
    if (endsAt == null) return remaining;
    final left = endsAt!.difference(now);
    return left.isNegative ? Duration.zero : left;
  }

  bool isDoneAt(DateTime now) => leftAt(now) == Duration.zero;

  Countdown start(DateTime now) =>
      _with(endsAt: now.add(remaining == Duration.zero ? total : remaining));

  Countdown pause(DateTime now) => _with(remaining: leftAt(now));

  Countdown restart() => _with(remaining: total);

  /// Extends both the time left and the total, so progress stays below one.
  Countdown addMinute(DateTime now) {
    const extra = Duration(minutes: 1);
    return Countdown(
      id: id,
      label: label,
      total: total + extra,
      remaining: remaining + extra,
      endsAt: endsAt == null ? null : now.add(leftAt(now) + extra),
    );
  }

  Countdown _with({Duration? remaining, DateTime? endsAt}) => Countdown(
    id: id,
    label: label,
    total: total,
    remaining: remaining ?? this.remaining,
    endsAt: endsAt,
  );

  @override
  List<Object?> get props => [id, label, total, remaining, endsAt];
}

/// A finished stopwatch run.
class StopwatchSession extends Entity {
  const StopwatchSession({
    required this.id,
    required this.name,
    required this.recordedAt,
    required this.laps,
  });

  @override
  final String id;
  final String name;
  final DateTime recordedAt;

  /// Individual lap times in order.
  final List<Duration> laps;

  Duration get total => laps.fold(Duration.zero, (sum, lap) => sum + lap);
  Duration get average => total ~/ laps.length;
  int get fastest => _indexOf((a, b) => a < b);
  int get slowest => _indexOf((a, b) => a > b);

  int _indexOf(bool Function(Duration a, Duration b) beats) {
    var best = 0;
    for (var i = 1; i < laps.length; i++) {
      if (beats(laps[i], laps[best])) best = i;
    }
    return best;
  }

  String toCsv() => [
    'lap,seconds',
    for (final (i, lap) in laps.indexed)
      '${i + 1},${(lap.inMilliseconds / 1000).toStringAsFixed(2)}',
  ].join('\n');

  StopwatchSession renamed(String name) =>
      StopwatchSession(id: id, name: name, recordedAt: recordedAt, laps: laps);

  @override
  List<Object?> get props => [id, name, recordedAt, laps];
}

/// `0:42.18` with hundredths.
String preciseClock(Duration d) =>
    '${Fmt.clock(d)}.${(d.inMilliseconds % 1000 ~/ 10).toString().padLeft(2, '0')}';
