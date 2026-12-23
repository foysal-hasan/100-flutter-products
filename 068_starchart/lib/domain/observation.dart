import 'package:starchart/core/core.dart';

import 'deep_sky.dart';

/// A logged sighting.
class Observation extends Entity {
  const Observation({
    required this.id,
    required this.targetId,
    required this.at,
    required this.siteName,
    required this.instrument,
    required this.rating,
    this.notes = '',
  });

  @override
  final String id;
  final String targetId;

  /// Local clock time at the site.
  final DateTime at;
  final String siteName;
  final Instrument instrument;

  /// How good the view was, 1 to 5.
  final int rating;
  final String notes;

  @override
  List<Object?> get props => [
    id,
    targetId,
    at,
    siteName,
    instrument,
    rating,
    notes,
  ];
}

/// An object on the observing plan; [id] is the target id.
class PlanItem extends Entity {
  const PlanItem({required this.id, required this.addedAt});

  @override
  final String id;
  final DateTime addedAt;

  @override
  List<Object?> get props => [id, addedAt];
}
