import 'package:mathsprint/core/core.dart';

/// Result of a duel on one device.
class DuelResult extends Entity {
  const DuelResult({
    required this.id,
    required this.firstId,
    required this.secondId,
    required this.firstScore,
    required this.secondScore,
    required this.at,
  });

  @override
  final String id;
  final String firstId;
  final String secondId;
  final int firstScore;
  final int secondScore;
  final DateTime at;

  String get winnerId => firstScore > secondScore ? firstId : secondId;

  bool isBetween(String a, String b) =>
      (firstId == a && secondId == b) || (firstId == b && secondId == a);

  @override
  List<Object?> get props => [
    id,
    firstId,
    secondId,
    firstScore,
    secondScore,
    at,
  ];
}

/// Wins of [a] and [b] against each other.
(int, int) headToHead(Iterable<DuelResult> duels, String a, String b) {
  final shared = duels.where((d) => d.isBetween(a, b)).toList();
  final wins = shared.where((d) => d.winnerId == a).length;
  return (wins, shared.length - wins);
}
