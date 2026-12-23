import 'package:lingoleap/core/core.dart';

/// Another learner in this week's league.
class Rival extends Entity {
  const Rival({
    required this.id,
    required this.name,
    required this.learning,
    required this.streak,
    required this.dailyXp,
  });

  @override
  final String id;
  final String name;
  final String learning;
  final int streak;

  /// XP per weekday, Monday first.
  final List<int> dailyXp;

  int weekXp(DateTime now) =>
      dailyXp.take(now.weekday).fold(0, (sum, xp) => sum + xp);

  @override
  List<Object?> get props => [id, name, learning, streak, dailyXp];
}

class Standing extends Equatable {
  const Standing({
    required this.rank,
    required this.name,
    required this.xp,
    this.rival,
  });

  final int rank;
  final String name;
  final int xp;

  /// Null for the learner.
  final Rival? rival;

  bool get isMe => rival == null;

  @override
  List<Object?> get props => [rank, name, xp, rival];
}

const promotionPlaces = 5;
const demotionPlaces = 3;

/// Ranks by weekly XP; on a tie the learner is listed first.
List<Standing> standings({
  required List<Rival> rivals,
  required String myName,
  required int myXp,
  required DateTime now,
}) {
  final rows = [
    (name: myName, xp: myXp, rival: null as Rival?),
    for (final r in rivals) (name: r.name, xp: r.weekXp(now), rival: r),
  ];
  rows.sort((a, b) {
    final byXp = b.xp.compareTo(a.xp);
    if (byXp != 0) return byXp;
    if (a.rival == null) return -1;
    if (b.rival == null) return 1;
    return a.name.compareTo(b.name);
  });
  return [
    for (final (i, row) in rows.indexed)
      Standing(rank: i + 1, name: row.name, xp: row.xp, rival: row.rival),
  ];
}

/// Midnight at the end of Sunday.
DateTime leagueEnds(DateTime now) =>
    DateTime(now.year, now.month, now.day + 8 - now.weekday);
