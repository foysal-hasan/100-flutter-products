import 'dart:async';

import 'package:recordbox/core/core.dart';

import '../../domain/crate.dart';

class TurntableState extends Equatable {
  const TurntableState({
    this.record,
    this.side = 'A',
    this.elapsed = 0,
    this.isPlaying = false,
    this.finishedSides = const [],
    this.playedBefore = 0,
  });

  /// The record on the platter.
  final VinylRecord? record;
  final String side;

  /// Seconds into the current side.
  final int elapsed;
  final bool isPlaying;

  /// Sides already turned over in this sitting.
  final List<String> finishedSides;

  /// Seconds played on [finishedSides].
  final int playedBefore;

  int get length => record?.secondsOn(side) ?? 0;
  bool get isSideOver => record != null && length > 0 && elapsed >= length;
  double get progress => length == 0 ? 0 : (elapsed / length).clamp(0, 1);
  int get totalSeconds => playedBefore + elapsed;

  NeedlePosition? get position => switch (record) {
    final record? => NeedlePosition.at(record, side, elapsed),
    null => null,
  };

  TurntableState copyWith({int? elapsed, bool? isPlaying}) => TurntableState(
    record: record,
    side: side,
    elapsed: elapsed ?? this.elapsed,
    isPlaying: isPlaying ?? this.isPlaying,
    finishedSides: finishedSides,
    playedBefore: playedBefore,
  );

  @override
  List<Object?> get props => [
    record,
    side,
    elapsed,
    isPlaying,
    finishedSides,
    playedBefore,
  ];
}

/// Follows the needle and logs a [Spin] when the record comes off.
class TurntableCubit extends Cubit<TurntableState> {
  TurntableCubit({required this.onSpin}) : super(const TurntableState());

  final void Function(Spin spin) onSpin;
  Timer? _timer;

  /// Puts [record] on the platter, logging the previous one.
  void load(VinylRecord record) {
    takeOff();
    emit(
      TurntableState(
        record: record,
        side: record.sides.isEmpty ? 'A' : record.sides.first,
      ),
    );
  }

  void toggle() {
    if (state.record == null || state.isSideOver) return;
    state.isPlaying ? _pause() : _start();
  }

  void _start() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
    emit(state.copyWith(isPlaying: true));
  }

  void _pause() {
    _timer?.cancel();
    emit(state.copyWith(isPlaying: false));
  }

  /// Moves the needle one second on and lifts it at the end of the side.
  void tick() {
    if (state.isSideOver) return;
    emit(state.copyWith(elapsed: state.elapsed + 1));
    if (state.isSideOver) _pause();
  }

  /// Drops the needle at the start of [track] on the current side.
  void cue(Track track) {
    final record = state.record;
    if (record == null) return;
    var start = 0;
    for (final other in record.tracksOn(state.side)) {
      if (other == track) break;
      start += other.seconds;
    }
    emit(state.copyWith(elapsed: start));
  }

  /// Turns to the next side, wrapping to the first.
  void flip() {
    final sides = state.record?.sides ?? const <String>[];
    if (sides.length < 2) return;
    _timer?.cancel();
    emit(
      TurntableState(
        record: state.record,
        side: sides[(sides.indexOf(state.side) + 1) % sides.length],
        finishedSides: state.elapsed == 0
            ? state.finishedSides
            : [...state.finishedSides, state.side],
        playedBefore: state.totalSeconds,
      ),
    );
  }

  /// Clears the platter. Returns true when the listen was long enough to log.
  bool takeOff() {
    _timer?.cancel();
    final record = state.record;
    final seconds = state.totalSeconds;
    final sides = {
      ...state.finishedSides,
      if (state.elapsed > 0) state.side,
    }.toList()..sort();
    emit(const TurntableState());
    if (record == null || seconds < Spin.minimumSeconds) return false;
    onSpin(
      Spin(
        id: newId(),
        recordId: record.id,
        at: DateTime.now(),
        sides: sides,
        seconds: seconds,
      ),
    );
    return true;
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
