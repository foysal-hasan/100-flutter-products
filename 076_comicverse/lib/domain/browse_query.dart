import 'package:comicverse/core/core.dart';

import 'library.dart';

enum SeriesSort {
  title('Title'),
  nextRelease('Next release'),
  longest('Longest run'),
  cheapest('Lowest price');

  const SeriesSort(this.label);

  final String label;
}

/// Search, filters and ordering of the catalogue.
class BrowseQuery extends Equatable {
  const BrowseQuery({
    this.text = '',
    this.genre,
    this.publisher,
    this.onlyUnread = false,
    this.sort = SeriesSort.title,
  });

  final String text;
  final String? genre;
  final String? publisher;
  final bool onlyUnread;
  final SeriesSort sort;

  int get filterCount => (publisher == null ? 0 : 1) + (onlyUnread ? 1 : 0);

  BrowseQuery copyWith({
    String? text,
    String? Function()? genre,
    String? Function()? publisher,
    bool? onlyUnread,
    SeriesSort? sort,
  }) => BrowseQuery(
    text: text ?? this.text,
    genre: genre == null ? this.genre : genre(),
    publisher: publisher == null ? this.publisher : publisher(),
    onlyUnread: onlyUnread ?? this.onlyUnread,
    sort: sort ?? this.sort,
  );

  List<Series> apply(Library library, DateTime now) {
    final needle = text.trim().toLowerCase();
    return library.series
        .where(
          (s) =>
              (genre == null || s.genre == genre) &&
              (publisher == null || s.publisher == publisher) &&
              (!onlyUnread || library.nextUnread(s, now) != null) &&
              '${s.title} ${s.writer} ${s.artist}'.toLowerCase().contains(
                needle,
              ),
        )
        .toList()
      ..sort(
        (a, b) => switch (sort) {
          SeriesSort.title => a.title.compareTo(b.title),
          SeriesSort.nextRelease => a.nextRelease.compareTo(b.nextRelease),
          SeriesSort.longest => b.issueCount.compareTo(a.issueCount),
          SeriesSort.cheapest => a.priceCents.compareTo(b.priceCents),
        },
      );
  }

  @override
  List<Object?> get props => [text, genre, publisher, onlyUnread, sort];
}
