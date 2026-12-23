import 'package:plantora/core/core.dart';

import 'plant.dart';

/// A spot at home where plants live.
class Space extends Entity {
  const Space({
    required this.id,
    required this.name,
    required this.light,
    required this.humidity,
  });

  static const lightLabels = {1: 'Low light', 2: 'Bright', 3: 'Direct sun'};
  static const humidityLabels = {1: 'Dry air', 2: 'Average', 3: 'Humid'};

  @override
  final String id;
  final String name;

  /// From 1 (low) to 3 (direct sun).
  final int light;

  /// From 1 (dry) to 3 (humid).
  final int humidity;

  String get summary =>
      '${lightLabels[light]}, ${humidityLabels[humidity]!.toLowerCase()}';

  @override
  List<Object?> get props => [id, name, light, humidity];
}

enum MatchVerdict {
  great('Great spot'),
  fair('Could work'),
  poor('Not here');

  const MatchVerdict(this.label);

  final String label;
}

/// How well [plant] would do in [space].
class SpaceMatch {
  SpaceMatch(this.space, Plant plant)
    : score = _score(space, plant),
      reason = _reason(space, plant);

  final Space space;

  /// From 0 to 100.
  final int score;
  final String reason;

  MatchVerdict get verdict => score >= 85
      ? MatchVerdict.great
      : score >= 60
      ? MatchVerdict.fair
      : MatchVerdict.poor;

  /// Too little light hurts more than too much, dry air more than humid.
  static int _score(Space space, Plant plant) {
    final light = space.light - plant.light;
    final humidity = space.humidity - plant.humidity;
    return (100 +
            (light < 0 ? light * 35 : light * -20) +
            (humidity < 0 ? humidity * 12 : 0))
        .clamp(0, 100);
  }

  static String _reason(Space space, Plant plant) {
    if (space.light < plant.light) return 'Needs more light than this spot has';
    if (space.light > plant.light) return 'Keep it back from the window';
    if (space.humidity < plant.humidity) {
      return 'Right light, mist it in dry air';
    }
    return 'Light and air are right';
  }

  /// Best spots first.
  static List<SpaceMatch> rank(List<Space> spaces, Plant plant) =>
      [for (final space in spaces) SpaceMatch(space, plant)]
        ..sort((a, b) => b.score.compareTo(a.score));
}
