import 'package:lingoleap/core/core.dart';

const maxHearts = 5;
const heartRefill = Duration(minutes: 30);
const maxFreezes = 2;

enum ShopItem {
  hearts('Heart refill', 'Back to five hearts right away', 40),
  freeze('Streak freeze', 'Covers one missed day, automatically', 80),
  boost('Double XP', 'Doubles the XP of your next session', 60);

  const ShopItem(this.title, this.description, this.price);

  final String title;
  final String description;
  final int price;
}

DateTime dayBefore(DateTime day, [int days = 1]) =>
    DateTime(day.year, day.month, day.day - days);

/// Learner progress and wallet. Hearts regenerate one per [heartRefill].
class Learner extends Entity {
  const Learner({
    required this.id,
    required this.hearts,
    required this.heartsUpdatedAt,
    this.gems = 0,
    this.freezes = 0,
    this.boosts = 0,
    this.completed = const {},
    this.stories = const {},
    this.xpByDay = const {},
    this.frozenDays = const {},
    this.claimed = const {},
    this.readNotices = const {},
  });

  @override
  final String id;
  final int hearts;
  final DateTime heartsUpdatedAt;
  final int gems;
  final int freezes;
  final int boosts;
  final Set<String> completed;
  final Set<String> stories;

  /// Earned XP keyed by calendar day.
  final Map<DateTime, int> xpByDay;
  final Set<DateTime> frozenDays;

  /// Ids of quest and achievement rewards already collected.
  final Set<String> claimed;
  final Set<String> readNotices;

  int get totalXp => xpByDay.values.fold(0, (sum, xp) => sum + xp);

  int xpOn(DateTime day) => xpByDay[day.dateOnly] ?? 0;

  /// XP earned since Monday.
  int weekXp(DateTime now) => [
    for (var i = 0; i < now.weekday; i++) xpOn(dayBefore(now, i)),
  ].fold(0, (sum, xp) => sum + xp);

  int _refilled(DateTime now) =>
      now.difference(heartsUpdatedAt).inMinutes ~/ heartRefill.inMinutes;

  int heartsAt(DateTime now) => (hearts + _refilled(now)).clamp(0, maxHearts);

  /// Null when all hearts are full.
  Duration? nextHeartIn(DateTime now) {
    if (heartsAt(now) >= maxHearts) return null;
    return heartsUpdatedAt
        .add(heartRefill * (_refilled(now) + 1))
        .difference(now);
  }

  /// Keeps partial refill progress unless hearts were full.
  DateTime _anchor(DateTime now) => heartsAt(now) >= maxHearts
      ? now
      : heartsUpdatedAt.add(heartRefill * _refilled(now));

  Learner loseHeart(DateTime now) => copyWith(
    hearts: (heartsAt(now) - 1).clamp(0, maxHearts),
    heartsUpdatedAt: _anchor(now),
  );

  Learner gainHeart(DateTime now) => copyWith(
    hearts: (heartsAt(now) + 1).clamp(0, maxHearts),
    heartsUpdatedAt: _anchor(now),
  );

  /// Consecutive active days ending today, or yesterday if today is still
  /// open. Frozen days keep the chain alive without adding to it.
  int streakAt(DateTime now) {
    var day = now.dateOnly;
    if (xpOn(day) == 0) day = dayBefore(day);
    var count = 0;
    while (xpOn(day) > 0 || frozenDays.contains(day)) {
      if (xpOn(day) > 0) count++;
      day = dayBefore(day);
    }
    return count;
  }

  int get longestStreak {
    var best = 0;
    for (final day in xpByDay.keys) {
      if (xpOn(day) == 0) continue;
      final streak = streakAt(day);
      if (streak > best) best = streak;
    }
    return best;
  }

  /// Spends freezes on days missed since the last active day. Does nothing
  /// when there are not enough to save the streak.
  Learner coverMissedDays(DateTime now) {
    final missed = <DateTime>[];
    var day = dayBefore(now.dateOnly);
    while (xpOn(day) == 0 && !frozenDays.contains(day)) {
      missed.add(day);
      if (missed.length > freezes) return this;
      day = dayBefore(day);
    }
    return missed.isEmpty
        ? this
        : copyWith(
            freezes: freezes - missed.length,
            frozenDays: {...frozenDays, ...missed},
          );
  }

  Learner earn(int xp, DateTime now) =>
      copyWith(xpByDay: {...xpByDay, now.dateOnly: xpOn(now) + xp});

  /// Why [item] cannot be bought right now, or null when it can.
  String? blockReason(ShopItem item, DateTime now) => switch (item) {
    ShopItem.hearts when heartsAt(now) >= maxHearts => 'Hearts are full',
    ShopItem.freeze when freezes >= maxFreezes => 'You hold the maximum',
    ShopItem.boost when boosts > 0 => 'Active for your next session',
    _ when gems < item.price => 'Need ${item.price - gems} more gems',
    _ => null,
  };

  Learner buy(ShopItem item, DateTime now) {
    if (blockReason(item, now) != null) return this;
    final paid = copyWith(gems: gems - item.price);
    return switch (item) {
      ShopItem.hearts => paid.copyWith(hearts: maxHearts, heartsUpdatedAt: now),
      ShopItem.freeze => paid.copyWith(freezes: freezes + 1),
      ShopItem.boost => paid.copyWith(boosts: boosts + 1),
    };
  }

  /// Adds [gems] once per reward [id].
  Learner claim(String id, int gems) => claimed.contains(id)
      ? this
      : copyWith(gems: this.gems + gems, claimed: {...claimed, id});

  Learner copyWith({
    int? hearts,
    DateTime? heartsUpdatedAt,
    int? gems,
    int? freezes,
    int? boosts,
    Set<String>? completed,
    Set<String>? stories,
    Map<DateTime, int>? xpByDay,
    Set<DateTime>? frozenDays,
    Set<String>? claimed,
    Set<String>? readNotices,
  }) => Learner(
    id: id,
    hearts: hearts ?? this.hearts,
    heartsUpdatedAt: heartsUpdatedAt ?? this.heartsUpdatedAt,
    gems: gems ?? this.gems,
    freezes: freezes ?? this.freezes,
    boosts: boosts ?? this.boosts,
    completed: completed ?? this.completed,
    stories: stories ?? this.stories,
    xpByDay: xpByDay ?? this.xpByDay,
    frozenDays: frozenDays ?? this.frozenDays,
    claimed: claimed ?? this.claimed,
    readNotices: readNotices ?? this.readNotices,
  );

  @override
  List<Object?> get props => [
    id,
    hearts,
    heartsUpdatedAt,
    gems,
    freezes,
    boosts,
    completed,
    stories,
    xpByDay,
    frozenDays,
    claimed,
    readNotices,
  ];
}
