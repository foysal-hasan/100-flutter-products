import 'gear.dart';
import 'trip.dart';

/// What earlier trips say about packing habits.
class PackingInsights {
  PackingInsights(List<Trip> all, DateTime now)
    : finished = all.where((t) => t.phase(now) == TripPhase.home).toList()
        ..sort((a, b) => a.departs.compareTo(b.departs)),
      _all = all;

  /// Oldest first.
  final List<Trip> finished;
  final List<Trip> _all;

  int get averageGrams => finished.isEmpty
      ? 0
      : finished.fold(0, (sum, t) => sum + t.itemGrams) ~/ finished.length;

  List<PackItem> get _answered => [
    for (final t in finished.where((t) => t.isReviewed))
      ...t.items.where((i) => i.wasUsed != null),
  ];

  /// Share of packed things that were used, 0 to 1; null before any review.
  double? get usedShare {
    final answered = _answered;
    if (answered.isEmpty) return null;
    return answered.where((i) => i.wasUsed!).length / answered.length;
  }

  /// Weight carried for nothing over all reviewed trips.
  int get wastedGrams => _answered
      .where((i) => !i.wasUsed!)
      .fold(0, (sum, i) => sum + i.totalGrams);

  /// Names packed at least once and never used, heaviest first. Documents and
  /// medicine are left out: not needing them is the good case.
  List<(String, UsageRecord, int)> get neverUsed {
    final grams = <String, int>{
      for (final i in _answered)
        if (i.category != ItemCategory.documents &&
            i.category != ItemCategory.health)
          i.name: i.grams * i.quantity,
    };
    return [
      for (final MapEntry(key: name, value: weight) in grams.entries)
        if (UsageRecord.of(name, _all) case final r when r.used == 0)
          (name, r, weight),
    ]..sort((a, b) => b.$3.compareTo(a.$3));
  }

  Map<ItemCategory, int> get gramsByCategory => {
    for (final c in ItemCategory.values)
      c: finished.fold(0, (sum, t) => sum + t.gramsIn(c)),
  };

  /// Difference between scale readings and estimates over all weighed bags, as
  /// a share of the estimate; null when nothing was weighed.
  double? get estimateError {
    var estimated = 0;
    var measured = 0;
    for (final t in _all) {
      for (final bag in t.luggage.where((l) => l.measuredGrams != null)) {
        estimated += t.gramsOf(bag);
        measured += bag.measuredGrams!;
      }
    }
    return estimated == 0 ? null : (measured - estimated) / estimated;
  }
}
