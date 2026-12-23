import 'dart:async';

import 'package:moodlight/core/core.dart';

import '../../domain/calm.dart';

class BreathState extends Equatable {
  const BreathState({required this.elapsed, required this.isPaused});

  /// Whole seconds breathed.
  final int elapsed;
  final bool isPaused;

  @override
  List<Object?> get props => [elapsed, isPaused];
}

/// Counts the seconds of one breathing session.
class BreathCubit extends Cubit<BreathState> {
  BreathCubit({required this.pattern, required int minutes})
    : total = pattern.roundsFor(minutes) * pattern.roundSeconds,
      super(const BreathState(elapsed: 0, isPaused: false)) {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }

  final BreathPattern pattern;

  /// Length in seconds, always whole rounds.
  final int total;
  late final Timer _timer;

  bool get isDone => state.elapsed >= total;

  void tick() {
    if (state.isPaused || isDone) return;
    emit(BreathState(elapsed: state.elapsed + 1, isPaused: false));
  }

  void togglePause() =>
      emit(BreathState(elapsed: state.elapsed, isPaused: !state.isPaused));

  @override
  Future<void> close() {
    _timer.cancel();
    return super.close();
  }
}
