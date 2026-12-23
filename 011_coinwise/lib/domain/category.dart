import 'package:coinwise/core/core.dart';

/// A spending or income category. Users can add, restyle and archive them.
class Category extends Entity {
  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.isIncome = false,
    this.isArchived = false,
  });

  /// Stands in for a category that no longer exists.
  static const unknown = Category(
    id: '',
    name: 'Uncategorised',
    icon: 'tag',
    color: 0xFF7D8590,
  );

  @override
  final String id;
  final String name;

  /// Key into the presentation icon set.
  final String icon;

  /// ARGB value.
  final int color;
  final bool isIncome;
  final bool isArchived;

  Category copyWith({
    String? name,
    String? icon,
    int? color,
    bool? isArchived,
  }) => Category(
    id: id,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    isIncome: isIncome,
    isArchived: isArchived ?? this.isArchived,
  );

  @override
  List<Object?> get props => [id, name, icon, color, isIncome, isArchived];
}
