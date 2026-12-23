import 'dart:async';

import 'package:museo/core/core.dart';

import '../../domain/museum.dart';

class AudioState extends Equatable {
  const AudioState({
    this.artwork,
    this.position = 0,
    this.playing = false,
    this.speed = 1,
  });

  final Artwork? artwork;

  /// Seconds into the track.
  final double position;
  final bool playing;
  final double speed;

  bool get ended => artwork != null && position >= artwork!.audioSeconds;

  AudioState copyWith({double? position, bool? playing, double? speed}) =>
      AudioState(
        artwork: artwork,
        position: position ?? this.position,
        playing: playing ?? this.playing,
        speed: speed ?? this.speed,
      );

  @override
  List<Object?> get props => [artwork, position, playing, speed];
}

/// Simulated narration: advances a clock instead of decoding audio.
class AudioCubit extends Cubit<AudioState> {
  AudioCubit({double speed = 1}) : super(AudioState(speed: speed));

  static const _tick = Duration(milliseconds: 200);
  static const speeds = [0.8, 1.0, 1.25, 1.5, 2.0];

  Timer? _timer;

  void toggle(Artwork artwork) {
    if (state.artwork?.id != artwork.id) {
      emit(AudioState(artwork: artwork, playing: true, speed: state.speed));
    } else {
      emit(
        state.copyWith(
          playing: !state.playing,
          position: state.ended ? 0 : null,
        ),
      );
    }
    _timer?.cancel();
    if (state.playing) _timer = Timer.periodic(_tick, (_) => _advance());
  }

  void _advance() {
    seek(state.position + _tick.inMilliseconds / 1000 * state.speed);
    if (state.ended) {
      _timer?.cancel();
      emit(state.copyWith(playing: false));
    }
  }

  void seek(double seconds) => emit(
    state.copyWith(
      position: seconds.clamp(0, (state.artwork?.audioSeconds ?? 0).toDouble()),
    ),
  );

  void setSpeed(double speed) => emit(state.copyWith(speed: speed));

  /// Steps through [speeds] and wraps around.
  void nextSpeed() =>
      setSpeed(speeds[(speeds.indexOf(state.speed) + 1) % speeds.length]);

  void stop() {
    _timer?.cancel();
    emit(AudioState(speed: state.speed));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
