import 'pantry_item.dart';

/// A flexible way to use things up.
class Idea {
  const Idea({
    required this.id,
    required this.title,
    required this.art,
    required this.minutes,
    required this.uses,
    required this.alsoNeeds,
    required this.steps,
  });

  final String id;
  final String title;
  final String art;
  final int minutes;

  /// Name fragments of the main ingredients.
  final List<String> uses;

  /// Cupboard basics that are assumed.
  final String alsoNeeds;
  final List<String> steps;
}

class IdeaMatch {
  const IdeaMatch({
    required this.idea,
    required this.available,
    required this.urgent,
  });

  final Idea idea;

  /// Pantry items that fit, soonest expiry first.
  final List<PantryItem> available;

  /// How many of them should be used soon.
  final int urgent;
}

/// Ideas that use something at home. Those that save the most expiring food
/// come first. Expired food never counts.
List<IdeaMatch> matchIdeas(
  Iterable<Idea> ideas,
  Iterable<PantryItem> items,
  DateTime now,
  int soonDays,
) {
  final usable = [
    for (final i in items)
      if (i.freshness(now, soonDays) case final f?)
        if (f != Freshness.expired) (i, f),
  ];
  return [
    for (final idea in ideas)
      () {
        final fits =
            usable
                .where(
                  (u) => idea.uses.any(
                    (word) => u.$1.name.toLowerCase().contains(word),
                  ),
                )
                .toList()
              ..sort((a, b) => a.$1.nextExpiry!.compareTo(b.$1.nextExpiry!));
        return IdeaMatch(
          idea: idea,
          available: [for (final (item, _) in fits) item],
          urgent: fits.where((u) => u.$2 == Freshness.soon).length,
        );
      }(),
  ].where((m) => m.available.isNotEmpty).toList()..sort((a, b) {
    final urgent = b.urgent.compareTo(a.urgent);
    return urgent != 0
        ? urgent
        : b.available.length.compareTo(a.available.length);
  });
}
