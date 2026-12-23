import 'package:recordbox/core/core.dart';

import 'crate.dart';

enum CrateSort {
  artist('Artist'),
  newest('Recently added'),
  value('Highest value'),
  year('Oldest pressing');

  const CrateSort(this.label);

  final String label;
}

/// Search, filters and ordering of the crate.
class CrateQuery extends Equatable {
  const CrateQuery({
    this.text = '',
    this.genre,
    this.decade,
    this.shelfId,
    this.homeOnly = false,
    this.sort = CrateSort.artist,
  });

  final String text;
  final String? genre;
  final String? decade;
  final String? shelfId;

  /// Hides records that are lent out.
  final bool homeOnly;
  final CrateSort sort;

  int get filterCount =>
      (decade == null ? 0 : 1) + (shelfId == null ? 0 : 1) + (homeOnly ? 1 : 0);

  CrateQuery copyWith({
    String? text,
    String? Function()? genre,
    String? Function()? decade,
    String? Function()? shelfId,
    bool? homeOnly,
    CrateSort? sort,
  }) => CrateQuery(
    text: text ?? this.text,
    genre: genre == null ? this.genre : genre(),
    decade: decade == null ? this.decade : decade(),
    shelfId: shelfId == null ? this.shelfId : shelfId(),
    homeOnly: homeOnly ?? this.homeOnly,
    sort: sort ?? this.sort,
  );

  /// Text covers title, artist, label, catalogue number and track titles.
  List<VinylRecord> apply(Crate crate) {
    final needle = text.trim().toLowerCase();
    return crate.records
        .where(
          (r) =>
              (genre == null || r.genre == genre) &&
              (decade == null || r.decade == decade) &&
              (shelfId == null || r.shelfId == shelfId) &&
              (!homeOnly || crate.isHome(r.id)) &&
              [
                r.title,
                r.artist,
                r.label,
                r.catalogue,
                for (final t in r.tracks) t.title,
              ].any((s) => s.toLowerCase().contains(needle)),
        )
        .toList()
      ..sort(
        (a, b) => switch (sort) {
          CrateSort.artist => _filing(a).compareTo(_filing(b)),
          CrateSort.newest => b.acquiredAt.compareTo(a.acquiredAt),
          CrateSort.value => b.valueCents.compareTo(a.valueCents),
          CrateSort.year => a.year.compareTo(b.year),
        },
      );
  }

  /// Shop filing order: artist without "The", then year.
  static String _filing(VinylRecord r) =>
      '${r.artist.toLowerCase().replaceFirst(RegExp('^the '), '')} ${r.year}';

  @override
  List<Object?> get props => [text, genre, decade, shelfId, homeOnly, sort];
}
