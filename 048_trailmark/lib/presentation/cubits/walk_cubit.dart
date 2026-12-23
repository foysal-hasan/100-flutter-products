import 'dart:async';

import 'package:trailmark/core/core.dart';

import '../../domain/trail.dart';

class WalkState extends Equatable {
  const WalkState({
    this.trail,
    this.km = 0,
    this.elapsed = Duration.zero,
    this.running = false,
    this.planId,
  });

  final Trail? trail;
  final double km;
  final Duration elapsed;
  final bool running;

  /// Plan that started this walk; it is removed once the walk is logged.
  final String? planId;

  bool get isActive => trail != null;
  bool get isFinished => trail != null && km >= trail!.km;
  double get progress => trail == null ? 0 : (km / trail!.km).clamp(0, 1);

  WalkState copyWith({double? km, Duration? elapsed, bool? running}) =>
      WalkState(
        trail: trail,
        km: km ?? this.km,
        elapsed: elapsed ?? this.elapsed,
        running: running ?? this.running,
        planId: planId,
      );

  @override
  List<Object?> get props => [trail, km, elapsed, running, planId];
}

/// Follows a trail. Position is simulated from the hiker's pace and the slope;
/// each real second counts as twenty walked ones.
class WalkCubit extends Cubit<WalkState> {
  WalkCubit() : super(const WalkState());

  static const _tick = Duration(milliseconds: 500);
  static const timeScale = 20;

  Timer? _timer;
  Pace _pace = Pace.steady;

  void start(Trail trail, Pace pace, {String? planId}) {
    if (state.isActive) return;
    _pace = pace;
    emit(WalkState(trail: trail, planId: planId));
    resume();
  }

  void resume() {
    if (!state.isActive || state.isFinished || state.running) return;
    emit(state.copyWith(running: true));
    _timer = Timer.periodic(_tick, (_) => _advance());
  }

  void pause() {
    _timer?.cancel();
    emit(state.copyWith(running: false));
  }

  void _advance() {
    final trail = state.trail!;
    final walked = _tick * timeScale;
    final km =
        state.km +
        speedAt(trail, state.km, _pace) *
            walked.inMilliseconds /
            Duration.millisecondsPerHour;
    emit(
      state.copyWith(
        km: km.clamp(0, trail.km),
        elapsed: state.elapsed + walked,
      ),
    );
    if (state.isFinished) pause();
  }

  /// Naismith speed on the current slope, in km/h.
  static double speedAt(Trail trail, double km, Pace pace) {
    final climb = trail.gradeAt(km).clamp(0.0, 1.0) * 1000;
    return 1 / (1 / pace.kmh + climb / 600);
  }

  void stop() {
    _timer?.cancel();
    emit(const WalkState());
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
