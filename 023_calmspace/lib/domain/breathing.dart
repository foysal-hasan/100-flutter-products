import 'package:calmspace/core/core.dart';

enum BreathPhase {
  inhale('Breathe in'),
  hold('Hold'),
  exhale('Breathe out'),
  rest('Rest');

  const BreathPhase(this.label);

  final String label;
}

class BreathPattern extends Entity {
  const BreathPattern({
    required this.id,
    required this.label,
    required this.benefit,
    required this.seconds,
    this.custom = false,
  });

  static const box = BreathPattern(
    id: 'box',
    label: 'Box',
    benefit: 'Steady focus',
    seconds: [4, 4, 4, 4],
  );
  static const relax = BreathPattern(
    id: 'relax',
    label: '4-7-8',
    benefit: 'Ease into sleep',
    seconds: [4, 7, 8, 0],
  );
  static const coherent = BreathPattern(
    id: 'coherent',
    label: 'Coherent',
    benefit: 'Balance and calm',
    seconds: [5, 0, 5, 0],
  );
  static const release = BreathPattern(
    id: 'release',
    label: 'Long exhale',
    benefit: 'Let go of tension',
    seconds: [4, 0, 7, 1],
  );

  static const builtIn = [box, relax, coherent, release];

  /// Longest supported phase in seconds.
  static const maxPhase = 12;

  @override
  final String id;
  final String label;
  final String benefit;

  /// Seconds for inhale, hold, exhale and rest.
  final List<int> seconds;
  final bool custom;

  int get cycleSeconds => seconds.fold(0, (a, b) => a + b);

  double get breathsPerMinute => cycleSeconds == 0 ? 0 : 60 / cycleSeconds;

  /// Phase and seconds remaining in it after [elapsed] seconds.
  (BreathPhase, int) at(int elapsed) {
    var offset = elapsed % cycleSeconds;
    for (final phase in BreathPhase.values) {
      final length = seconds[phase.index];
      if (offset < length) return (phase, length - offset);
      offset -= length;
    }
    return (BreathPhase.inhale, seconds.first);
  }

  /// Explains why a rhythm is not usable, or null.
  static String? problem(String label, List<int> seconds) {
    if (label.trim().isEmpty) return 'Give your rhythm a name';
    if (seconds[0] < 2) return 'Breathe in for at least 2 seconds';
    if (seconds[2] < 2) return 'Breathe out for at least 2 seconds';
    return null;
  }

  @override
  List<Object?> get props => [id, label, benefit, seconds, custom];
}

/// Silent sitting with a pulse at every interval.
class TimerPreset extends Entity {
  const TimerPreset({
    required this.id,
    required this.name,
    required this.minutes,
    required this.interval,
  });

  @override
  final String id;
  final String name;
  final int minutes;

  /// Minutes between pulses; zero for none.
  final int interval;

  /// True when a pulse is due at [elapsed] seconds. The end has its own.
  bool pulsesAt(int elapsed) =>
      interval > 0 &&
      elapsed > 0 &&
      elapsed < minutes * 60 &&
      elapsed % (interval * 60) == 0;

  @override
  List<Object?> get props => [id, name, minutes, interval];
}
