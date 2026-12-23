import 'package:fastwindow/core/core.dart';

import 'fast.dart';
import 'fast_stats.dart';
import 'intake.dart';

enum ChallengeKind {
  fasts('Fasts completed', 'fasts'),
  waterDays('Days with enough water', 'days'),
  mealDays('Days with meals logged', 'days');

  const ChallengeKind(this.label, this.unit);

  final String label;
  final String unit;
}

enum ChallengeStatus { running, done, over }

/// Reach [target] between [from] and [to], both inclusive.
class Challenge extends Entity {
  const Challenge({
    required this.id,
    required this.kind,
    required this.title,
    required this.target,
    required this.from,
    required this.to,
  });

  @override
  final String id;
  final ChallengeKind kind;
  final String title;
  final int target;
  final DateTime from;
  final DateTime to;

  int daysLeft(DateTime now) => DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;

  @override
  List<Object?> get props => [id, kind, title, target, from, to];
}

/// Days of the challenge, or fasts, that count so far, in order.
List<DateTime> challengeHits(
  Challenge challenge, {
  required Iterable<Fast> fasts,
  required Iterable<Drink> drinks,
  required Iterable<Meal> meals,
  required int waterGoal,
}) {
  final from = challenge.from.dateOnly;
  final until = DateTime(
    challenge.to.year,
    challenge.to.month,
    challenge.to.day + 1,
  );
  bool counts(DateTime at) => !at.isBefore(from) && at.isBefore(until);
  final hits = switch (challenge.kind) {
    ChallengeKind.fasts => [
      for (final f in completedFasts(fasts))
        if (counts(f.end!) && f.reachedGoal(f.end!)) f.end!,
    ],
    ChallengeKind.waterDays => [
      for (final day in {
        for (final d in drinks)
          if (counts(d.at)) d.at.dateOnly,
      })
        if (waterOn(day, drinks) >= waterGoal) day,
    ],
    ChallengeKind.mealDays => {
      for (final m in meals)
        if (counts(m.at)) m.at.dateOnly,
    }.toList(),
  };
  return hits..sort();
}

ChallengeStatus challengeStatus(Challenge challenge, int hits, DateTime now) =>
    hits >= challenge.target
    ? ChallengeStatus.done
    : challenge.daysLeft(now) < 0
    ? ChallengeStatus.over
    : ChallengeStatus.running;
