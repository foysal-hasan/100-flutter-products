import 'dart:async';

import 'package:classmate/core/core.dart';

enum FocusStage { ready, running, paused, finished }

class FocusState extends Equatable {
  const FocusState({
    required this.total,
    this.elapsed = Duration.zero,
    this.stage = FocusStage.ready,
  });

  final Duration total;
  final Duration elapsed;
  final FocusStage stage;

  Duration get remaining => total - elapsed;
  double get progress => elapsed.inMilliseconds / total.inMilliseconds;

  @override
  List<Object?> get props => [total, elapsed, stage];
}

/// Countdown measured against the clock, so it stays right when the app was in
/// the background.
class FocusCubit extends Cubit<FocusState> {
  FocusCubit(int minutes, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(FocusState(total: Duration(minutes: minutes)));

  final DateTime Function() _clock;
  Timer? _timer;
  DateTime? _resumedAt;
  Duration _before = Duration.zero;

  void setMinutes(int minutes) {
    if (state.stage == FocusStage.ready) {
      emit(FocusState(total: Duration(minutes: minutes)));
    }
  }

  void start() {
    if (state.stage == FocusStage.finished) return;
    _resumedAt = _clock();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
    _emit(FocusStage.running);
  }

  void pause() {
    if (state.stage != FocusStage.running) return;
    tick();
    if (state.stage == FocusStage.finished) return;
    _before = state.elapsed;
    _resumedAt = null;
    _timer?.cancel();
    _emit(FocusStage.paused);
  }

  void tick() {
    final since = _resumedAt;
    if (since == null) return;
    final elapsed = _before + _clock().difference(since);
    if (elapsed >= state.total) {
      _timer?.cancel();
      _resumedAt = null;
      emit(
        FocusState(
          total: state.total,
          elapsed: state.total,
          stage: FocusStage.finished,
        ),
      );
    } else {
      emit(
        FocusState(total: state.total, elapsed: elapsed, stage: state.stage),
      );
    }
  }

  void _emit(FocusStage stage) => emit(
    FocusState(total: state.total, elapsed: state.elapsed, stage: stage),
  );

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
