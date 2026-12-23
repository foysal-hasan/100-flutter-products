import 'package:podwave/core/core.dart';

import 'library.dart';
import 'podcast.dart';

/// A playlist that fills itself from rules. Every rule must match.
class SmartPlaylist extends Entity {
  const SmartPlaylist({
    required this.id,
    required this.name,
    this.unplayedOnly = true,
    this.starredOnly = false,
    this.downloadedOnly = false,
    this.maxMinutes,
    this.withinDays,
    this.showIds = const {},
    this.sort = EpisodeSort.newest,
  });

  @override
  final String id;
  final String name;
  final bool unplayedOnly;
  final bool starredOnly;
  final bool downloadedOnly;
  final int? maxMinutes;
  final int? withinDays;

  /// Empty means every followed show.
  final Set<String> showIds;
  final EpisodeSort sort;

  bool _matches(Episode e, Library library, Set<String> shows) {
    final state = library.stateOf(e.id);
    return shows.contains(e.showId) &&
        (!unplayedOnly || !state.isPlayed) &&
        (!starredOnly || state.isStarred) &&
        (!downloadedOnly || state.isDownloaded) &&
        (maxMinutes == null || e.duration.inSeconds <= maxMinutes! * 60) &&
        (withinDays == null ||
            library.now.difference(e.publishedAt) <=
                Duration(days: withinDays!));
  }

  List<Episode> resolve(Library library) {
    final shows = showIds.isNotEmpty
        ? showIds
        : {
            for (final s in library.shows)
              if (s.isSubscribed) s.id,
          };
    return sort.apply(
      library.episodes.where((e) => _matches(e, library, shows)),
    );
  }

  /// Human-readable rules, for example `Unplayed · under 30 min`.
  String get summary => [
    if (unplayedOnly) 'Unplayed',
    if (starredOnly) 'Starred',
    if (downloadedOnly) 'Downloaded',
    if (maxMinutes != null) 'under $maxMinutes min',
    if (withinDays != null) 'last $withinDays days',
    if (showIds.isNotEmpty)
      showIds.length == 1 ? '1 show' : '${showIds.length} shows'
    else
      'all followed shows',
  ].join(' · ');

  static String? validateName(
    String? value,
    List<SmartPlaylist> existing,
    String? editingId,
  ) {
    final name = value?.trim().toLowerCase() ?? '';
    if (name.isEmpty) return 'Name your playlist';
    return existing.any(
          (p) => p.id != editingId && p.name.toLowerCase() == name,
        )
        ? 'You already have a playlist with this name'
        : null;
  }

  @override
  List<Object?> get props => [
    id,
    name,
    unplayedOnly,
    starredOnly,
    downloadedOnly,
    maxMinutes,
    withinDays,
    showIds,
    sort,
  ];
}
