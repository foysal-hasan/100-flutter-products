import 'dart:math';

import 'package:cinelog/core/core.dart';

import 'film.dart';

/// What the evening allows.
class TonightFilter extends Equatable {
  const TonightFilter({
    this.maxMinutes,
    this.genres = const {},
    this.myServicesOnly = false,
  });

  final int? maxMinutes;

  /// Empty means any genre.
  final Set<Genre> genres;
  final bool myServicesOnly;

  TonightFilter copyWith({
    int? Function()? maxMinutes,
    Set<Genre>? genres,
    bool? myServicesOnly,
  }) => TonightFilter(
    maxMinutes: maxMinutes == null ? this.maxMinutes : maxMinutes(),
    genres: genres ?? this.genres,
    myServicesOnly: myServicesOnly ?? this.myServicesOnly,
  );

  /// Released watchlist films that fit, longest waiting first.
  List<Film> candidates(
    List<Film> films, {
    required Set<String> services,
    required DateTime now,
  }) =>
      films
          .where(
            (f) =>
                f.onWatchlist &&
                f.isReleased(now) &&
                (maxMinutes == null || f.minutes <= maxMinutes!) &&
                (genres.isEmpty || genres.contains(f.genre)) &&
                (!myServicesOnly || f.services.any(services.contains)),
          )
          .toList()
        ..sort((a, b) => a.watchlistedAt!.compareTo(b.watchlistedAt!));

  @override
  List<Object?> get props => [maxMinutes, genres, myServicesOnly];
}

/// Picks one candidate at random. Films that waited longer are likelier, and
/// [except] is not picked twice in a row while there is a choice.
Film? pickTonight(List<Film> candidates, Random random, {Film? except}) {
  final pool = candidates.length > 1
      ? candidates.where((f) => f != except).toList()
      : candidates;
  if (pool.isEmpty) return null;
  final total = pool.length * (pool.length + 1) ~/ 2;
  var ticket = random.nextInt(total);
  for (var i = 0; i < pool.length; i++) {
    ticket -= pool.length - i;
    if (ticket < 0) return pool[i];
  }
  return pool.last;
}
