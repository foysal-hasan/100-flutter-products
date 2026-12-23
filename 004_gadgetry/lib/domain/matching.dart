import 'package:gadgetry/core/core.dart';

import 'gadget.dart';

/// Scores [gadget] against everything in its category.
///
/// Each trait is the average of its specs, scaled between the weakest (0) and
/// strongest (100) product of the category.
Map<Trait, int> traitScores(Gadget gadget, List<Gadget> all) {
  final peers = all.where((g) => g.category == gadget.category).toList();
  final scores = <Trait, List<double>>{};
  for (final spec in gadget.specs) {
    final trait = spec.trait;
    final amount = spec.amount;
    if (trait == null || amount == null) continue;
    final amounts = [
      for (final peer in peers)
        for (final other in peer.specs)
          if (other.label == spec.label) ?other.amount,
    ];
    scores
        .putIfAbsent(trait, () => [])
        .add(_scale(amount, amounts, isLowerBetter: spec.isLowerBetter));
  }
  scores[Trait.value] = [
    _scale(
      gadget.price,
      peers.map((p) => p.price).toList(),
      isLowerBetter: true,
    ),
  ];
  return {
    for (final trait in Trait.values)
      if (scores[trait] case final list?)
        trait: (list.reduce((a, b) => a + b) / list.length * 100).round(),
  };
}

double _scale(double amount, List<double> all, {required bool isLowerBetter}) {
  final low = all.reduce((a, b) => a < b ? a : b);
  final high = all.reduce((a, b) => a > b ? a : b);
  if (low == high) return 1;
  final share = (amount - low) / (high - low);
  return isLowerBetter ? 1 - share : share;
}

/// How well [gadget] suits [priorities], from 0 to 100, or null without
/// priorities. Chosen traits count three times as much as the others.
int? matchScore(Gadget gadget, List<Gadget> all, Set<Trait> priorities) {
  if (priorities.isEmpty) return null;
  final scores = traitScores(gadget, all);
  var sum = 0;
  var weight = 0;
  for (final MapEntry(key: trait, value: score) in scores.entries) {
    final factor = priorities.contains(trait) ? 3 : 1;
    sum += score * factor;
    weight += factor;
  }
  return (sum / weight).round();
}

/// One line of a comparison.
class SpecRow extends Equatable {
  const SpecRow({
    required this.label,
    required this.values,
    required this.winners,
  });

  static const missing = 'Not listed';

  final String label;
  final List<String> values;

  /// Columns with the best value; empty when it is a tie or not comparable.
  final Set<int> winners;

  bool get isSame => values.toSet().length == 1;

  @override
  List<Object?> get props => [label, values, winners];
}

/// Rows for every spec any of [gadgets] has, price first.
List<SpecRow> compareSpecs(List<Gadget> gadgets) {
  final labels = {
    for (final gadget in gadgets)
      for (final spec in gadget.specs) spec.label,
  };
  Set<int> best(List<double?> amounts, {required bool isLowerBetter}) {
    final known = amounts.nonNulls.toList();
    if (known.length < 2 || known.toSet().length == 1) return const {};
    final top = known.reduce((a, b) => (a < b) == isLowerBetter ? a : b);
    return {
      for (final (i, amount) in amounts.indexed)
        if (amount == top) i,
    };
  }

  return [
    SpecRow(
      label: 'Price',
      values: [for (final g in gadgets) Fmt.money(g.price, decimals: 0)],
      winners: best([for (final g in gadgets) g.price], isLowerBetter: true),
    ),
    for (final label in labels)
      () {
        final specs = [
          for (final gadget in gadgets)
            gadget.specs.where((s) => s.label == label).firstOrNull,
        ];
        return SpecRow(
          label: label,
          values: [for (final spec in specs) spec?.value ?? SpecRow.missing],
          winners: best([
            for (final spec in specs) spec?.amount,
          ], isLowerBetter: specs.nonNulls.first.isLowerBetter),
        );
      }(),
  ];
}

const compareLimit = 3;

/// Adds or removes [id], dropping the oldest entry beyond [compareLimit].
List<String> toggleCompared(List<String> ids, String id) {
  if (ids.contains(id)) return ids.where((other) => other != id).toList();
  return [...ids.skip(ids.length >= compareLimit ? 1 : 0), id];
}

enum GadgetSort {
  match('Best match'),
  priceLow('Price: low to high'),
  priceHigh('Price: high to low'),
  biggestDrop('Biggest price drop');

  const GadgetSort(this.label);

  final String label;
}

/// Search, category and order of the store.
List<Gadget> browse(
  List<Gadget> all, {
  String query = '',
  String? category,
  GadgetSort sort = GadgetSort.match,
  Set<Trait> priorities = const {},
  double? maxPrice,
}) {
  final words = query.trim().toLowerCase().split(RegExp(r'\s+'));
  final results = all.where((g) {
    final text = '${g.name} ${g.category} ${g.summary}'.toLowerCase();
    return (category == null || g.category == category) &&
        (maxPrice == null || g.price <= maxPrice) &&
        words.every(text.contains);
  }).toList();
  double drop(Gadget g) => 1 - g.price / g.highestPrice;
  return switch (sort) {
    GadgetSort.match when priorities.isEmpty => results,
    GadgetSort.match => [
      ...results.where((g) => !g.isAccessory).toList()..sort(
        (a, b) => matchScore(
          b,
          all,
          priorities,
        )!.compareTo(matchScore(a, all, priorities)!),
      ),
      ...results.where((g) => g.isAccessory),
    ],
    GadgetSort.priceLow => results..sort((a, b) => a.price.compareTo(b.price)),
    GadgetSort.priceHigh => results..sort((a, b) => b.price.compareTo(a.price)),
    GadgetSort.biggestDrop =>
      results..sort((a, b) => drop(b).compareTo(drop(a))),
  };
}
