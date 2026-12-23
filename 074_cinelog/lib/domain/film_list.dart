import 'package:cinelog/core/core.dart';

import 'film.dart';
import 'viewing.dart';

/// A curated list, optionally ranked.
class FilmList extends Entity {
  const FilmList({
    required this.id,
    required this.name,
    this.description = '',
    this.filmIds = const [],
    this.isRanked = false,
  });

  @override
  final String id;
  final String name;
  final String description;
  final List<String> filmIds;
  final bool isRanked;

  List<Film> resolve(List<Film> films) {
    final byId = {for (final f in films) f.id: f};
    return [for (final id in filmIds) ?byId[id]];
  }

  /// Share of films already seen, from 0 to 1.
  double progress(Diary diary) => filmIds.isEmpty
      ? 0
      : filmIds.where(diary.hasSeen).length / filmIds.length;

  FilmList toggled(String filmId) => copyWith(
    filmIds: filmIds.contains(filmId)
        ? filmIds.where((id) => id != filmId).toList()
        : [...filmIds, filmId],
  );

  FilmList moved(int from, int to) {
    final ids = [...filmIds];
    final id = ids.removeAt(from);
    return copyWith(filmIds: ids..insert(to.clamp(0, ids.length), id));
  }

  FilmList copyWith({
    String? name,
    String? description,
    List<String>? filmIds,
    bool? isRanked,
  }) => FilmList(
    id: id,
    name: name ?? this.name,
    description: description ?? this.description,
    filmIds: filmIds ?? this.filmIds,
    isRanked: isRanked ?? this.isRanked,
  );

  @override
  List<Object?> get props => [id, name, description, filmIds, isRanked];
}
