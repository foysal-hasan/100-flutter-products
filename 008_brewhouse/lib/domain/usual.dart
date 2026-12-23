import 'package:brewhouse/core/core.dart' show Entity;

import 'drink_config.dart';

/// A drink saved the way the customer likes it.
class Usual extends Entity {
  const Usual({
    required this.id,
    required this.name,
    required this.itemId,
    required this.config,
  });

  @override
  final String id;
  final String name;
  final String itemId;
  final DrinkConfig config;

  @override
  List<Object?> get props => [id, name, itemId, config];
}
