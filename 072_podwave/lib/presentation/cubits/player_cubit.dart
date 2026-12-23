import 'dart:async';

import 'package:podwave/core/core.dart';

import '../../domain/listening.dart';
import '../../domain/playback.dart';
import '../../domain/podcast.dart';
import 'episode_states.dart';
import 'preferences_cubit.dart';

/// Simulated audio engine: a clock that advances [Playback] twice a second.
/// Remembers positions, logs listening time and restores the queue on launch.
class PlayerCubit extends Cubit<Playback> {
  PlayerCubit(
    this._services, {
    required this.episodes,
    required this.states,
    required this.sessions,
    required this.settings,
    required this.preferences,
  }) : super(const Playback()) {
    _restore();
  }

  static const _tick = Duration(milliseconds: 500);
  static const _saveEvery = Duration(seconds: 15);

  final AppServices _services;
  final CollectionCubit<Episode> episodes;
  final CollectionCubit<EpisodeState> states;
  final CollectionCubit<ListenSession> sessions;
  final CollectionCubit<ShowSettings> settings;
  final PreferencesCubit preferences;

  Timer? _timer;
  Duration _listened = Duration.zero;
  Duration _covered = Duration.zero;

  String _key(String name) => '${_services.namespace}.player.$name';

  Future<void> _restore() async {
    final all = {for (final e in await episodes.loaded) e.id: e};
    final positions = {for (final s in await states.loaded) s.id: s};
    final profiles = {for (final s in await settings.loaded) s.id: s};
    if (isClosed || state.current != null) return;
    final p = _services.preferences;
    final current = all[p.getString(_key('current'))];
    final queue = [
      for (final id in p.getStringList(_key('queue')) ?? const <String>[])
        ?all[id],
    ];
    // Shows with auto-queue add what was published since the last launch.
    final stored = p.getString(_key('checkedAt'));
    final since = stored == null
        ? DateTime.now().subtract(const Duration(days: 2))
        : DateTime.parse(stored);
    p.setString(_key('checkedAt'), DateTime.now().toIso8601String());
    for (final e in all.values) {
      final isNew =
          (profiles[e.showId]?.autoQueue ?? false) &&
          e.publishedAt.isAfter(since) &&
          (positions[e.id]?.isUntouched ?? true);
      if (isNew && e != current && !queue.contains(e)) queue.add(e);
    }
    emit(
      Playback(
        current: current,
        position: positions[current?.id]?.position ?? Duration.zero,
        speed: _speedFor(current),
        queue: queue,
      ),
    );
  }

  double _speedFor(Episode? episode) =>
      settings.byId(episode?.showId ?? '')?.speed ??
      preferences.state.defaultSpeed;

  /// Plays [episode] from where it was left, or toggles it when current.
  /// [from] starts at an exact moment instead.
  void play(Episode episode, {Duration? from}) {
    if (state.current?.id == episode.id) {
      if (from == null) return toggle();
      return _run(state.seek(from).copyWith(isPlaying: true));
    }
    _flush();
    _begin(episode, state.queue, from: from);
  }

  /// Plays the first of [list] and queues the others in front of the rest.
  void playAll(List<Episode> list) {
    if (list.isEmpty) return;
    _flush();
    final rest = list.skip(1).toList();
    _begin(list.first, [
      ...rest,
      ...state.queue.where((e) => !rest.contains(e)),
    ]);
  }

  void _begin(Episode episode, List<Episode> queue, {Duration? from}) {
    final profile = settings.byId(episode.showId);
    final saved = states.of(episode.id).position;
    _run(
      Playback(
        current: episode,
        position:
            from ??
            (saved > Duration.zero
                ? saved
                : Duration(seconds: profile?.introSkip ?? 0)),
        isPlaying: true,
        speed: _speedFor(episode),
        queue: queue.where((e) => e.id != episode.id).toList(),
        outroSkip: Duration(seconds: profile?.outroSkip ?? 0),
        sleepLeft: state.sleepLeft,
        sleepsAtEnd: state.sleepsAtEnd,
      ),
    );
    _persist();
  }

  void toggle() {
    if (state.current == null) return;
    final restart = !state.isPlaying && state.progress >= 1;
    _run(
      state.copyWith(
        isPlaying: !state.isPlaying,
        position: restart ? Duration.zero : null,
      ),
    );
    if (!state.isPlaying) _flush();
  }

  void seekTo(double fraction) =>
      _run(state.seek((state.current?.duration ?? Duration.zero) * fraction));

  void jump(int seconds) =>
      _run(state.seek(state.position + Duration(seconds: seconds)));

  void jumpChapter(int by) => _run(state.jumpChapter(by));

  void next() {
    if (state.queue.isEmpty) return;
    _flush();
    _begin(state.queue.first, state.queue.sublist(1));
  }

  void setSpeed(double speed) => emit(state.copyWith(speed: speed));

  /// Pauses after [duration], or at the end of the episode when null.
  void sleepAfter(Duration? duration) => emit(
    state.withoutSleepTimer().copyWith(
      sleepLeft: duration,
      sleepsAtEnd: duration == null,
    ),
  );

  void cancelSleep() => emit(state.withoutSleepTimer());

  /// Adds or removes [episode]; returns whether it is now queued.
  bool toggleQueued(Episode episode) {
    final queued = state.queue.any((e) => e.id == episode.id);
    _setQueue(
      queued
          ? state.queue.where((e) => e.id != episode.id).toList()
          : [...state.queue, episode],
    );
    return !queued;
  }

  void playNext(Episode episode) =>
      _setQueue([episode, ...state.queue.where((e) => e.id != episode.id)]);

  void reorder(int from, int to) {
    final queue = [...state.queue];
    final item = queue.removeAt(from);
    queue.insert(to.clamp(0, queue.length), item);
    _setQueue(queue);
  }

  void restoreQueue(List<Episode> queue) => _setQueue(queue);

  void clearQueue() => _setQueue(const []);

  void _setQueue(List<Episode> queue) {
    emit(state.copyWith(queue: queue));
    _persist();
  }

  void _run(Playback next) {
    emit(next);
    if (!next.isPlaying) {
      _timer?.cancel();
      _timer = null;
    } else {
      _timer ??= Timer.periodic(_tick, (_) => _advance());
    }
  }

  void _advance() {
    final before = state;
    final after = before.advance(_tick);
    _listened += _tick;
    _covered += _tick * before.speed;
    final finished = before.current!;
    if (after.current != finished) {
      _finish(finished);
      _begin(after.current!, after.queue);
      return;
    }
    _run(after);
    if (after.progress >= 1) {
      _finish(finished);
    } else if (!after.isPlaying || _listened >= _saveEvery) {
      _flush();
    }
  }

  void _finish(Episode episode) {
    _flush(at: episode.duration);
    if (preferences.state.deleteWhenPlayed &&
        states.of(episode.id).isDownloaded) {
      states.change(episode.id, (s) => s.copyWith(isDownloaded: false));
    }
  }

  /// Saves the position and adds the time since the last save to today's log.
  void _flush({Duration? at}) {
    final episode = state.current;
    if (episode == null || _listened == Duration.zero) return;
    states.change(
      episode.id,
      (s) => s.listenedTo(at ?? state.position, episode),
    );
    final day = DateTime.now().dateOnly;
    final id = ListenSession.idFor(episode.id, day);
    final existing = sessions.byId(id);
    final session =
        (existing ??
                ListenSession(
                  id: id,
                  episodeId: episode.id,
                  day: day,
                  listened: Duration.zero,
                  covered: Duration.zero,
                ))
            .plus(_listened, _covered);
    existing == null ? sessions.add(session) : sessions.update(session);
    _listened = Duration.zero;
    _covered = Duration.zero;
  }

  void _persist() {
    final current = state.current;
    if (current != null) {
      _services.preferences.setString(_key('current'), current.id);
    }
    _services.preferences.setStringList(_key('queue'), [
      for (final e in state.queue) e.id,
    ]);
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    _flush();
    return super.close();
  }
}
