import 'package:trailmark/core/core.dart';

import 'trail.dart';

enum TrailSort {
  recommended('Best rated'),
  shortest('Shortest'),
  longest('Longest'),
  climb('Least climb');

  const TrailSort(this.label);

  final String label;
}

/// Search, filters and order of the explore list.
class TrailQuery extends Equatable {
  const TrailQuery({
    this.text = '',
    this.difficulty,
    this.length = LengthRange.any,
    this.features = const {},
    this.inSeason = false,
    this.sort = TrailSort.recommended,
  });

  final String text;
  final Difficulty? difficulty;
  final LengthRange length;

  /// A trail must have all of these.
  final Set<TrailFeature> features;
  final bool inSeason;
  final TrailSort sort;

  int get activeFilters =>
      (difficulty == null ? 0 : 1) +
      (length == LengthRange.any ? 0 : 1) +
      features.length +
      (inSeason ? 1 : 0);

  List<Trail> apply(
    Iterable<Trail> trails, {
    required int month,
    required double Function(String trailId) rating,
  }) =>
      trails
          .where(
            (t) =>
                (difficulty == null || t.difficulty == difficulty) &&
                length.contains(t.km) &&
                features.every(t.features.contains) &&
                (!inSeason || t.inSeason(month)) &&
                '${t.name} ${t.region}'.toLowerCase().contains(
                  text.trim().toLowerCase(),
                ),
          )
          .toList()
        ..sort(
          (a, b) => switch (sort) {
            TrailSort.recommended => rating(b.id).compareTo(rating(a.id)),
            TrailSort.shortest => a.km.compareTo(b.km),
            TrailSort.longest => b.km.compareTo(a.km),
            TrailSort.climb => a.gain.compareTo(b.gain),
          },
        );

  TrailQuery copyWith({
    String? text,
    Difficulty? Function()? difficulty,
    LengthRange? length,
    Set<TrailFeature>? features,
    bool? inSeason,
    TrailSort? sort,
  }) => TrailQuery(
    text: text ?? this.text,
    difficulty: difficulty == null ? this.difficulty : difficulty(),
    length: length ?? this.length,
    features: features ?? this.features,
    inSeason: inSeason ?? this.inSeason,
    sort: sort ?? this.sort,
  );

  @override
  List<Object?> get props => [
    text,
    difficulty,
    length,
    features,
    inSeason,
    sort,
  ];
}

/// A named collection of trails.
class TrailList extends Entity {
  const TrailList({
    required this.id,
    required this.name,
    this.trailIds = const [],
  });

  static const favouritesId = 'favourites';

  @override
  final String id;
  final String name;
  final List<String> trailIds;

  bool get isFavourites => id == favouritesId;

  TrailList toggle(String trailId) => TrailList(
    id: id,
    name: name,
    trailIds: trailIds.contains(trailId)
        ? trailIds.where((t) => t != trailId).toList()
        : [...trailIds, trailId],
  );

  TrailList rename(String name) =>
      TrailList(id: id, name: name, trailIds: trailIds);

  @override
  List<Object?> get props => [id, name, trailIds];
}
