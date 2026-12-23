import 'package:radiogarden/core/core.dart';

import 'station.dart';

enum StationSort {
  frequency('Frequency'),
  name('Name'),
  city('City');

  const StationSort(this.label);

  final String label;
}

class StationQuery extends Equatable {
  const StationQuery({
    this.text = '',
    this.genre,
    this.sort = StationSort.frequency,
  });

  final String text;
  final String? genre;
  final StationSort sort;

  bool get isActive => text.trim().isNotEmpty || genre != null;

  StationQuery copyWith({
    String? text,
    String? Function()? genre,
    StationSort? sort,
  }) => StationQuery(
    text: text ?? this.text,
    genre: genre == null ? this.genre : genre(),
    sort: sort ?? this.sort,
  );

  /// Matches name, city, genre and frequency.
  List<Station> apply(List<Station> stations) {
    final needle = text.trim().toLowerCase();
    return stations
        .where(
          (s) =>
              (genre == null || s.genre == genre) &&
              '${s.name} ${s.city} ${s.genre} ${s.megahertz}'
                  .toLowerCase()
                  .contains(needle),
        )
        .toList()
      ..sort(
        (a, b) => switch (sort) {
          StationSort.frequency => a.frequency.compareTo(b.frequency),
          StationSort.name => a.name.compareTo(b.name),
          StationSort.city =>
            a.city == b.city
                ? a.frequency.compareTo(b.frequency)
                : a.city.compareTo(b.city),
        },
      );
  }

  @override
  List<Object?> get props => [text, genre, sort];
}
