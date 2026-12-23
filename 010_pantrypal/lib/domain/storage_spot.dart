import 'package:pantrypal/core/core.dart' show Entity;

enum SpotKind {
  fridge('Fridge'),
  freezer('Freezer'),
  cupboard('Cupboard'),
  counter('Counter');

  const SpotKind(this.label);

  final String label;
}

/// A place where food is kept.
class StorageSpot extends Entity {
  const StorageSpot({required this.id, required this.name, required this.kind});

  @override
  final String id;
  final String name;
  final SpotKind kind;

  @override
  List<Object?> get props => [id, name, kind];
}
