import 'package:focusdial/core/core.dart';

import 'focus.dart';

/// Everything needed to continue the timer, also after the app was closed.
class TimerState extends Equatable {
  const TimerState({
    this.preset = TimerPreset.classic,
    this.phase = Phase.focus,
    this.elapsed = Duration.zero,
    this.length = const Duration(minutes: 25),
    this.anchor,
    this.startedAt,
    this.completedRounds = 0,
    this.taskId,
    this.distractions = const [],
  });

  factory TimerState.idle(
    TimerPreset preset, {
    String? taskId,
    int completedRounds = 0,
  }) => TimerState(
    preset: preset,
    length: preset.openEnded ? null : Duration(minutes: preset.focus),
    taskId: taskId,
    completedRounds: completedRounds,
  );

  final TimerPreset preset;
  final Phase phase;

  /// Time spent in this phase, pauses excluded.
  final Duration elapsed;

  /// Null while counting up.
  final Duration? length;

  /// When the phase would have begun without pauses. Set while running.
  final DateTime? anchor;

  /// When the phase was first started.
  final DateTime? startedAt;
  final int completedRounds;
  final String? taskId;
  final List<DistractionReason> distractions;

  bool get running => anchor != null;
  bool get untouched => !running && elapsed == Duration.zero;
  bool get isFocus => phase == Phase.focus;

  Duration get remaining {
    final left = (length ?? Duration.zero) - elapsed;
    return left.isNegative ? Duration.zero : left;
  }

  /// What the clock shows: time left, or time spent when counting up.
  Duration get display => length == null
      ? Duration(seconds: elapsed.inSeconds)
      : Duration(seconds: (remaining.inMilliseconds / 1000).ceil());

  /// Moves the phase on to [now].
  TimerState at(DateTime now) =>
      running ? copyWith(elapsed: now.difference(anchor!)) : this;

  bool get isOver => length != null && elapsed >= length!;

  /// Moment at which a running phase with a length ends.
  DateTime? get endsAt =>
      running && length != null ? anchor!.add(length!) : null;

  TimerState copyWith({
    Duration? elapsed,
    Duration? Function()? length,
    DateTime? Function()? anchor,
    DateTime? Function()? startedAt,
    String? Function()? taskId,
    List<DistractionReason>? distractions,
  }) => TimerState(
    preset: preset,
    phase: phase,
    elapsed: elapsed ?? this.elapsed,
    length: length == null ? this.length : length(),
    anchor: anchor == null ? this.anchor : anchor(),
    startedAt: startedAt == null ? this.startedAt : startedAt(),
    completedRounds: completedRounds,
    taskId: taskId == null ? this.taskId : taskId(),
    distractions: distractions ?? this.distractions,
  );

  /// The phase that follows, waiting to be started. [counted] tells whether the
  /// focus round just finished counts towards the long break.
  TimerState advanced({required bool counted}) {
    final rounds = completedRounds + (counted ? 1 : 0);
    final next = isFocus && !counted
        ? Phase.shortBreak
        : nextPhase(phase, rounds, preset.rounds);
    return TimerState(
      preset: preset,
      phase: next,
      completedRounds: rounds,
      taskId: taskId,
      length: switch (next) {
        Phase.focus =>
          preset.openEnded ? null : Duration(minutes: preset.focus),
        _ when preset.openEnded => earnedBreak(elapsed),
        Phase.shortBreak => Duration(minutes: preset.shortBreak),
        Phase.longBreak => Duration(minutes: preset.longBreak),
      },
    );
  }

  /// The session to log for the focus time so far, or null when it is shorter
  /// than a minute.
  FocusSession? toSession({required String id, required bool completed}) {
    if (!isFocus || elapsed.inMinutes < 1 || startedAt == null) return null;
    return FocusSession(
      id: id,
      startedAt: startedAt!,
      minutes: elapsed.inMinutes,
      taskId: taskId,
      completed: completed,
      distractions: distractions,
    );
  }

  @override
  List<Object?> get props => [
    preset,
    phase,
    elapsed,
    length,
    anchor,
    startedAt,
    completedRounds,
    taskId,
    distractions,
  ];
}
