import 'package:quizarena/core/core.dart';

import 'question.dart';

enum Lifeline {
  fiftyFifty('50:50', 'Removes two wrong answers', 30),
  extraTime('+10 s', 'Adds ten seconds to the clock', 20),
  skip('Skip', 'Moves on and keeps your streak', 40);

  const Lifeline(this.label, this.description, this.price);

  final String label;
  final String description;
  final int price;
}

/// Wallet and collections of the signed-in player.
class Player extends Entity {
  const Player({
    required this.id,
    this.coins = 0,
    this.lifelines = const {},
    this.savedIds = const {},
    this.claimed = const {},
    this.readNotices = const {},
  });

  static const maxStock = 9;

  @override
  final String id;
  final int coins;
  final Map<Lifeline, int> lifelines;
  final Set<String> savedIds;

  /// Medal rewards already collected.
  final Set<String> claimed;
  final Set<String> readNotices;

  int stockOf(Lifeline lifeline) => lifelines[lifeline] ?? 0;

  /// Why [lifeline] cannot be bought, or null.
  String? blockReason(Lifeline lifeline) {
    if (stockOf(lifeline) >= maxStock) return 'You hold the maximum';
    final missing = lifeline.price - coins;
    return missing > 0 ? 'Need $missing more coins' : null;
  }

  Player buy(Lifeline lifeline) => blockReason(lifeline) != null
      ? this
      : copyWith(
          coins: coins - lifeline.price,
          lifelines: {...lifelines, lifeline: stockOf(lifeline) + 1},
        );

  Player use(Lifeline lifeline) => stockOf(lifeline) == 0
      ? this
      : copyWith(lifelines: {...lifelines, lifeline: stockOf(lifeline) - 1});

  Player claim(String rewardId, int coins) => claimed.contains(rewardId)
      ? this
      : copyWith(coins: this.coins + coins, claimed: {...claimed, rewardId});

  Player toggleSaved(String questionId) => copyWith(
    savedIds: savedIds.contains(questionId)
        ? savedIds.difference({questionId})
        : {...savedIds, questionId},
  );

  Player copyWith({
    int? coins,
    Map<Lifeline, int>? lifelines,
    Set<String>? savedIds,
    Set<String>? claimed,
    Set<String>? readNotices,
  }) => Player(
    id: id,
    coins: coins ?? this.coins,
    lifelines: lifelines ?? this.lifelines,
    savedIds: savedIds ?? this.savedIds,
    claimed: claimed ?? this.claimed,
    readNotices: readNotices ?? this.readNotices,
  );

  @override
  List<Object?> get props => [
    id,
    coins,
    lifelines,
    savedIds,
    claimed,
    readNotices,
  ];
}

/// Another player on the leaderboard.
class Rival extends Entity {
  const Rival({
    required this.id,
    required this.name,
    required this.motto,
    required this.skill,
    required this.favourite,
    required this.earlierPoints,
    required this.weekPoints,
    this.isFriend = false,
  });

  @override
  final String id;
  final String name;
  final String motto;

  /// Chance of a right answer, 0 to 1.
  final double skill;
  final QuizCategory favourite;

  /// Points before this week.
  final int earlierPoints;

  /// Points per weekday, Monday first.
  final List<int> weekPoints;
  final bool isFriend;

  int pointsThisWeek(DateTime now) =>
      weekPoints.take(now.weekday).fold(0, (a, b) => a + b);
  int pointsEver(DateTime now) => earlierPoints + pointsThisWeek(now);

  Rival withFriend({required bool isFriend}) => Rival(
    id: id,
    name: name,
    motto: motto,
    skill: skill,
    favourite: favourite,
    earlierPoints: earlierPoints,
    weekPoints: weekPoints,
    isFriend: isFriend,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    motto,
    skill,
    favourite,
    earlierPoints,
    weekPoints,
    isFriend,
  ];
}
