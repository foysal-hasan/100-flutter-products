import 'package:tablevine/core/core.dart' show Entity;

const dietaryNeeds = [
  'Vegetarian',
  'Vegan',
  'Gluten free',
  'Dairy free',
  'Nut allergy',
  'Shellfish allergy',
  'Halal',
  'Pregnant',
];

/// Someone the user often dines with.
class Guest extends Entity {
  const Guest({
    required this.id,
    required this.name,
    required this.needs,
    required this.note,
  });

  @override
  final String id;
  final String name;
  final List<String> needs;

  /// Such as "hates coriander".
  final String note;

  @override
  List<Object?> get props => [id, name, needs, note];
}

/// Counts dietary needs at the table, most frequent first.
Map<String, int> tableNeeds(Iterable<Guest> guests, List<String> own) {
  final counts = <String, int>{};
  for (final need in [...own, for (final g in guests) ...g.needs]) {
    counts.update(need, (n) => n + 1, ifAbsent: () => 1);
  }
  return Map.fromEntries(
    counts.entries.toList()..sort((a, b) {
      final order = b.value.compareTo(a.value);
      return order != 0 ? order : a.key.compareTo(b.key);
    }),
  );
}
