import 'package:moodlight/core/core.dart';

import 'mood_entry.dart';

enum BreathStep {
  inhale('Breathe in'),
  hold('Hold'),
  exhale('Breathe out'),
  rest('Rest');

  const BreathStep(this.label);

  final String label;
}

enum BreathPattern {
  even('Even breath', 'A steady rhythm for any moment', [
    (BreathStep.inhale, 5),
    (BreathStep.exhale, 5),
  ]),
  box('Box breath', 'Four equal sides to gather focus', [
    (BreathStep.inhale, 4),
    (BreathStep.hold, 4),
    (BreathStep.exhale, 4),
    (BreathStep.rest, 4),
  ]),
  long('Long exhale', 'Slow out-breaths before sleep', [
    (BreathStep.inhale, 4),
    (BreathStep.hold, 2),
    (BreathStep.exhale, 6),
  ]);

  const BreathPattern(this.label, this.description, this.steps);

  final String label;
  final String description;

  /// Steps of one round with their length in seconds.
  final List<(BreathStep, int)> steps;

  int get roundSeconds => steps.fold(0, (sum, s) => sum + s.$2);

  /// Whole rounds that come closest to [minutes].
  int roundsFor(int minutes) => (minutes * 60 / roundSeconds).round();

  /// Step and seconds left in it after [elapsed] seconds.
  ({BreathStep step, int left, int length, int round}) at(int elapsed) {
    var rest = elapsed % roundSeconds;
    for (final (step, length) in steps) {
      if (rest < length) {
        return (
          step: step,
          left: length - rest,
          length: length,
          round: elapsed ~/ roundSeconds + 1,
        );
      }
      rest -= length;
    }
    throw StateError('A pattern needs at least one step');
  }
}

class CalmSession extends Entity {
  const CalmSession({
    required this.id,
    required this.pattern,
    required this.seconds,
    required this.at,
    required this.before,
    this.after,
  });

  @override
  final String id;
  final BreathPattern pattern;
  final int seconds;
  final DateTime at;
  final Mood before;

  /// Mood afterwards, when the user answered.
  final Mood? after;

  @override
  List<Object?> get props => [id, pattern, seconds, at, before, after];
}

/// Average change in mood over answered sessions; null without any.
double? averageLift(Iterable<CalmSession> sessions) {
  final changes = [
    for (final s in sessions)
      if (s.after case final after?) after.score - s.before.score,
  ];
  return changes.isEmpty
      ? null
      : changes.reduce((a, b) => a + b) / changes.length;
}

enum SupportKind {
  person('Someone to call'),
  thing('Something that helps');

  const SupportKind(this.label);

  final String label;
}

/// A line of the user's own support plan.
class SupportItem extends Entity {
  const SupportItem({
    required this.id,
    required this.kind,
    required this.title,
    this.detail = '',
  });

  @override
  final String id;
  final SupportKind kind;
  final String title;

  /// Phone number or a note to self.
  final String detail;

  @override
  List<Object?> get props => [id, kind, title, detail];
}
