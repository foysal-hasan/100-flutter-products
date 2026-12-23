import 'package:podwave/core/core.dart';

import 'podcast.dart';

/// What the listener did with one episode.
class EpisodeState extends Entity {
  const EpisodeState({
    required this.id,
    this.position = Duration.zero,
    this.isPlayed = false,
    this.isStarred = false,
    this.isDownloaded = false,
    this.isArchived = false,
    this.lastPlayedAt,
  });

  /// The episode's id.
  @override
  final String id;
  final Duration position;
  final bool isPlayed;
  final bool isStarred;
  final bool isDownloaded;

  /// Dismissed from the list of new episodes.
  final bool isArchived;
  final DateTime? lastPlayedAt;

  bool get isInProgress => !isPlayed && position > Duration.zero;
  bool get isUntouched => !isPlayed && position == Duration.zero;

  /// Remembers [at] within [episode]. The last 30 seconds count as finished, so
  /// skipped credits do not leave an episode open forever.
  EpisodeState listenedTo(Duration at, Episode episode, {DateTime? now}) {
    final finished = episode.duration - at <= const Duration(seconds: 30);
    return copyWith(
      position: finished ? Duration.zero : at,
      isPlayed: finished || (isPlayed && at == Duration.zero),
      lastPlayedAt: now ?? DateTime.now(),
    );
  }

  EpisodeState copyWith({
    Duration? position,
    bool? isPlayed,
    bool? isStarred,
    bool? isDownloaded,
    bool? isArchived,
    DateTime? lastPlayedAt,
  }) => EpisodeState(
    id: id,
    position: position ?? this.position,
    isPlayed: isPlayed ?? this.isPlayed,
    isStarred: isStarred ?? this.isStarred,
    isDownloaded: isDownloaded ?? this.isDownloaded,
    isArchived: isArchived ?? this.isArchived,
    lastPlayedAt: lastPlayedAt ?? this.lastPlayedAt,
  );

  @override
  List<Object?> get props => [
    id,
    position,
    isPlayed,
    isStarred,
    isDownloaded,
    isArchived,
    lastPlayedAt,
  ];
}

/// Listening to one episode on one day.
class ListenSession extends Entity {
  const ListenSession({
    required this.id,
    required this.episodeId,
    required this.day,
    required this.listened,
    required this.covered,
  });

  static String idFor(String episodeId, DateTime day) =>
      '${episodeId}_${day.year}-${day.month}-${day.day}';

  @override
  final String id;
  final String episodeId;
  final DateTime day;

  /// Real time spent.
  final Duration listened;

  /// Audio covered in that time; longer than [listened] above 1x speed.
  final Duration covered;

  ListenSession plus(Duration listened, Duration covered) => ListenSession(
    id: id,
    episodeId: episodeId,
    day: day,
    listened: this.listened + listened,
    covered: this.covered + covered,
  );

  @override
  List<Object?> get props => [id, episodeId, day, listened, covered];
}

/// Statistics over all sessions.
class ListeningStats {
  ListeningStats(this.sessions, {DateTime? now})
    : _now = (now ?? DateTime.now()).dateOnly;

  final List<ListenSession> sessions;
  final DateTime _now;

  DateTime _daysAgo(int days) =>
      DateTime(_now.year, _now.month, _now.day - days);

  /// The last [count] days ending today, oldest first.
  List<DateTime> lastDays(int count) => [
    for (var i = count - 1; i >= 0; i--) _daysAgo(i),
  ];

  static Duration _sum(Iterable<Duration> all) =>
      all.fold(Duration.zero, (sum, d) => sum + d);

  Duration listenedOn(DateTime day) =>
      _sum(sessions.where((s) => s.day.isSameDay(day)).map((s) => s.listened));

  Duration listenedWithin(int days) => _sum(lastDays(days).map(listenedOn));

  Duration get total => _sum(sessions.map((s) => s.listened));

  /// Time saved by faster playback. Slow playback never counts against it.
  Duration get saved => _sum(
    sessions.map((s) => s.covered - s.listened).where((d) => !d.isNegative),
  );

  int get streak {
    final days = {
      for (final s in sessions)
        if (s.listened > Duration.zero) s.day.dateOnly,
    };
    var offset = days.contains(_now) ? 0 : 1;
    var count = 0;
    while (days.contains(_daysAgo(offset))) {
      count++;
      offset++;
    }
    return count;
  }

  /// Listening time per show id, longest first.
  List<(String, Duration)> byShow(List<Episode> episodes) {
    final shows = {for (final e in episodes) e.id: e.showId};
    final totals = <String, Duration>{};
    for (final s in sessions) {
      final show = shows[s.episodeId];
      if (show == null) continue;
      totals[show] = (totals[show] ?? Duration.zero) + s.listened;
    }
    return [for (final e in totals.entries) (e.key, e.value)]
      ..sort((a, b) => b.$2.compareTo(a.$2));
  }
}
