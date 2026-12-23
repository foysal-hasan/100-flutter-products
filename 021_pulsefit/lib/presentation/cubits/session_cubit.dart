import 'dart:async';

import 'package:pulsefit/core/core.dart';

import '../../domain/session_draft.dart';
import '../../domain/workout.dart';

class SessionState extends Equatable {
  const SessionState({
    this.exerciseIndex = 0,
    this.elapsed = 0,
    this.rest = 0,
    this.restTotal = 0,
    this.paused = false,
    this.sets = const [],
    this.extra = const {},
  });

  final int exerciseIndex;
  final int elapsed;

  /// Remaining rest in seconds; zero while working.
  final int rest;
  final int restTotal;
  final bool paused;
  final List<SetLog> sets;

  /// Sets added on top of the plan, by exercise.
  final Map<String, int> extra;

  /// Working sets completed for [exercise].
  int completed(String exercise) =>
      sets.where((s) => s.exercise == exercise && !s.warmUp).length;

  SessionState copyWith({
    int? exerciseIndex,
    int? elapsed,
    int? rest,
    int? restTotal,
    bool? paused,
    List<SetLog>? sets,
    Map<String, int>? extra,
  }) => SessionState(
    exerciseIndex: exerciseIndex ?? this.exerciseIndex,
    elapsed: elapsed ?? this.elapsed,
    rest: rest ?? this.rest,
    restTotal: restTotal ?? this.restTotal,
    paused: paused ?? this.paused,
    sets: sets ?? this.sets,
    extra: extra ?? this.extra,
  );

  @override
  List<Object?> get props => [
    exerciseIndex,
    elapsed,
    rest,
    restTotal,
    paused,
    sets,
    extra,
  ];
}

/// Drives one live workout: clock, rest countdown and set logging. Time is
/// measured from the wall clock, so it stays right while the app sleeps.
class SessionCubit extends Cubit<SessionState> {
  SessionCubit(
    this.program, {
    this.autoRest = true,
    this.onChanged,
    SessionDraft? draft,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(
         SessionState(
           sets: draft?.sets ?? const [],
           elapsed: draft?.elapsed ?? 0,
         ),
       ) {
    _last = _clock();
    if (draft != null) _advance(state);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }

  final Program program;
  final bool autoRest;

  /// Receives a draft after every change to the logged sets.
  final void Function(SessionDraft draft)? onChanged;
  final DateTime Function() _clock;
  late DateTime _last;
  late final Timer _timer;

  Exercise get exercise => program.exercises[state.exerciseIndex];

  int target(Exercise e) => e.sets + (state.extra[e.name] ?? 0);

  int get targetSets => program.exercises.fold(0, (sum, e) => sum + target(e));

  int get completedSets =>
      program.exercises.fold(0, (sum, e) => sum + state.completed(e.name));

  bool get isComplete => completedSets >= targetSets;

  void tick() {
    final now = _clock();
    final seconds = now.difference(_last).inSeconds;
    if (seconds < 1) return;
    _last = _last.add(Duration(seconds: seconds));
    if (state.paused) return;
    emit(
      state.copyWith(
        elapsed: state.elapsed + seconds,
        rest: (state.rest - seconds).clamp(0, 3600),
      ),
    );
  }

  void togglePause() {
    tick();
    emit(state.copyWith(paused: !state.paused));
  }

  void select(int index) => emit(
    state.copyWith(exerciseIndex: index.clamp(0, program.exercises.length - 1)),
  );

  /// Logs a set, starts the rest timer, and advances once the exercise is done.
  void logSet({
    required double weight,
    required int reps,
    bool warmUp = false,
  }) {
    final current = exercise;
    if (!warmUp && state.completed(current.name) >= target(current)) return;
    final next = state.copyWith(
      sets: [
        ...state.sets,
        SetLog(
          exercise: current.name,
          weight: weight,
          reps: reps,
          warmUp: warmUp,
        ),
      ],
    );
    final rests = autoRest && !warmUp;
    emit(
      next.copyWith(
        rest: rests ? current.restSeconds : 0,
        restTotal: rests ? current.restSeconds : 0,
      ),
    );
    if (isComplete) {
      emit(state.copyWith(rest: 0));
    } else if (!warmUp) {
      _advance(state);
    }
    _publish();
  }

  /// Moves to the next exercise that still has sets to do.
  void _advance(SessionState from) {
    final count = program.exercises.length;
    for (var step = 0; step < count; step++) {
      final index = (from.exerciseIndex + step) % count;
      final e = program.exercises[index];
      if (from.completed(e.name) < target(e)) {
        emit(from.copyWith(exerciseIndex: index));
        return;
      }
    }
  }

  /// Removes and returns the set at [index] of the session log.
  SetLog removeSet(int index) {
    final sets = [...state.sets];
    final removed = sets.removeAt(index);
    emit(state.copyWith(sets: sets));
    _publish();
    return removed;
  }

  void restoreSet(int index, SetLog set) {
    emit(state.copyWith(sets: [...state.sets]..insert(index, set)));
    _publish();
  }

  void addSet() {
    final name = exercise.name;
    emit(
      state.copyWith(
        extra: {...state.extra, name: (state.extra[name] ?? 0) + 1},
      ),
    );
  }

  void skipRest() => emit(state.copyWith(rest: 0));

  void extendRest() => emit(
    state.copyWith(rest: state.rest + 15, restTotal: state.restTotal + 15),
  );

  void _publish() => onChanged?.call(
    SessionDraft(
      program: program,
      sets: state.sets,
      elapsed: state.elapsed,
      savedAt: _clock(),
    ),
  );

  WorkoutLog finish() => WorkoutLog(
    id: newId(),
    title: program.title,
    programId: program.id,
    date: _clock(),
    seconds: state.elapsed,
    sets: state.sets,
  );

  @override
  Future<void> close() {
    _timer.cancel();
    return super.close();
  }
}
