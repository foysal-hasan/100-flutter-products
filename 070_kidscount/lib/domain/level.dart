import 'package:kidscount/core/core.dart';

import 'session.dart';
import 'skill.dart';

/// One stop on the map.
class Level extends Entity {
  const Level({
    required this.id,
    required this.number,
    required this.world,
    required this.skill,
    required this.max,
    this.variant = 0,
  });

  @override
  final String id;

  /// Position on the map, starting at 1.
  final int number;
  final World world;
  final Skill skill;

  /// Largest number that appears.
  final int max;

  /// Kind of pattern, or the first numeral to write.
  final int variant;

  @override
  List<Object?> get props => [id, number, world, skill, max, variant];
}

/// Best stars of each level a player has finished.
Map<String, int> bestStars(Iterable<Session> sessions) {
  final best = <String, int>{};
  for (final s in sessions) {
    final id = s.levelId;
    if (id == null) continue;
    if (s.stars > (best[id] ?? 0)) best[id] = s.stars;
  }
  return best;
}

/// The first level is always open, others after finishing the one before.
bool isUnlocked(Level level, List<Level> levels, Map<String, int> best) {
  if (level.number == 1 || best.containsKey(level.id)) return true;
  return levels.any(
    (l) => l.number == level.number - 1 && best.containsKey(l.id),
  );
}

/// The first level that is not finished; the last one when all are.
Level? currentLevel(List<Level> levels, Map<String, int> best) {
  final ordered = [...levels]..sort((a, b) => a.number.compareTo(b.number));
  return ordered.where((l) => !best.containsKey(l.id)).firstOrNull ??
      ordered.lastOrNull;
}

/// Level for free practice of [skill]: the hardest one already open, or the
/// easiest.
Level? practiceLevel(Skill skill, List<Level> levels, Map<String, int> best) {
  final mine = levels.where((l) => l.skill == skill).toList()
    ..sort((a, b) => a.number.compareTo(b.number));
  return mine.where((l) => isUnlocked(l, levels, best)).lastOrNull ??
      mine.firstOrNull;
}
