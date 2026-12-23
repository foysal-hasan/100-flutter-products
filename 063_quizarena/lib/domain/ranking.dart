import 'package:quizarena/core/core.dart';

import 'player.dart';

enum RankScope {
  week('This week'),
  ever('All time');

  const RankScope(this.label);

  final String label;
}

class Rank extends Equatable {
  const Rank({
    required this.place,
    required this.name,
    required this.points,
    this.rival,
  });

  final int place;
  final String name;
  final int points;

  /// Null for the signed-in player.
  final Rival? rival;

  bool get isMe => rival == null;

  @override
  List<Object?> get props => [place, name, points, rival];
}

/// Orders players by points. Equal points share a place.
List<Rank> rankPlayers({
  required List<Rival> rivals,
  required String myName,
  required int myPoints,
  required RankScope scope,
  required DateTime now,
  bool friendsOnly = false,
}) {
  final rows =
      <({String name, int points, Rival? rival})>[
        (name: myName, points: myPoints, rival: null),
        for (final r in rivals)
          if (!friendsOnly || r.isFriend)
            (
              name: r.name,
              points: scope == RankScope.week
                  ? r.pointsThisWeek(now)
                  : r.pointsEver(now),
              rival: r,
            ),
      ]..sort((a, b) {
        final byPoints = b.points.compareTo(a.points);
        if (byPoints != 0) return byPoints;
        if (a.rival == null) return -1;
        if (b.rival == null) return 1;
        return a.name.compareTo(b.name);
      });
  return [
    for (final row in rows)
      Rank(
        place: rows.where((r) => r.points > row.points).length + 1,
        name: row.name,
        points: row.points,
        rival: row.rival,
      ),
  ];
}
