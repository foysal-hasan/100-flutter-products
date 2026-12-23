import 'package:simmer/core/core.dart' show Entity;

/// A user-made collection of recipes.
class Cookbook extends Entity {
  const Cookbook({
    required this.id,
    required this.name,
    required this.color,
    required this.recipeIds,
  });

  static const colors = [
    0xFFD9822B,
    0xFF3F7F5A,
    0xFFA63A2B,
    0xFF4B6A9B,
    0xFF7A4E8A,
    0xFF6B5B4B,
  ];

  @override
  final String id;
  final String name;
  final int color;
  final List<String> recipeIds;

  Cookbook toggle(String recipeId) => copyWith(
    recipeIds: recipeIds.contains(recipeId)
        ? recipeIds.where((id) => id != recipeId).toList()
        : [...recipeIds, recipeId],
  );

  Cookbook copyWith({String? name, int? color, List<String>? recipeIds}) =>
      Cookbook(
        id: id,
        name: name ?? this.name,
        color: color ?? this.color,
        recipeIds: recipeIds ?? this.recipeIds,
      );

  @override
  List<Object?> get props => [id, name, color, recipeIds];
}
