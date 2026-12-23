import 'package:podwave/core/core.dart';

import 'listening.dart';
import 'podcast.dart';

/// Joins episodes with what the listener did with them.
class Library {
  Library({
    required this.shows,
    required this.episodes,
    required List<EpisodeState> states,
    DateTime? now,
  }) : _states = {for (final s in states) s.id: s},
       now = now ?? DateTime.now();

  final List<Show> shows;
  final List<Episode> episodes;
  final Map<String, EpisodeState> _states;
  final DateTime now;

  /// Episodes stay "new" this long.
  static const newFor = Duration(days: 14);

  EpisodeState stateOf(String episodeId) =>
      _states[episodeId] ?? EpisodeState(id: episodeId);

  /// Recent untouched episodes of followed shows, newest first.
  List<Episode> get inbox {
    final followed = {
      for (final s in shows)
        if (s.isSubscribed) s.id,
    };
    return episodes.where((e) {
      final state = stateOf(e.id);
      return followed.contains(e.showId) &&
          state.isUntouched &&
          !state.isArchived &&
          now.difference(e.publishedAt) <= newFor;
    }).toList()..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
  }

  List<Episode> _recent(bool Function(EpisodeState) test) =>
      episodes.where((e) => test(stateOf(e.id))).toList()..sort((a, b) {
        final first = stateOf(a.id).lastPlayedAt ?? DateTime(0);
        final second = stateOf(b.id).lastPlayedAt ?? DateTime(0);
        return second.compareTo(first);
      });

  List<Episode> get inProgress => _recent((s) => s.isInProgress);
  List<Episode> get history => _recent((s) => s.lastPlayedAt != null);
  List<Episode> get starred => _recent((s) => s.isStarred);
  List<Episode> get downloads => _recent((s) => s.isDownloaded);

  double get downloadedMegabytes =>
      downloads.fold(0, (sum, e) => sum + e.megabytes);

  /// Downloads that were already played.
  List<Episode> get removableDownloads =>
      downloads.where((e) => stateOf(e.id).isPlayed).toList();

  /// Why [episode] cannot be downloaded within [limit] megabytes, or null.
  String? downloadProblem(Episode episode, int limit, {double pending = 0}) {
    if (stateOf(episode.id).isDownloaded) return 'Already downloaded';
    final free = limit - downloadedMegabytes - pending;
    return episode.megabytes > free
        ? 'Not enough space. Remove downloads or raise the limit.'
        : null;
  }
}

enum EpisodeSort {
  newest('Newest first'),
  oldest('Oldest first'),
  shortest('Shortest first');

  const EpisodeSort(this.label);

  final String label;

  List<Episode> apply(Iterable<Episode> episodes) => episodes.toList()
    ..sort(
      (a, b) => switch (this) {
        EpisodeSort.newest => b.publishedAt.compareTo(a.publishedAt),
        EpisodeSort.oldest => a.publishedAt.compareTo(b.publishedAt),
        EpisodeSort.shortest => a.duration.compareTo(b.duration),
      },
    );
}

/// A saved moment in an episode.
class Bookmark extends Entity {
  const Bookmark({
    required this.id,
    required this.episodeId,
    required this.position,
    required this.note,
    required this.createdAt,
  });

  @override
  final String id;
  final String episodeId;
  final Duration position;
  final String note;
  final DateTime createdAt;

  Bookmark withNote(String note) => Bookmark(
    id: id,
    episodeId: episodeId,
    position: position,
    note: note.trim(),
    createdAt: createdAt,
  );

  @override
  List<Object?> get props => [id, episodeId, position, note, createdAt];
}
