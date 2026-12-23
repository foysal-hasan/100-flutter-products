import 'package:nestling/core/core.dart';

import 'furniture.dart';

/// A finish that can be ordered as a free sample.
class Swatch extends Equatable {
  const Swatch({
    required this.material,
    required this.finish,
    required this.color,
  });

  final String material;
  final String finish;
  final int color;

  String get id => '$material/$finish';

  @override
  List<Object?> get props => [material, finish, color];
}

/// Every distinct material and finish in the catalogue, grouped by material.
List<Swatch> swatchesOf(List<Furniture> catalog) {
  final byId = <String, Swatch>{};
  for (final piece in catalog) {
    for (final finish in piece.finishes.keys) {
      final swatch = Swatch(
        material: piece.material,
        finish: finish,
        color: piece.finishValue(finish),
      );
      byId.putIfAbsent(swatch.id, () => swatch);
    }
  }
  return byId.values.toList()..sort((a, b) => a.id.compareTo(b.id));
}

class SampleBox extends Entity {
  const SampleBox({
    required this.id,
    required this.swatchIds,
    required this.orderedAt,
    required this.address,
  });

  static const limit = 5;
  static const travel = Duration(days: 3);

  @override
  final String id;
  final List<String> swatchIds;
  final DateTime orderedAt;
  final String address;

  DateTime get arrivesAt => orderedAt.add(travel);

  bool hasArrived(DateTime now) => !now.isBefore(arrivesAt);

  @override
  List<Object?> get props => [id, swatchIds, orderedAt, address];
}

/// Finishes already sent in earlier [boxes].
Set<String> sentSwatches(List<SampleBox> boxes) => {
  for (final box in boxes) ...box.swatchIds,
};
