import 'package:packlight/core/core.dart';

import 'trip.dart';

enum IssueKind {
  overweight,
  bigLiquid,
  liquidTotal,
  cabinOnly,
  holdOnly,
  noBag,
}

/// Something that would fail at the airport, with the items behind it.
class Issue extends Equatable {
  const Issue({
    required this.kind,
    required this.items,
    this.bag,
    this.excessGrams = 0,
  });

  final IssueKind kind;
  final List<PackItem> items;
  final Luggage? bag;
  final int excessGrams;

  @override
  List<Object?> get props => [kind, items, bag, excessGrams];
}

/// Limits for liquids in the cabin.
const cabinLiquidLimit = 100;
const cabinLiquidTotal = 1000;

List<Issue> checkTrip(Trip trip) {
  final issues = <Issue>[];
  for (final bag in trip.luggage) {
    final contents = trip.itemsIn(bag.id);
    final spare = trip.spareOf(bag);
    if (spare < 0) {
      issues.add(
        Issue(
          kind: IssueKind.overweight,
          bag: bag,
          items: const [],
          excessGrams: -spare,
        ),
      );
    }
    if (bag.kind.isCabin) {
      final big = contents
          .where((i) => i.millilitres > cabinLiquidLimit)
          .toList();
      if (big.isNotEmpty) {
        issues.add(Issue(kind: IssueKind.bigLiquid, bag: bag, items: big));
      }
      final sharp = contents
          .where((i) => i.restriction == Restriction.holdOnly)
          .toList();
      if (sharp.isNotEmpty) {
        issues.add(Issue(kind: IssueKind.holdOnly, bag: bag, items: sharp));
      }
    } else {
      final valuables = contents
          .where((i) => i.restriction == Restriction.cabinOnly)
          .toList();
      if (valuables.isNotEmpty) {
        issues.add(
          Issue(kind: IssueKind.cabinOnly, bag: bag, items: valuables),
        );
      }
    }
  }
  final small = [
    for (final bag in trip.luggage.where((l) => l.kind.isCabin))
      ...trip
          .itemsIn(bag.id)
          .where((i) => i.isLiquid && i.millilitres <= cabinLiquidLimit),
  ];
  final total = small.fold(0, (sum, i) => sum + i.millilitres * i.quantity);
  if (total > cabinLiquidTotal) {
    issues.add(Issue(kind: IssueKind.liquidTotal, items: small));
  }
  final loose = trip.items
      .where((i) => !i.isWorn && trip.bag(i.luggageId) == null)
      .toList();
  if (loose.isNotEmpty) {
    issues.add(Issue(kind: IssueKind.noBag, items: loose));
  }
  return issues;
}

/// The trip after the obvious repair of [issue], or null when the traveller has
/// to decide.
Trip? fixIssue(Trip trip, Issue issue) {
  final cabin = trip.luggage.where((l) => l.kind.isCabin).firstOrNull;
  final hold = trip.luggage.where((l) => !l.kind.isCabin).firstOrNull;
  final target = switch (issue.kind) {
    IssueKind.bigLiquid || IssueKind.holdOnly || IssueKind.liquidTotal => hold,
    IssueKind.cabinOnly => cabin,
    IssueKind.noBag => trip.luggage.firstOrNull,
    IssueKind.overweight => null,
  };
  if (issue.kind == IssueKind.overweight) return rebalance(trip, issue.bag!);
  if (target == null) return null;
  final ids = {for (final i in issue.items) i.id};
  return trip.copyWith(
    items: [
      for (final i in trip.items)
        ids.contains(i.id) ? i.copyWith(luggageId: target.id) : i,
    ],
  );
}

/// Moves items out of an overweight [bag] into bags with room, heaviest first,
/// without breaking cabin rules. Null when that cannot bring it under the limit.
Trip? rebalance(Trip trip, Luggage bag) {
  var result = trip;
  final movable = trip.itemsIn(bag.id)
    ..sort((a, b) => b.totalGrams.compareTo(a.totalGrams));
  for (final item in movable) {
    if (result.spareOf(bag) >= 0) break;
    final target = result.luggage
        .where(
          (l) =>
              l.id != bag.id &&
              result.spareOf(l) >= item.totalGrams &&
              _allowed(item, l),
        )
        .firstOrNull;
    if (target != null) {
      result = result.withItem(item.copyWith(luggageId: target.id));
    }
  }
  return result.spareOf(bag) >= 0 ? result : null;
}

bool _allowed(PackItem item, Luggage bag) => bag.kind.isCabin
    ? item.restriction != Restriction.holdOnly &&
          item.millilitres <= cabinLiquidLimit
    : item.restriction != Restriction.cabinOnly;

/// The heaviest things in [bag] worth wearing on the way instead.
List<PackItem> wearable(Trip trip, Luggage bag) =>
    trip
        .itemsIn(bag.id)
        .where(
          (i) =>
              i.category == ItemCategory.clothing &&
              i.quantity == 1 &&
              i.grams >= 300,
        )
        .toList()
      ..sort((a, b) => b.grams.compareTo(a.grams));
