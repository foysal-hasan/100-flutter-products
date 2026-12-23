import 'dart:math';

import 'package:quizarena/core/core.dart';

import 'question.dart';
import 'scoring.dart';

enum DuelStatus {
  yourTurn('Your turn'),
  waiting('Waiting'),
  won('Won'),
  lost('Lost'),
  draw('Draw'),
  expired('Expired');

  const DuelStatus(this.label);

  final String label;

  bool get isFinished => this != yourTurn && this != waiting;
}

/// Same questions for two players, each playing when it suits them.
class Duel extends Entity {
  const Duel({
    required this.id,
    required this.opponentId,
    required this.questionIds,
    required this.createdAt,
    required this.theirPoints,
    required this.repliesAt,
    this.category,
    this.myPoints = const [],
    this.startedByMe = true,
  });

  static const duration = Duration(hours: 48);
  static const length = 5;

  @override
  final String id;
  final String opponentId;

  /// Null for mixed questions.
  final QuizCategory? category;
  final List<String> questionIds;
  final DateTime createdAt;

  /// Points per question; empty until played.
  final List<int> myPoints;
  final List<int> theirPoints;

  /// When the opponent's answers become visible.
  final DateTime repliesAt;
  final bool startedByMe;

  DateTime get expiresAt => createdAt.add(duration);
  int get myTotal => myPoints.fold(0, (a, b) => a + b);
  int get theirTotal => theirPoints.fold(0, (a, b) => a + b);

  bool hasReplied(DateTime now) => !now.isBefore(repliesAt);

  DuelStatus statusAt(DateTime now) {
    if (myPoints.isEmpty) {
      return now.isBefore(expiresAt) ? DuelStatus.yourTurn : DuelStatus.expired;
    }
    if (!hasReplied(now)) return DuelStatus.waiting;
    return switch (myTotal.compareTo(theirTotal)) {
      0 => DuelStatus.draw,
      > 0 => DuelStatus.won,
      _ => DuelStatus.lost,
    };
  }

  Duel play(
    List<int> points,
    DateTime now, {
    Duration replyIn = Duration.zero,
  }) {
    // An opponent who already answered does not answer again.
    final reply = hasReplied(now) ? repliesAt : now.add(replyIn);
    return Duel(
      id: id,
      opponentId: opponentId,
      category: category,
      questionIds: questionIds,
      createdAt: createdAt,
      myPoints: points,
      theirPoints: theirPoints,
      repliesAt: reply,
      startedByMe: startedByMe,
    );
  }

  @override
  List<Object?> get props => [
    id,
    opponentId,
    category,
    questionIds,
    createdAt,
    myPoints,
    theirPoints,
    repliesAt,
    startedByMe,
  ];
}

/// Plausible points of an opponent. [skill] is the chance of a right answer
/// to a medium question.
List<int> simulateOpponent(
  List<Question> questions, {
  required double skill,
  required int seed,
}) {
  final random = Random(seed);
  var streak = 0;
  return [
    for (final question in questions)
      () {
        final shift = switch (question.difficulty) {
          Difficulty.easy => 0.15,
          Difficulty.medium => 0.0,
          Difficulty.hard => -0.15,
        };
        if (random.nextDouble() >= skill + shift) {
          streak = 0;
          return 0;
        }
        return answerPoints(
          difficulty: question.difficulty,
          secondsLeft: 6 + random.nextInt(10),
          secondsTotal: 20,
          streak: streak++,
        );
      }(),
  ];
}

typedef HeadToHead = ({int won, int lost, int drawn});

HeadToHead headToHead(List<Duel> duels, DateTime now) {
  int count(DuelStatus status) =>
      duels.where((d) => d.statusAt(now) == status).length;
  return (
    won: count(DuelStatus.won),
    lost: count(DuelStatus.lost) + count(DuelStatus.expired),
    drawn: count(DuelStatus.draw),
  );
}
