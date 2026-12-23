import 'package:cinelog/core/core.dart';

import 'film.dart';
import 'viewing.dart';

enum FilmSort {
  popular('Best rated'),
  newest('Newest'),
  shortest('Shortest'),
  title('A to Z');

  const FilmSort(this.label);

  final String label;
}

enum SeenFilter { any, unseen, seen }

/// Search and filters over the catalogue.
class FilmQuery extends Equatable {
  const FilmQuery({
    this.text = '',
    this.genre,
    this.decade,
    this.seen = SeenFilter.any,
    this.onMyServices = false,
    this.sort = FilmSort.popular,
  });

  final String text;
  final Genre? genre;
  final int? decade;
  final SeenFilter seen;
  final bool onMyServices;
  final FilmSort sort;

  /// Filters set in the sheet; the genre has its own chips.
  int get filterCount =>
      (decade == null ? 0 : 1) +
      (seen == SeenFilter.any ? 0 : 1) +
      (onMyServices ? 1 : 0);

  bool get isIdle => text.trim().isEmpty && genre == null && filterCount == 0;

  FilmQuery copyWith({
    String? text,
    Genre? Function()? genre,
    int? Function()? decade,
    SeenFilter? seen,
    bool? onMyServices,
    FilmSort? sort,
  }) => FilmQuery(
    text: text ?? this.text,
    genre: genre == null ? this.genre : genre(),
    decade: decade == null ? this.decade : decade(),
    seen: seen ?? this.seen,
    onMyServices: onMyServices ?? this.onMyServices,
    sort: sort ?? this.sort,
  );

  /// Released films that match everything, in order.
  List<Film> run(
    List<Film> films, {
    required Diary diary,
    required Set<String> services,
    required DateTime now,
  }) =>
      films
          .where(
            (f) =>
                f.isReleased(now) &&
                f.matches(text) &&
                (genre == null || f.genre == genre) &&
                (decade == null || f.decade == decade) &&
                (seen == SeenFilter.any ||
                    diary.hasSeen(f.id) == (seen == SeenFilter.seen)) &&
                (!onMyServices || f.services.any(services.contains)),
          )
          .toList()
        ..sort(
          (a, b) => switch (sort) {
            FilmSort.popular => b.communityStars.compareTo(a.communityStars),
            FilmSort.newest => b.releasedOn.compareTo(a.releasedOn),
            FilmSort.shortest => a.minutes.compareTo(b.minutes),
            FilmSort.title => a.title.compareTo(b.title),
          },
        );

  @override
  List<Object?> get props => [text, genre, decade, seen, onMyServices, sort];
}
