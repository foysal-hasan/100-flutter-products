import 'package:kidscount/core/core.dart';

import 'skill.dart';

/// One finished game of a player.
class Session extends Entity {
  const Session({
    required this.id,
    required this.playerId,
    required this.skill,
    required this.correct,
    required this.total,
    required this.seconds,
    required this.playedAt,
    this.levelId,
    this.mistakes = const [],
  });

  @override
  final String id;
  final String playerId;

  /// Null for free practice.
  final String? levelId;
  final Skill skill;

  /// Tasks solved at the first try.
  final int correct;
  final int total;
  final int seconds;
  final DateTime playedAt;

  /// Short descriptions of tasks that needed help, for parents.
  final List<String> mistakes;

  /// One to three stars, depending on accuracy. Finishing always earns one.
  int get stars {
    final ratio = total == 0 ? 0 : correct / total;
    return ratio >= 0.9
        ? 3
        : ratio >= 0.6
        ? 2
        : 1;
  }

  @override
  List<Object?> get props => [
    id,
    playerId,
    levelId,
    skill,
    correct,
    total,
    seconds,
    playedAt,
    mistakes,
  ];
}

int totalStars(Iterable<Session> sessions) =>
    sessions.fold(0, (sum, s) => sum + s.stars);

double accuracy(Iterable<Session> sessions) {
  final total = sessions.fold(0, (sum, s) => sum + s.total);
  return total == 0 ? 0 : sessions.fold(0, (sum, s) => sum + s.correct) / total;
}

enum Mastery {
  untouched('Not started'),
  exploring('Exploring'),
  practising('Getting there'),
  confident('Confident');

  const Mastery(this.label);
  final String label;
}

/// Judged on the last five games of a skill, so early struggles fade.
Mastery masteryOf(Iterable<Session> sessions) {
  final recent =
      (sessions.toList()..sort((a, b) => b.playedAt.compareTo(a.playedAt)))
          .take(5)
          .toList();
  if (recent.isEmpty) return Mastery.untouched;
  final rate = accuracy(recent);
  if (recent.length >= 2 && rate >= 0.85) return Mastery.confident;
  return rate >= 0.6 ? Mastery.practising : Mastery.exploring;
}

/// Seconds played on each of the last seven days, today last.
List<int> weekOfPlay(Iterable<Session> sessions, DateTime now) => [
  for (var back = 6; back >= 0; back--)
    sessions
        .where(
          (s) => s.playedAt.isSameDay(
            DateTime(now.year, now.month, now.day - back),
          ),
        )
        .fold(0, (sum, s) => sum + s.seconds),
];
