import 'package:cinelog/core/core.dart';

import 'film.dart';
import 'viewing.dart';

/// An achievement with its progress.
class FilmBadge extends Equatable {
  const FilmBadge({
    required this.name,
    required this.rule,
    required this.current,
    required this.target,
  });

  final String name;
  final String rule;
  final int current;
  final int target;

  bool get isEarned => current >= target;
  double get progress => (current / target).clamp(0.0, 1.0);

  @override
  List<Object?> get props => [name, rule, current, target];
}

List<FilmBadge> computeBadges(
  Diary diary,
  List<Film> films, {
  required DateTime now,
}) {
  final byId = {for (final f in films) f.id: f};
  final entries = diary.entries
      .where((v) => byId.containsKey(v.filmId))
      .toList();
  final seen = {for (final v in entries) v.filmId};

  int best<T>(T Function(Viewing) keyOf) {
    final counts = <T, int>{};
    for (final v in entries) {
      counts[keyOf(v)] = (counts[keyOf(v)] ?? 0) + 1;
    }
    return counts.values.fold(0, (max, n) => n > max ? n : max);
  }

  // Released films of the director closest to completion, three or more.
  var completed = 0;
  var filmography = 3;
  final directors = <String, List<Film>>{};
  for (final f in films.where((f) => f.isReleased(now))) {
    directors.putIfAbsent(f.director, () => []).add(f);
  }
  for (final work in directors.values.where((w) => w.length >= 3)) {
    final done = work.where((f) => seen.contains(f.id)).length;
    if (done / work.length > completed / filmography) {
      completed = done;
      filmography = work.length;
    }
  }
  return [
    FilmBadge(
      name: 'Regular',
      rule: 'Log 25 viewings',
      current: entries.length,
      target: 25,
    ),
    FilmBadge(
      name: 'Genre hopper',
      rule: 'See a film from every genre',
      current: {for (final id in seen) byId[id]!.genre}.length,
      target: Genre.values.length,
    ),
    FilmBadge(
      name: 'Double feature',
      rule: 'Watch two films in one day',
      current: best((v) => v.on.dateOnly),
      target: 2,
    ),
    FilmBadge(
      name: 'Completionist',
      rule: 'See every film by one director',
      current: completed,
      target: filmography,
    ),
    FilmBadge(
      name: 'Old friend',
      rule: 'Watch the same film three times',
      current: best((v) => v.filmId),
      target: 3,
    ),
    FilmBadge(
      name: 'Big screen',
      rule: 'Go to the cinema ten times',
      current: entries.where((v) => v.venue == Venue.cinema).length,
      target: 10,
    ),
    FilmBadge(
      name: 'Critic',
      rule: 'Write 20 reviews',
      current: entries.where((v) => v.review.isNotEmpty).length,
      target: 20,
    ),
    FilmBadge(
      name: 'Marathon',
      rule: 'Spend 50 hours watching films',
      current:
          entries.fold<int>(0, (s, v) => s + byId[v.filmId]!.minutes) ~/ 60,
      target: 50,
    ),
  ];
}
