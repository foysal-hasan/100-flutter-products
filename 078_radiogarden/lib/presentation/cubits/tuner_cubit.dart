import 'dart:async';

import 'package:radiogarden/core/core.dart';

import '../../domain/fm_band.dart';
import '../../domain/listening.dart';
import '../../domain/station.dart';

class TunerState extends Equatable {
  const TunerState({
    required this.frequency,
    this.isPlaying = false,
    this.sleepRemaining,
    this.sleepTotal,
  });

  final double frequency;
  final bool isPlaying;

  /// Time until playback stops, or null when the sleep timer is off.
  final Duration? sleepRemaining;
  final Duration? sleepTotal;

  /// Falls from 1 to 0 over the last minute of the sleep timer.
  double get volume {
    final left = sleepRemaining;
    return left == null ? 1 : (left.inSeconds / 60).clamp(0, 1).toDouble();
  }

  TunerState copyWith({double? frequency, bool? isPlaying}) => TunerState(
    frequency: frequency ?? this.frequency,
    isPlaying: isPlaying ?? this.isPlaying,
    sleepRemaining: sleepRemaining,
    sleepTotal: sleepTotal,
  );

  @override
  List<Object?> get props => [frequency, isPlaying, sleepRemaining, sleepTotal];
}

/// The receiver. Reports each stretch of listening through [onSession].
class TunerCubit extends Cubit<TunerState> {
  TunerCubit({
    double frequency = 94.1,
    this.onSession,
    DateTime Function() clock = DateTime.now,
  }) : _clock = clock,
       super(TunerState(frequency: frequency));

  final void Function(Session session)? onSession;
  final DateTime Function() _clock;

  Timer? _sleep;
  Station? _station;
  DateTime? _since;

  /// Moves the dial. [station] is what the new frequency receives, if anything.
  void tune(double frequency, Station? station) {
    final next = FmBand.clamp(frequency);
    if (state.isPlaying && station?.id != _station?.id) _switchTo(station);
    emit(state.copyWith(frequency: next));
  }

  void play(Station station) {
    if (_station?.id != station.id || !state.isPlaying) _switchTo(station);
    emit(state.copyWith(frequency: station.frequency, isPlaying: true));
  }

  void togglePlay(Station? station) {
    _switchTo(state.isPlaying ? null : station);
    emit(state.copyWith(isPlaying: !state.isPlaying));
  }

  void stop() {
    _switchTo(null);
    emit(state.copyWith(isPlaying: false));
  }

  void _switchTo(Station? station) {
    final since = _since;
    final previous = _station;
    final now = _clock();
    if (since != null && previous != null) {
      final seconds = now.difference(since).inSeconds;
      if (seconds >= Session.minimumSeconds) {
        onSession?.call(
          Session(
            id: newId(),
            stationId: previous.id,
            startedAt: since,
            seconds: seconds,
          ),
        );
      }
    }
    _station = station;
    _since = station == null ? null : now;
  }

  /// Starts, replaces or, with null, cancels the sleep timer.
  void setSleep(Duration? duration) {
    _sleep?.cancel();
    emit(
      TunerState(
        frequency: state.frequency,
        isPlaying: state.isPlaying,
        sleepRemaining: duration,
        sleepTotal: duration,
      ),
    );
    if (duration != null) {
      _sleep = Timer.periodic(const Duration(seconds: 1), (_) => tick());
    }
  }

  void extendSleep(Duration by) {
    final left = state.sleepRemaining;
    if (left != null) setSleep(left + by);
  }

  /// Advances the sleep timer by one second.
  void tick() {
    final left = state.sleepRemaining;
    if (left == null) return;
    final next = left - const Duration(seconds: 1);
    if (next > Duration.zero) {
      emit(
        TunerState(
          frequency: state.frequency,
          isPlaying: state.isPlaying,
          sleepRemaining: next,
          sleepTotal: state.sleepTotal,
        ),
      );
    } else {
      _sleep?.cancel();
      _switchTo(null);
      emit(TunerState(frequency: state.frequency));
    }
  }

  @override
  Future<void> close() {
    _sleep?.cancel();
    return super.close();
  }
}
