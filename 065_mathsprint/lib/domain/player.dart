import 'package:mathsprint/core/core.dart';

import 'run.dart';
import 'skill.dart';

const playerIcons = [
  'rocket',
  'cat',
  'bolt',
  'star',
  'ball',
  'leaf',
  'music',
  'anchor',
];

/// A person using this device. Every player has separate levels and runs.
class Player extends Entity {
  const Player({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.createdAt,
    this.levels = const {},
    this.weeklyGoal = 10,
  });

  static const maxPlayers = 6;

  @override
  final String id;
  final String name;
  final String icon;
  final int color;
  final DateTime createdAt;
  final Map<Skill, int> levels;

  /// Runs per week.
  final int weeklyGoal;

  int levelOf(Skill skill) => levels[skill] ?? 1;

  Player withLevel(Skill skill, int level) =>
      copyWith(levels: {...levels, skill: level.clamp(1, maxLevel)});

  Player copyWith({
    String? name,
    String? icon,
    int? color,
    Map<Skill, int>? levels,
    int? weeklyGoal,
  }) => Player(
    id: id,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    createdAt: createdAt,
    levels: levels ?? this.levels,
    weeklyGoal: weeklyGoal ?? this.weeklyGoal,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    icon,
    color,
    createdAt,
    levels,
    weeklyGoal,
  ];
}

/// Seconds per answer needed to move up from [level].
double targetSeconds(int level) => 2.5 + level * 0.6;

const minAnswersForLevel = 12;

/// Level after [run]. Fast and accurate runs move up, two weak runs in a row
/// move down. Practice and custom runs never change the level.
int levelAfter(Run run, {required int current, Run? previous}) {
  if (!run.kind.isRanked || run.skill == null || run.level != current) {
    return current;
  }
  final isReady =
      run.answers.length >= minAnswersForLevel &&
      run.accuracy >= 0.9 &&
      run.secondsPerAnswer <= targetSeconds(current);
  if (isReady) return (current + 1).clamp(1, maxLevel);
  bool isWeak(Run r) => r.answers.length >= 5 && r.accuracy < 0.6;
  final struggles =
      isWeak(run) &&
      previous != null &&
      previous.level == current &&
      isWeak(previous);
  return struggles ? (current - 1).clamp(1, maxLevel) : current;
}
