import 'package:trailmark/core/core.dart';

/// A completed walk. Trail figures are copied so the log never changes later.
class Hike extends Entity {
  const Hike({
    required this.id,
    required this.trailId,
    required this.trailName,
    required this.km,
    required this.gain,
    required this.summit,
    required this.minutes,
    required this.date,
    this.effort = 3,
    this.note = '',
    this.finished = true,
  });

  @override
  final String id;
  final String trailId;
  final String trailName;
  final double km;
  final double gain;
  final double summit;
  final int minutes;
  final DateTime date;

  /// How hard it felt, 1 to 5.
  final int effort;
  final String note;

  /// False when the walk was cut short.
  final bool finished;

  /// Average speed in km/h.
  double get speed => minutes <= 0 ? 0 : km / (minutes / 60);

  bool matches(String query) =>
      '$trailName $note'.toLowerCase().contains(query.trim().toLowerCase());

  Hike copyWith({int? minutes, DateTime? date, int? effort, String? note}) =>
      Hike(
        id: id,
        trailId: trailId,
        trailName: trailName,
        km: km,
        gain: gain,
        summit: summit,
        minutes: minutes ?? this.minutes,
        date: date ?? this.date,
        effort: effort ?? this.effort,
        note: note ?? this.note,
        finished: finished,
      );

  @override
  List<Object?> get props => [
    id,
    trailId,
    trailName,
    km,
    gain,
    summit,
    minutes,
    date,
    effort,
    note,
    finished,
  ];
}

DateTime weekStart(DateTime d) =>
    DateTime(d.year, d.month, d.day - (d.weekday - DateTime.monday));

/// Totals, streaks and records of a hiking log.
class HikeStats {
  HikeStats(this.hikes, this.now);

  final List<Hike> hikes;
  final DateTime now;

  double get km => hikes.fold(0, (sum, h) => sum + h.km);
  double get gain => hikes.fold(0, (sum, h) => sum + h.gain);
  int get minutes => hikes.fold(0, (sum, h) => sum + h.minutes);

  double get kmThisWeek => hikes
      .where((h) => !h.date.isBefore(weekStart(now)))
      .fold(0, (sum, h) => sum + h.km);

  /// Consecutive weeks with a hike. The current week only counts once it has
  /// one, but does not break the streak before.
  int get weekStreak {
    final weeks = {for (final h in hikes) weekStart(h.date)};
    var week = weekStart(now);
    if (!weeks.contains(week)) week = _previous(week);
    var streak = 0;
    while (weeks.contains(week)) {
      streak++;
      week = _previous(week);
    }
    return streak;
  }

  static DateTime _previous(DateTime week) =>
      DateTime(week.year, week.month, week.day - 7);

  /// Kilometres in each of the last [count] months, oldest first.
  List<(DateTime, double)> monthly(int count) => [
    for (var back = count - 1; back >= 0; back--)
      (
        DateTime(now.year, now.month - back),
        hikes
            .where((h) {
              final month = DateTime(now.year, now.month - back);
              return h.date.year == month.year && h.date.month == month.month;
            })
            .fold(0, (sum, h) => sum + h.km),
      ),
  ];

  Hike? get longest => _best((h) => h.km);
  Hike? get highest => _best((h) => h.summit);
  Hike? get biggestClimb => _best((h) => h.gain);

  Hike? _best(double Function(Hike h) score) => hikes.isEmpty
      ? null
      : hikes.reduce((a, b) => score(b) > score(a) ? b : a);

  /// Fastest finished time on [trailId], or null.
  int? bestMinutes(String trailId) {
    final times = [
      for (final h in hikes)
        if (h.trailId == trailId && h.finished) h.minutes,
    ];
    return times.isEmpty ? null : times.reduce((a, b) => a < b ? a : b);
  }
}

/// Milestones computed from the log.
enum Trophy {
  first('First steps', 'Log a hike', Icons.hiking_rounded, 1),
  five('Regular', 'Log 10 hikes', Icons.repeat_rounded, 10),
  hundred('Century', 'Walk 100 km', Icons.route_rounded, 100),
  climber('Climber', 'Climb 5,000 m in total', Icons.trending_up_rounded, 5000),
  summit('High point', 'Stand above 1,500 m', Icons.terrain_rounded, 1500),
  long('Long day', 'Walk 15 km in one go', Icons.straighten_rounded, 15),
  explorer('Explorer', 'Hike 8 different trails', Icons.explore_rounded, 8),
  streak('In rhythm', 'Hike 4 weeks in a row', Icons.bolt_rounded, 4);

  const Trophy(this.title, this.goal, this.icon, this.target);

  final String title;
  final String goal;
  final IconData icon;
  final double target;

  double value(HikeStats s) => switch (this) {
    first || five => s.hikes.length.toDouble(),
    hundred => s.km,
    climber => s.gain,
    summit => s.highest?.summit ?? 0,
    long => s.longest?.km ?? 0,
    explorer => {for (final h in s.hikes) h.trailId}.length.toDouble(),
    streak => s.weekStreak.toDouble(),
  };

  double progress(HikeStats s) => (value(s) / target).clamp(0, 1);
  bool earned(HikeStats s) => value(s) >= target;
}

enum ChallengeKind {
  distance('km'),
  climb('m'),
  hikes('hikes');

  const ChallengeKind(this.unit);

  final String unit;
}

/// A time-boxed goal that hikes count towards.
class Challenge extends Entity {
  const Challenge({
    required this.id,
    required this.title,
    required this.kind,
    required this.target,
    required this.start,
    required this.end,
    this.joined = false,
  });

  @override
  final String id;
  final String title;
  final ChallengeKind kind;
  final double target;
  final DateTime start;

  /// Last day, included.
  final DateTime end;
  final bool joined;

  bool isOver(DateTime now) => now.dateOnly.isAfter(end.dateOnly);
  int daysLeft(DateTime now) =>
      (end.dateOnly.difference(now.dateOnly).inHours / 24).round();

  double value(Iterable<Hike> hikes) {
    final counted = hikes.where(
      (h) =>
          !h.date.dateOnly.isBefore(start.dateOnly) &&
          !h.date.dateOnly.isAfter(end.dateOnly),
    );
    return switch (kind) {
      ChallengeKind.distance => counted.fold(0, (sum, h) => sum + h.km),
      ChallengeKind.climb => counted.fold(0, (sum, h) => sum + h.gain),
      ChallengeKind.hikes => counted.length.toDouble(),
    };
  }

  bool isDone(Iterable<Hike> hikes) => value(hikes) >= target;

  Challenge copyWith({required bool joined}) => Challenge(
    id: id,
    title: title,
    kind: kind,
    target: target,
    start: start,
    end: end,
    joined: joined,
  );

  @override
  List<Object?> get props => [id, title, kind, target, start, end, joined];
}
