import 'dart:async';

import 'package:podwave/core/core.dart';

import '../../domain/listening.dart';
import '../../domain/podcast.dart';
import 'episode_states.dart';

/// Simulated downloads: episode id to progress from 0 to 1. Two run at a time,
/// the rest wait their turn.
class DownloadCubit extends Cubit<Map<Episode, double>> {
  DownloadCubit(this._states) : super(const {});

  static const _parallel = 2;
  static const _tick = Duration(milliseconds: 250);

  final CollectionCubit<EpisodeState> _states;
  Timer? _timer;

  /// Megabytes reserved by running and waiting downloads.
  double get pendingMegabytes =>
      state.keys.fold(0, (sum, e) => sum + e.megabytes);

  void start(Episode episode) {
    if (state.containsKey(episode)) return;
    emit({...state, episode: 0});
    _timer ??= Timer.periodic(_tick, (_) => _advance());
  }

  void cancel(Episode episode) {
    emit({...state}..remove(episode));
    _stopWhenIdle();
  }

  void _advance() {
    final next = {...state};
    for (final MapEntry(key: episode, value: progress) in state.entries.take(
      _parallel,
    )) {
      final value = progress + 2.4 / episode.megabytes;
      if (value < 1) {
        next[episode] = value;
      } else {
        next.remove(episode);
        _states.change(episode.id, (s) => s.copyWith(isDownloaded: true));
      }
    }
    emit(next);
    _stopWhenIdle();
  }

  void _stopWhenIdle() {
    if (state.isNotEmpty) return;
    _timer?.cancel();
    _timer = null;
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
