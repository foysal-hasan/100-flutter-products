import 'package:plantora/core/core.dart';

enum CareKind {
  water('Water', 'Watered'),
  feed('Feed', 'Fed'),
  mist('Mist', 'Misted'),
  repot('Repot', 'Repotted');

  const CareKind(this.label, this.done);

  final String label;
  final String done;
}

/// A plant the user owns.
class GardenPlant extends Entity {
  const GardenPlant({
    required this.id,
    required this.speciesId,
    required this.nickname,
    required this.potCm,
    required this.acquiredAt,
    this.spaceId,
    this.snoozedUntil = const {},
  });

  @override
  final String id;
  final String speciesId;
  final String nickname;
  final String? spaceId;
  final int potCm;
  final DateTime acquiredAt;

  /// Tasks the user postponed, by kind.
  final Map<CareKind, DateTime> snoozedUntil;

  GardenPlant snooze(CareKind kind, DateTime until) => GardenPlant(
    id: id,
    speciesId: speciesId,
    nickname: nickname,
    potCm: potCm,
    acquiredAt: acquiredAt,
    spaceId: spaceId,
    snoozedUntil: {...snoozedUntil, kind: until},
  );

  @override
  List<Object?> get props => [
    id,
    speciesId,
    nickname,
    spaceId,
    potCm,
    acquiredAt,
    snoozedUntil,
  ];
}

/// Something the user did for a plant.
class CareEvent extends Entity {
  const CareEvent({
    required this.id,
    required this.plantId,
    required this.kind,
    required this.at,
  });

  @override
  final String id;
  final String plantId;
  final CareKind kind;
  final DateTime at;

  @override
  List<Object?> get props => [id, plantId, kind, at];
}

/// A dated observation of one plant.
class JournalEntry extends Entity {
  const JournalEntry({
    required this.id,
    required this.plantId,
    required this.at,
    required this.heightCm,
    required this.health,
    required this.note,
  });

  static const healthLabels = [
    'Struggling',
    'Weak',
    'Fine',
    'Good',
    'Thriving',
  ];

  @override
  final String id;
  final String plantId;
  final DateTime at;
  final double heightCm;

  /// From 1 (struggling) to 5 (thriving).
  final int health;
  final String note;

  String get healthLabel => healthLabels[health - 1];

  @override
  List<Object?> get props => [id, plantId, at, heightCm, health, note];
}

/// Entries of [plantId], oldest first.
List<JournalEntry> journalOf(List<JournalEntry> all, String plantId) =>
    all.where((e) => e.plantId == plantId).toList()
      ..sort((a, b) => a.at.compareTo(b.at));
