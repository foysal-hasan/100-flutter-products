import 'dart:math' as math;

import 'package:sleepwell/core/core.dart';

enum SleepStage {
  awake('Awake'),
  rem('REM'),
  light('Light'),
  deep('Deep');

  const SleepStage(this.label);

  final String label;
}

/// Things about an evening that may change the night.
enum Factor {
  caffeine('Late caffeine'),
  alcohol('Alcohol'),
  screens('Screens in bed'),
  lateMeal('Late meal'),
  stress('Stress'),
  noise('Noise'),
  exercise('Exercise'),
  reading('Reading'),
  bath('Warm shower'),
  coolRoom('Cool room');

  const Factor(this.label);

  final String label;
}

class Night extends Entity {
  const Night({
    required this.id,
    required this.bedtime,
    required this.wakeTime,
    required this.quality,
    this.latency = 0,
    this.awakenings = 0,
    this.awakeMinutes = 0,
    this.factors = const [],
    this.note = '',
  });

  @override
  final String id;
  final DateTime bedtime;
  final DateTime wakeTime;

  /// Self-rated, 1 to 5.
  final int quality;

  /// Minutes it took to fall asleep.
  final int latency;
  final int awakenings;

  /// Minutes awake in the middle of the night.
  final int awakeMinutes;
  final List<Factor> factors;
  final String note;

  /// Time in bed.
  Duration get duration => wakeTime.difference(bedtime);

  /// Time in bed minus falling asleep and waking up.
  Duration get asleep => Duration(
    minutes: math.max(0, duration.inMinutes - latency - awakeMinutes),
  );

  double get hours => asleep.inMinutes / 60;

  /// Share of the time in bed spent asleep.
  double get efficiency => duration.inMinutes <= 0
      ? 0
      : (asleep.inMinutes / duration.inMinutes).clamp(0, 1);

  int get score => scoreFor(8);

  /// 0 to 100: 45 points for closeness to [goalHours], 25 for efficiency above
  /// 60%, and 30 for how it felt.
  int scoreFor(double goalHours) {
    final length = (1 - (hours - goalHours).abs() / goalHours).clamp(0.0, 1.0);
    final steady = ((efficiency - 0.6) / 0.4).clamp(0.0, 1.0);
    return (45 * length + 25 * steady + 6 * quality).round().clamp(0, 100);
  }

  /// Estimated stage for each quarter hour, following typical 90-minute cycles:
  /// deep sleep dominates early cycles and REM the later ones.
  List<SleepStage> get stages {
    final slots = math.max(1, duration.inMinutes ~/ 15);
    final settle = math.max(1, (latency / 15).round());
    final wakeSlots = {
      for (var i = 1; i <= awakenings; i++)
        settle + (slots - settle) * i ~/ (awakenings + 1),
    };
    return [
      for (var i = 0; i < slots; i++)
        i < settle || wakeSlots.contains(i) ? SleepStage.awake : _stageAt(i),
    ];
  }

  SleepStage _stageAt(int slot) {
    final cycle = slot ~/ 6;
    final position = slot % 6;
    if (position >= 2 && position <= (cycle < 2 ? 4 : 2) && cycle < 4) {
      return SleepStage.deep;
    }
    if (position == 5 || (cycle >= 3 && position == 4)) return SleepStage.rem;
    return SleepStage.light;
  }

  Duration timeIn(SleepStage stage) =>
      Duration(minutes: stages.where((s) => s == stage).length * 15);

  @override
  List<Object?> get props => [
    id,
    bedtime,
    wakeTime,
    quality,
    latency,
    awakenings,
    awakeMinutes,
    factors,
    note,
  ];
}

class Nap extends Entity {
  const Nap({required this.id, required this.start, required this.minutes});

  @override
  final String id;
  final DateTime start;
  final int minutes;

  DateTime get end => start.add(Duration(minutes: minutes));

  /// Long or late naps make the coming night harder.
  String? get warning => start.hour >= 16
      ? 'Late naps can push your bedtime back'
      : minutes > 40
      ? 'Longer than 40 minutes may leave you groggy'
      : null;

  @override
  List<Object?> get props => [id, start, minutes];
}

class Dream extends Entity {
  const Dream({
    required this.id,
    required this.date,
    required this.title,
    required this.text,
    this.vividness = 3,
    this.lucid = false,
  });

  @override
  final String id;

  /// Morning of the night it belongs to.
  final DateTime date;
  final String title;
  final String text;

  /// 1 to 5.
  final int vividness;
  final bool lucid;

  @override
  List<Object?> get props => [id, date, title, text, vividness, lucid];
}

/// Combines a wake-up [date] with clock times, moving bedtime to the previous
/// day when it falls after the wake time.
(DateTime bed, DateTime wake) resolveNight(
  DateTime date, {
  required int bedMinutes,
  required int wakeMinutes,
}) {
  final wake = DateTime(date.year, date.month, date.day, 0, wakeMinutes);
  final dayOffset = bedMinutes >= wakeMinutes ? 1 : 0;
  return (
    DateTime(date.year, date.month, date.day - dayOffset, 0, bedMinutes),
    wake,
  );
}

/// Explains why [night] cannot be saved, or null.
String? nightProblem(
  Night night, {
  required List<Night> nights,
  required List<Nap> naps,
  required DateTime now,
}) {
  if (night.wakeTime.isAfter(now)) return 'You have not woken up yet';
  if (night.duration > const Duration(hours: 16)) {
    return 'Sleep cannot be longer than 16 hours';
  }
  if (night.latency + night.awakeMinutes >= night.duration.inMinutes) {
    return 'That leaves no time asleep';
  }
  bool overlaps(DateTime start, DateTime end) =>
      start.isBefore(night.wakeTime) && end.isAfter(night.bedtime);
  if (nights.any((n) => n.id != night.id && overlaps(n.bedtime, n.wakeTime))) {
    return 'These times overlap a logged night';
  }
  if (naps.any((n) => overlaps(n.start, n.end))) {
    return 'These times overlap a nap';
  }
  return null;
}

String hoursMinutes(Duration d) =>
    '${d.inHours}h ${(d.inMinutes % 60).toString().padLeft(2, '0')}m';
