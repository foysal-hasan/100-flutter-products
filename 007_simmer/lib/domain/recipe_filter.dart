import 'package:simmer/core/core.dart' show Equatable;

import 'recipe.dart';

enum RecipeSort { title, quickest, mostCooked }

class RecipeFilter extends Equatable {
  const RecipeFilter({
    this.query = '',
    this.category,
    this.maxMinutes,
    this.tags = const {},
    this.savedOnly = false,
    this.mineOnly = false,
    this.sort = RecipeSort.title,
  });

  final String query;
  final String? category;
  final int? maxMinutes;
  final Set<String> tags;
  final bool savedOnly;
  final bool mineOnly;
  final RecipeSort sort;

  int get activeCount =>
      (maxMinutes == null ? 0 : 1) +
      tags.length +
      (savedOnly ? 1 : 0) +
      (mineOnly ? 1 : 0) +
      (sort == RecipeSort.title ? 0 : 1);

  /// [timesCooked] maps recipe ids to how often they were cooked.
  List<Recipe> apply(
    List<Recipe> recipes, [
    Map<String, int> timesCooked = const {},
  ]) =>
      recipes
          .where(
            (r) =>
                r.matches(query) &&
                (category == null || r.category == category) &&
                (maxMinutes == null || r.minutes <= maxMinutes!) &&
                r.tags.toSet().containsAll(tags) &&
                (!savedOnly || r.favourite) &&
                (!mineOnly || r.isMine),
          )
          .toList()
        ..sort((a, b) {
          final order = switch (sort) {
            RecipeSort.title => 0,
            RecipeSort.quickest => a.minutes.compareTo(b.minutes),
            RecipeSort.mostCooked => (timesCooked[b.id] ?? 0).compareTo(
              timesCooked[a.id] ?? 0,
            ),
          };
          return order != 0 ? order : a.title.compareTo(b.title);
        });

  RecipeFilter copyWith({
    String? query,
    String? Function()? category,
    int? Function()? maxMinutes,
    Set<String>? tags,
    bool? savedOnly,
    bool? mineOnly,
    RecipeSort? sort,
  }) => RecipeFilter(
    query: query ?? this.query,
    category: category == null ? this.category : category(),
    maxMinutes: maxMinutes == null ? this.maxMinutes : maxMinutes(),
    tags: tags ?? this.tags,
    savedOnly: savedOnly ?? this.savedOnly,
    mineOnly: mineOnly ?? this.mineOnly,
    sort: sort ?? this.sort,
  );

  @override
  List<Object?> get props => [
    query,
    category,
    maxMinutes,
    tags,
    savedOnly,
    mineOnly,
    sort,
  ];
}
