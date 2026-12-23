import 'package:equatable/equatable.dart';

enum SplitMode {
  equal('Equally', 'Everyone selected pays the same.'),
  exact('Amounts', 'Enter what each person owes.'),
  percent('Percent', 'Shares must add up to 100%.'),
  weights('Parts', 'Two parts pay twice as much as one.'),
  items('Items', 'Assign the lines of the receipt.');

  const SplitMode(this.label, this.help);

  final String label;
  final String help;
}

/// One line of a receipt and the people who shared it.
class ReceiptItem extends Equatable {
  const ReceiptItem({
    required this.name,
    required this.cents,
    required this.sharedBy,
  });

  final String name;
  final int cents;
  final List<String> sharedBy;

  @override
  List<Object?> get props => [name, cents, sharedBy];
}

/// How an expense is split, as entered: cents for exact amounts, percentages,
/// parts, or 1 for everyone who takes part in an equal split.
class SplitDraft extends Equatable {
  const SplitDraft({
    this.mode = SplitMode.equal,
    this.values = const {},
    this.items = const [],
  });

  final SplitMode mode;

  /// Empty means an equal split between all members.
  final Map<String, num> values;
  final List<ReceiptItem> items;

  /// Cents per person for [total], in the order of [members].
  Map<String, int> sharesOf(int total, List<String> members) => switch (mode) {
    SplitMode.equal => splitEqually(total, [
      for (final m in members)
        if (values.isEmpty || (values[m] ?? 0) > 0) m,
    ]),
    SplitMode.exact => {
      for (final m in members)
        if ((values[m] ?? 0) > 0) m: values[m]!.round(),
    },
    SplitMode.percent || SplitMode.weights => splitByWeights(total, values),
    SplitMode.items => splitItems(total, items),
  };

  /// Why the draft cannot split [total], or null when it can.
  String? problem(int total, String Function(int cents) format) =>
      mode == SplitMode.equal && values.isEmpty
      ? null
      : splitProblem(
          mode: mode,
          total: total,
          values: values,
          items: items,
          format: format,
        );

  @override
  List<Object?> get props => [mode, values, items];
}

/// Splits [cents] evenly; leftover cents go to the first members.
Map<String, int> splitEqually(int cents, List<String> members) => {
  for (final (i, m) in members.indexed)
    m: cents ~/ members.length + (i < cents % members.length ? 1 : 0),
};

/// Splits [cents] in proportion to [weights] without losing a cent: leftover
/// cents go to the largest fractions. Members with zero weight are left out.
Map<String, int> splitByWeights(int cents, Map<String, num> weights) {
  final active = {
    for (final MapEntry(:key, :value) in weights.entries)
      if (value > 0) key: value,
  };
  final total = active.values.fold<num>(0, (s, w) => s + w);
  if (total <= 0) return const {};
  final exact = {
    for (final MapEntry(:key, :value) in active.entries)
      key: cents * value / total,
  };
  final result = {
    for (final MapEntry(:key, :value) in exact.entries) key: value.floor(),
  };
  var left = cents - result.values.fold<int>(0, (s, v) => s + v);
  final order = exact.keys.toList()
    ..sort((a, b) {
      final byFraction = (exact[b]! - result[b]!).compareTo(
        exact[a]! - result[a]!,
      );
      return byFraction != 0 ? byFraction : a.compareTo(b);
    });
  for (final member in order) {
    if (left-- <= 0) break;
    result[member] = result[member]! + 1;
  }
  return result;
}

/// Splits receipt [items] between the people assigned to them. The rest of
/// [total], such as tax and tip, follows each person's share of the items.
Map<String, int> splitItems(int total, List<ReceiptItem> items) {
  final shares = <String, int>{};
  for (final item in items) {
    splitEqually(
      item.cents,
      item.sharedBy,
    ).forEach((m, cents) => shares[m] = (shares[m] ?? 0) + cents);
  }
  final extra = total - items.fold<int>(0, (s, i) => s + i.cents);
  if (extra <= 0) return shares;
  splitByWeights(
    extra,
    shares,
  ).forEach((m, cents) => shares[m] = shares[m]! + cents);
  return shares;
}

/// Why [values] cannot split [total], or null when they can. Values are cents
/// for exact amounts, percentages, or parts.
String? splitProblem({
  required SplitMode mode,
  required int total,
  required Map<String, num> values,
  required List<ReceiptItem> items,
  required String Function(int cents) format,
}) {
  switch (mode) {
    case SplitMode.equal:
      return values.values.any((v) => v > 0) ? null : 'Choose who takes part';
    case SplitMode.exact:
      final sum = values.values.fold<int>(0, (s, v) => s + v.round());
      return sum == total
          ? null
          : sum < total
          ? '${format(total - sum)} left to assign'
          : '${format(sum - total)} too much';
    case SplitMode.percent:
      final sum = values.values.fold<num>(0, (s, v) => s + v);
      if ((sum - 100).abs() < 0.001) return null;
      return sum < 100
          ? '${_trim(100 - sum)}% left to assign'
          : '${_trim(sum - 100)}% too much';
    case SplitMode.weights:
      return values.values.any((v) => v > 0)
          ? null
          : 'Give at least one person a part';
    case SplitMode.items:
      if (items.isEmpty) return 'Add the first item';
      if (items.any((i) => i.sharedBy.isEmpty)) {
        return 'Assign every item to someone';
      }
      final sum = items.fold<int>(0, (s, i) => s + i.cents);
      return sum <= total
          ? null
          : 'The items cost ${format(sum - total)} more than the total';
  }
}

String _trim(num v) => v.toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '');
