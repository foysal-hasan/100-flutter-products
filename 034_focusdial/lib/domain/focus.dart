import 'package:focusdial/core/core.dart';

enum Phase {
  focus('Focus'),
  shortBreak('Short break'),
  longBreak('Long break');

  const Phase(this.label);

  final String label;
}

/// A rhythm of focus and rest.
class TimerPreset extends Entity {
  const TimerPreset({
    required this.id,
    required this.name,
    this.focus = 25,
    this.shortBreak = 5,
    this.longBreak = 15,
    this.rounds = 4,
    this.openEnded = false,
  });

  static const classic = TimerPreset(id: 'classic', name: 'Classic');

  @override
  final String id;
  final String name;

  /// Durations in minutes.
  final int focus;
  final int shortBreak;
  final int longBreak;

  /// Focus rounds before a long break.
  final int rounds;

  /// Counts up until stopped. The break is then a fifth of the time worked.
  final bool openEnded;

  String get summary => openEnded
      ? 'Counts up, rest a fifth'
      : '$focus min focus, $shortBreak min rest';

  /// Minutes that [count] rounds take, without the break after the last one.
  int lengthOf(int count) =>
      count * focus +
      [for (var i = 1; i < count; i++) i % rounds == 0 ? longBreak : shortBreak]
          .fold(0, (a, b) => a + b);

  @override
  List<Object?> get props => [
    id,
    name,
    focus,
    shortBreak,
    longBreak,
    rounds,
    openEnded,
  ];
}

/// Length of the break earned by [worked] in an open-ended preset.
Duration earnedBreak(Duration worked) =>
    Duration(minutes: (worked.inMinutes / 5).ceil().clamp(1, 30));

/// The phase after [current], given how many focus rounds are complete.
Phase nextPhase(Phase current, int completedRounds, int roundsPerCycle) {
  if (current != Phase.focus) return Phase.focus;
  return completedRounds > 0 && completedRounds % roundsPerCycle == 0
      ? Phase.longBreak
      : Phase.shortBreak;
}

enum DistractionReason {
  phone('Phone'),
  people('People'),
  thoughts('Own thoughts'),
  noise('Noise'),
  other('Something else');

  const DistractionReason(this.label);

  final String label;
}

class Project extends Entity {
  const Project({
    required this.id,
    required this.name,
    required this.color,
    this.weeklyGoal = 0,
  });

  @override
  final String id;
  final String name;
  final int color;

  /// Minutes per week; zero when there is no goal.
  final int weeklyGoal;

  @override
  List<Object?> get props => [id, name, color, weeklyGoal];
}

class FocusTask extends Entity {
  const FocusTask({
    required this.id,
    required this.title,
    required this.estimate,
    this.projectId,
    this.notes = '',
    this.done = false,
  });

  @override
  final String id;
  final String title;
  final String? projectId;
  final String notes;

  /// Expected number of focus sessions.
  final int estimate;
  final bool done;

  FocusTask copyWith({
    String? title,
    int? estimate,
    String? Function()? projectId,
    String? notes,
    bool? done,
  }) => FocusTask(
    id: id,
    title: title ?? this.title,
    estimate: estimate ?? this.estimate,
    projectId: projectId == null ? this.projectId : projectId(),
    notes: notes ?? this.notes,
    done: done ?? this.done,
  );

  @override
  List<Object?> get props => [id, title, estimate, projectId, notes, done];
}

class FocusSession extends Entity {
  const FocusSession({
    required this.id,
    required this.startedAt,
    required this.minutes,
    this.taskId,
    this.completed = true,
    this.rating = 0,
    this.note = '',
    this.distractions = const [],
  });

  @override
  final String id;
  final DateTime startedAt;

  /// Focused minutes, pauses excluded.
  final int minutes;
  final String? taskId;

  /// False when the round was ended before its time.
  final bool completed;

  /// How focused it felt, 1 to 5. Zero when not rated.
  final int rating;
  final String note;
  final List<DistractionReason> distractions;

  FocusSession copyWith({
    DateTime? startedAt,
    int? minutes,
    String? Function()? taskId,
    int? rating,
    String? note,
    List<DistractionReason>? distractions,
  }) => FocusSession(
    id: id,
    startedAt: startedAt ?? this.startedAt,
    minutes: minutes ?? this.minutes,
    taskId: taskId == null ? this.taskId : taskId(),
    completed: completed,
    rating: rating ?? this.rating,
    note: note ?? this.note,
    distractions: distractions ?? this.distractions,
  );

  @override
  List<Object?> get props => [
    id,
    startedAt,
    minutes,
    taskId,
    completed,
    rating,
    note,
    distractions,
  ];
}

int minutesOn(Iterable<FocusSession> sessions, DateTime day) => sessions
    .where((s) => s.startedAt.isSameDay(day))
    .fold(0, (sum, s) => sum + s.minutes);

/// `2h 05m`, `45m` or `0m`.
String formatMinutes(int minutes) {
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  if (hours == 0) return '${rest}m';
  return rest == 0
      ? '${hours}h'
      : '${hours}h ${rest.toString().padLeft(2, '0')}m';
}
