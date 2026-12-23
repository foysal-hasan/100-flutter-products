import 'dart:async';

import 'package:calmspace/core/core.dart';

class PracticeState extends Equatable {
  const PracticeState({this.elapsed = 0, this.running = false});

  final int elapsed;
  final bool running;

  @override
  List<Object?> get props => [elapsed, running];
}

/// One-second practice clock that stops itself at [totalSeconds].
class PracticeCubit extends Cubit<PracticeState> {
  PracticeCubit(this.totalSeconds, {bool autoStart = false})
    : super(const PracticeState()) {
    if (autoStart) start();
  }

  final int totalSeconds;
  Timer? _timer;

  double get progress =>
      totalSeconds == 0 ? 0 : (state.elapsed / totalSeconds).clamp(0.0, 1.0);
  bool get isDone => state.elapsed >= totalSeconds;

  void start() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
    emit(PracticeState(elapsed: state.elapsed, running: true));
  }

  void tick() {
    final next = state.elapsed + 1;
    if (next >= totalSeconds) _timer?.cancel();
    emit(PracticeState(elapsed: next, running: next < totalSeconds));
  }

  /// Adds time that passed while the app was in the background.
  void catchUp(Duration away) {
    if (!state.running || away.inSeconds < 1) return;
    final next = (state.elapsed + away.inSeconds).clamp(0, totalSeconds);
    if (next >= totalSeconds) _timer?.cancel();
    emit(PracticeState(elapsed: next, running: next < totalSeconds));
  }

  void pause() {
    _timer?.cancel();
    emit(PracticeState(elapsed: state.elapsed));
  }

  void reset() {
    _timer?.cancel();
    emit(const PracticeState());
  }

  void seek(double progress) => emit(
    PracticeState(
      elapsed: (progress * totalSeconds).round().clamp(0, totalSeconds - 1),
      running: state.running,
    ),
  );

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
