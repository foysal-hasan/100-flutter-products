import 'package:unitly/core/core.dart';

import 'units.dart';

/// A unit the user defined as a multiple of a built-in one.
class CustomUnit extends Entity {
  const CustomUnit({
    required this.id,
    required this.category,
    required this.name,
    required this.symbol,
    required this.amount,
    required this.of,
  });

  @override
  final String id;
  final UnitCategory category;
  final String name;
  final String symbol;

  /// One of this unit equals [amount] of the unit with symbol [of].
  final double amount;
  final String of;

  Unit get unit => Unit.any(symbol, name, amount * category.unit(of).factor);

  @override
  List<Object?> get props => [id, category, name, symbol, amount, of];
}

/// Built-in and custom units together.
class Catalog {
  Catalog(Iterable<CustomUnit> custom) {
    for (final item in custom) {
      (_custom[item.category] ??= []).add(item.unit);
    }
  }

  final _custom = <UnitCategory, List<Unit>>{};

  List<Unit> unitsOf(UnitCategory category) => [
    ...category.units,
    ...?_custom[category],
  ];

  /// Null when a custom unit has been deleted.
  Unit? find(UnitCategory category, String symbol) =>
      unitsOf(category).where((u) => u.symbol == symbol).firstOrNull;

  /// Exact symbols win over names, so "MB" is never read as something else.
  List<(UnitCategory, Unit)> lookup(String word) {
    final text = word.trim();
    if (text.isEmpty) return const [];
    final lower = text.toLowerCase();
    final exact = <(UnitCategory, Unit)>[];
    final loose = <(UnitCategory, Unit)>[];
    for (final category in UnitCategory.values) {
      for (final unit in unitsOf(category)) {
        final name = unit.name.toLowerCase();
        if (unit.symbol == text) {
          exact.add((category, unit));
        } else if (unit.symbol.toLowerCase() == lower ||
            name == lower ||
            '${name}s' == lower ||
            unit.aliases.contains(lower)) {
          loose.add((category, unit));
        }
      }
    }
    return [...exact, ...loose];
  }
}

String? symbolError(String symbol, UnitCategory category, Catalog catalog) {
  final text = symbol.trim();
  if (text.isEmpty) return 'Required';
  if (text.length > 8) return 'Use up to 8 characters';
  if (RegExp(r'\d').hasMatch(text)) return 'Leave out digits';
  final isTaken = catalog
      .unitsOf(category)
      .any((u) => u.symbol.toLowerCase() == text.toLowerCase());
  return isTaken ? 'Already used in ${category.label}' : null;
}
