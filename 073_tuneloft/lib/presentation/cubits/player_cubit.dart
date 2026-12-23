import 'dart:async';
import 'dart:math';

import 'package:tuneloft/core/core.dart';

import '../../domain/listening.dart';
import '../../domain/music.dart';
import '../../domain/playback.dart';
import '../../domain/recommendations.dart';
import 'preferences_cubit.dart';

/// Simulated audio engine: a clock that advances [Playback]. Logs plays,
/// continues with similar songs and restores the queue on launch.
class PlayerCubit extends Cubit<Playback> {
  PlayerCubit(
    this._services, {
    required this.tracks,
    required this.plays,
    required this.preferences,
  }) : super(const Playback()) {
    _restore();
  }

  static const _tick = Duration(milliseconds: 500);

  final AppServices _services;
  final CollectionCubit<Track> tracks;
  final CollectionCubit<Play> plays;
  final PreferencesCubit preferences;

  final _random = Random();
  Timer? _timer;

  /// Time heard since the current song started.
  Duration _heard = Duration.zero;
  bool _isLogged = false;

  String _key(String name) => '${_services.namespace}.player.$name';

  Future<void> _restore() async {
    if (tracks.state.status == LoadStatus.loading) {
      await tracks.stream.firstWhere(
        (s) => s.status != LoadStatus.loading,
        orElse: CollectionState<Track>.new,
      );
    }
    if (isClosed || state.current != null) return;
    final p = _services.preferences;
    final queue = [
      for (final id in p.getStringList(_key('queue')) ?? const <String>[])
        ?tracks.byId(id),
    ];
    if (queue.isEmpty) return;
    emit(
      Playback(
        queue: queue,
        index: (p.getInt(_key('index')) ?? 0).clamp(0, queue.length - 1),
        source: p.getString(_key('source')) ?? '',
      ),
    );
  }

  Duration get _crossfade => Duration(seconds: preferences.state.crossfade);

  void playAll(
    List<Track> list, {
    int index = 0,
    bool shuffle = false,
    String source = '',
  }) {
    if (list.isEmpty) return;
    var next = Playback(
      queue: list,
      index: shuffle ? _random.nextInt(list.length) : index,
      isPlaying: true,
      repeat: state.repeat,
      source: source,
      crossfade: _crossfade,
      sleepLeft: state.sleepLeft,
    );
    if (shuffle) next = next.toggleShuffle(_random);
    _apply(next, isNewSong: true);
  }

  /// Starts an endless-feeling queue around [seed].
  void startRadio(Track seed) => playAll([
    seed,
    ...similarTo([seed], tracks.items, count: 15),
  ], source: '${seed.title} radio');

  void toggle() {
    if (state.current != null) {
      _apply(state.copyWith(isPlaying: !state.isPlaying));
    }
  }

  void next() {
    _continueWhenEnding();
    _apply(state.skipNext(), isNewSong: true);
  }

  void previous() => _apply(state.skipPrevious(), isNewSong: true);

  void jumpTo(int index) => _apply(
    state.copyWith(index: index, position: Duration.zero, isPlaying: true),
    isNewSong: true,
  );

  void seekTo(double fraction) =>
      seek((state.current?.duration ?? Duration.zero) * fraction);

  void seek(Duration position) => _apply(state.copyWith(position: position));

  void toggleShuffle() => _apply(state.toggleShuffle(_random));

  void cycleRepeat() => emit(
    state.copyWith(
      repeat: QueueRepeat
          .values[(state.repeat.index + 1) % QueueRepeat.values.length],
    ),
  );

  void enqueue(List<Track> list, {bool next = false}) {
    if (state.current == null) return playAll(list, source: 'Your queue');
    _apply(state.enqueue(list, next: next));
  }

  void removeAt(int index) => _apply(state.removeAt(index));

  void moveUpNext(int from, int to) => _apply(state.moveUpNext(from, to));

  void clearUpNext() =>
      _apply(state.copyWith(queue: state.queue.take(state.index + 1).toList()));

  void restoreQueue(Playback before) =>
      _apply(state.copyWith(queue: before.queue, index: before.index));

  void sleepAfter(Duration? duration) =>
      emit(state.copyWith(sleepLeft: () => duration));

  void updateCrossfade() => emit(state.copyWith(crossfade: _crossfade));

  /// Adds similar songs before the last one ends.
  void _continueWhenEnding() {
    final isLast = state.index == state.queue.length - 1;
    if (!isLast ||
        state.repeat != QueueRepeat.off ||
        !preferences.state.autoplay) {
      return;
    }
    final recent = state.queue.skip(max(0, state.queue.length - 3)).toList();
    final played = {for (final t in state.queue) t.id};
    emit(
      state.enqueue(
        similarTo(
          recent,
          tracks.items.where((t) => !played.contains(t.id)).toList(),
          count: 5,
        ),
      ),
    );
  }

  void _advance() {
    final before = state;
    _heard += _tick;
    final track = before.current!;
    if (!_isLogged && Play.counts(_heard, track.duration)) {
      _isLogged = true;
      plays.add(Play(id: newId(), trackId: track.id, at: DateTime.now()));
    }
    final wait = const Duration(seconds: 1) + before.crossfade;
    if (track.duration - before.position <= wait) _continueWhenEnding();
    final after = state.advance(_tick);
    _apply(
      after,
      isNewSong: after.index != state.index || after.position < state.position,
    );
  }

  void _apply(Playback next, {bool isNewSong = false}) {
    if (isNewSong) {
      _heard = Duration.zero;
      _isLogged = false;
    }
    final queueChanged = next.queue != state.queue || next.index != state.index;
    emit(next);
    if (queueChanged) _persist();
    if (!next.isPlaying) {
      _timer?.cancel();
      _timer = null;
    } else {
      _timer ??= Timer.periodic(_tick, (_) => _advance());
    }
  }

  void _persist() => _services.preferences
    ..setStringList(_key('queue'), [for (final t in state.queue) t.id])
    ..setInt(_key('index'), state.index)
    ..setString(_key('source'), state.source);

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
