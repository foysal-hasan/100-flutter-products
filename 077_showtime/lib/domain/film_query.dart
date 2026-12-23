import 'package:showtime/core/core.dart';

import 'box_office.dart';

enum FilmSort {
  rating('Top rated'),
  newest('Newest'),
  shortest('Shortest'),
  title('Title');

  const FilmSort(this.label);

  final String label;
}

/// Search, filters and ordering of the film catalogue.
class FilmQuery extends Equatable {
  const FilmQuery({
    this.text = '',
    this.genre,
    this.familyOnly = false,
    this.savedOnly = false,
    this.sort = FilmSort.rating,
  });

  final String text;
  final String? genre;

  /// Hides PG-13 and R.
  final bool familyOnly;
  final bool savedOnly;
  final FilmSort sort;

  FilmQuery copyWith({
    String? text,
    String? Function()? genre,
    bool? familyOnly,
    bool? savedOnly,
    FilmSort? sort,
  }) => FilmQuery(
    text: text ?? this.text,
    genre: genre == null ? this.genre : genre(),
    familyOnly: familyOnly ?? this.familyOnly,
    savedOnly: savedOnly ?? this.savedOnly,
    sort: sort ?? this.sort,
  );

  /// Matches title, director and cast.
  List<Movie> apply(BoxOffice office) {
    final needle = text.trim().toLowerCase();
    return office.movies
        .where(
          (m) =>
              (genre == null || m.genre == genre) &&
              (!familyOnly || m.certificate == 'G' || m.certificate == 'PG') &&
              (!savedOnly || office.isWatchlisted(m.id)) &&
              [
                m.title,
                m.director,
                for (final c in m.cast) c.name,
              ].any((s) => s.toLowerCase().contains(needle)),
        )
        .toList()
      ..sort(
        (a, b) => switch (sort) {
          FilmSort.rating => office.ratingOf(b).compareTo(office.ratingOf(a)),
          FilmSort.newest => b.releaseDate.compareTo(a.releaseDate),
          FilmSort.shortest => a.minutes.compareTo(b.minutes),
          FilmSort.title => a.title.compareTo(b.title),
        },
      );
  }

  @override
  List<Object?> get props => [text, genre, familyOnly, savedOnly, sort];
}
