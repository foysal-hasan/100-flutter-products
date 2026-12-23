import 'package:codekata/core/core.dart';

import 'challenge.dart';
import 'kata.dart';

/// Practice on one calendar day; [id] is `yyyy-MM-dd`.
class PracticeDay extends Entity {
  const PracticeDay({
    required this.id,
    this.answers = 0,
    this.correct = 0,
    this.points = 0,
  });

  @override
  final String id;
  final int answers;
  final int correct;
  final int points;

  static String idOf(DateTime day) => Fmt.pattern('yyyy-MM-dd', day);

  PracticeDay plus({int answers = 0, int correct = 0, int points = 0}) =>
      PracticeDay(
        id: id,
        answers: this.answers + answers,
        correct: this.correct + correct,
        points: this.points + points,
      );

  @override
  List<Object?> get props => [id, answers, correct, points];
}

class SprintResult extends Entity {
  const SprintResult({
    required this.id,
    required this.track,
    required this.correct,
    required this.total,
    required this.at,
  });

  @override
  final String id;
  final String track;
  final int correct;
  final int total;
  final DateTime at;

  @override
  List<Object?> get props => [id, track, correct, total, at];
}

/// Days in a row with practice. An unfinished today does not break it.
int currentStreak(Iterable<PracticeDay> days, DateTime now) {
  final active = {
    for (final d in days)
      if (d.points > 0 || d.answers > 0) d.id,
  };
  bool on(int back) => active.contains(
    PracticeDay.idOf(DateTime(now.year, now.month, now.day - back)),
  );
  var back = on(0) ? 0 : 1;
  var streak = 0;
  while (on(back)) {
    streak++;
    back++;
  }
  return streak;
}

typedef Rank = ({String name, int from, int? next});

/// Rank for a number of [points]. The last rank has no next step.
Rank rankFor(int points) {
  const steps = [0, 50, 150, 300, 600, 1000, 1600, 2400, 3600];
  const names = [
    '8 kyu',
    '7 kyu',
    '6 kyu',
    '5 kyu',
    '4 kyu',
    '3 kyu',
    '2 kyu',
    '1 kyu',
    '1 dan',
  ];
  final i = steps.lastIndexWhere((s) => points >= s);
  return (
    name: names[i],
    from: steps[i],
    next: i + 1 < steps.length ? steps[i + 1] : null,
  );
}

typedef TopicScore = ({String topic, int seen, int correct});

/// Topics answered at least [minimum] times, weakest first.
List<TopicScore> topicScores(
  Iterable<Kata> katas,
  Map<String, Recall> recalls, {
  int minimum = 2,
}) {
  final seen = <String, int>{};
  final correct = <String, int>{};
  for (final k in katas) {
    final r = recalls[k.id];
    if (r == null || r.seen == 0) continue;
    seen[k.topic] = (seen[k.topic] ?? 0) + r.seen;
    correct[k.topic] = (correct[k.topic] ?? 0) + r.correct;
  }
  return [
    for (final e in seen.entries)
      if (e.value >= minimum)
        (topic: e.key, seen: e.value, correct: correct[e.key]!),
  ]..sort((a, b) => (a.correct / a.seen).compareTo(b.correct / b.seen));
}

/// The challenge of the day: an unsolved one while there are any, the same all
/// day unless it gets solved today.
Challenge? dailyChallenge(
  List<Challenge> challenges,
  Map<String, Attempt> attempts,
  DateTime now,
) {
  final today = now.dateOnly;
  final open = [
    for (final c in challenges)
      if (attempts[c.id]?.solvedAt case final solved
          when solved == null || !solved.isBefore(today))
        c,
  ]..sort((a, b) => a.difficulty.index.compareTo(b.difficulty.index));
  final pool = open.isEmpty ? challenges : open.take(4).toList();
  if (pool.isEmpty) return null;
  final day = DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime.utc(2024)).inDays;
  return pool[day % pool.length];
}

typedef Award = ({String title, String how, double progress});

/// Badges with how close the learner is, from 0 to 1.
List<Award> badgesFor({
  required List<Challenge> challenges,
  required Map<String, Attempt> attempts,
  required List<Kata> katas,
  required Map<String, Recall> recalls,
  required List<PracticeDay> days,
  required List<SprintResult> sprints,
  required DateTime now,
}) {
  final solved = challenges.where((c) => attempts[c.id]?.isSolved ?? false);
  final unaided = solved.where(
    (c) => attempts[c.id]!.hintsUsed == 0 && !attempts[c.id]!.sawSolution,
  );
  final tracks = {for (final k in katas) k.track};
  final known = {
    for (final k in katas)
      if (recalls[k.id]?.isKnown ?? false) k.track,
  };
  final best = sprints.fold(0, (b, s) => s.correct > b ? s.correct : b);
  double part(int have, int need) => (have / need).clamp(0.0, 1.0);
  return [
    (
      title: 'First pass',
      how: 'Solve a challenge',
      progress: part(solved.length, 1),
    ),
    (
      title: 'On your own',
      how: 'Solve 5 challenges without hints',
      progress: part(unaided.length, 5),
    ),
    (
      title: 'Week streak',
      how: 'Practise 7 days in a row',
      progress: part(currentStreak(days, now), 7),
    ),
    (
      title: 'Polyglot',
      how: 'Know a question in every track',
      progress: tracks.isEmpty ? 0 : part(known.length, tracks.length),
    ),
    (
      title: 'Quick eye',
      how: '12 right answers in one sprint',
      progress: part(best, 12),
    ),
    (
      title: 'Deep end',
      how: 'Solve a 5 kyu challenge',
      progress: part(
        solved.where((c) => c.difficulty == Difficulty.hard).length,
        1,
      ),
    ),
  ];
}
