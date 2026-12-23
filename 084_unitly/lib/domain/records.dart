import 'package:unitly/core/core.dart';

import 'units.dart';

/// A saved pair of units.
class Favourite extends Entity {
  const Favourite({
    required this.id,
    required this.category,
    required this.from,
    required this.to,
  });

  @override
  final String id;
  final UnitCategory category;
  final String from;
  final String to;

  bool matches(UnitCategory category, Unit from, Unit to) =>
      this.category == category &&
      this.from == from.symbol &&
      this.to == to.symbol;

  @override
  List<Object?> get props => [id, category, from, to];
}

/// A conversion kept in the history.
class Conversion extends Entity {
  const Conversion({
    required this.id,
    required this.category,
    required this.from,
    required this.to,
    required this.value,
    required this.createdAt,
    this.note = '',
  });

  @override
  final String id;
  final UnitCategory category;
  final String from;
  final String to;
  final double value;
  final DateTime createdAt;
  final String note;

  /// Whether this repeats [other], ignoring when it happened.
  bool repeats(Conversion other) =>
      category == other.category &&
      from == other.from &&
      to == other.to &&
      value == other.value;

  @override
  List<Object?> get props => [id, category, from, to, value, createdAt, note];
}

/// One line of a project: [quantity] times [value] in [unit].
class Measurement extends Equatable {
  const Measurement({
    required this.id,
    required this.name,
    required this.value,
    required this.unit,
    this.quantity = 1,
  });

  final String id;
  final String name;
  final double value;
  final String unit;
  final int quantity;

  @override
  List<Object?> get props => [id, name, value, unit, quantity];
}

/// A list of measurements in mixed units, totalled in one.
class Project extends Entity {
  const Project({
    required this.id,
    required this.name,
    required this.category,
    required this.target,
    required this.items,
    required this.updatedAt,
  });

  @override
  final String id;
  final String name;
  final UnitCategory category;

  /// Symbol of the unit results are shown in.
  final String target;
  final List<Measurement> items;
  final DateTime updatedAt;

  Project copyWith({
    String? name,
    String? target,
    List<Measurement>? items,
    DateTime? updatedAt,
  }) => Project(
    id: id,
    name: name ?? this.name,
    category: category,
    target: target ?? this.target,
    items: items ?? this.items,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  @override
  List<Object?> get props => [id, name, category, target, items, updatedAt];
}

/// A line converted to the project's unit; null when its unit was deleted.
double? lineTotal(
  Measurement item,
  Unit? Function(String symbol) unitOf,
  Unit target,
) {
  final unit = unitOf(item.unit);
  return unit == null
      ? null
      : convert(item.value, unit, target) * item.quantity;
}

double projectTotal(
  Project project,
  Unit? Function(String symbol) unitOf,
  Unit target,
) => project.items.fold(
  0,
  (sum, item) => sum + (lineTotal(item, unitOf, target) ?? 0),
);
