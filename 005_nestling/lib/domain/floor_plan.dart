import 'dart:math' as math;

import 'package:nestling/core/core.dart';

import 'furniture.dart';
import 'placement.dart';

export 'placement.dart';

/// A room at real size with a budget and placed furniture.
class RoomPlan extends Entity {
  const RoomPlan({
    required this.id,
    required this.name,
    required this.widthCm,
    required this.depthCm,
    required this.budget,
    required this.door,
    required this.window,
    this.placements = const [],
  });

  static const minSide = 150;
  static const maxSide = 1200;

  /// Pieces closer to a wall than this are pushed against it.
  static const snapCm = 14.0;
  static const walkwayCm = 60.0;

  @override
  final String id;
  final String name;
  final int widthCm;
  final int depthCm;
  final double budget;
  final Opening door;
  final Opening window;
  final List<Placement> placements;

  Rect get bounds =>
      Rect.fromLTWH(0, 0, widthCm.toDouble(), depthCm.toDouble());

  double get areaM2 => widthCm * depthCm / 10000;

  /// Floor the open door sweeps over.
  Rect get doorSwing {
    final size = door.widthCm;
    return switch (door.wall) {
      Wall.top => Rect.fromLTWH(door.offsetCm, 0, size, size),
      Wall.bottom => Rect.fromLTWH(door.offsetCm, depthCm - size, size, size),
      Wall.left => Rect.fromLTWH(0, door.offsetCm, size, size),
      Wall.right => Rect.fromLTWH(widthCm - size, door.offsetCm, size, size),
    };
  }

  RoomPlan copyWith({
    String? name,
    int? widthCm,
    int? depthCm,
    double? budget,
    Opening? door,
    Opening? window,
    List<Placement>? placements,
  }) => RoomPlan(
    id: id,
    name: name ?? this.name,
    widthCm: widthCm ?? this.widthCm,
    depthCm: depthCm ?? this.depthCm,
    budget: budget ?? this.budget,
    door: door ?? this.door,
    window: window ?? this.window,
    placements: placements ?? this.placements,
  );

  RoomPlan withPlacement(Placement placement) => copyWith(
    placements: [
      for (final other in placements)
        other.id == placement.id ? placement : other,
      if (placements.every((p) => p.id != placement.id)) placement,
    ],
  );

  RoomPlan without(String placementId) => copyWith(
    placements: placements.where((p) => p.id != placementId).toList(),
  );

  double spent(Map<String, Furniture> catalog) => placements.fold(
    0,
    (sum, p) => sum + (catalog[p.furnitureId]?.price ?? 0),
  );

  /// Keeps [placement] inside the walls and, with [snaps], aligns it to a wall
  /// or a five centimetre grid.
  Placement settle(Placement placement, Furniture piece, {bool snaps = true}) {
    final area = placement.footprint(piece);
    double axis(double center, double size, double room) {
      final half = size / 2;
      if (size >= room) return room / 2;
      if (snaps && center - half < snapCm) return half;
      if (snaps && room - center - half < snapCm) return room - half;
      final aligned = snaps ? (center / 5).round() * 5.0 : center;
      return aligned.clamp(half, room - half);
    }

    return placement.copyWith(
      x: axis(placement.x, area.width, bounds.width),
      y: axis(placement.y, area.height, bounds.height),
    );
  }

  /// A clear spot for [piece], along the walls first, or null when it cannot
  /// stand anywhere without a conflict.
  Placement? findSpot(
    Furniture piece,
    String finish,
    Map<String, Furniture> catalog, {
    required String id,
  }) {
    Placement? best;
    var bestDistance = double.infinity;
    for (var turns = 0; turns < 2; turns++) {
      final sample = Placement(
        id: id,
        furnitureId: piece.id,
        finish: finish,
        x: 0,
        y: 0,
        quarterTurns: turns,
      ).footprint(piece);
      final halfW = sample.width / 2;
      final halfH = sample.height / 2;
      if (sample.width > widthCm || sample.height > depthCm) continue;
      for (var y = halfH; y <= depthCm - halfH; y += 10) {
        for (var x = halfW; x <= widthCm - halfW; x += 10) {
          final candidate = Placement(
            id: id,
            furnitureId: piece.id,
            finish: finish,
            x: x,
            y: y,
            quarterTurns: turns,
          );
          final area = candidate.footprint(piece);
          final wall = [
            area.left,
            area.top,
            widthCm - area.right,
            depthCm - area.bottom,
          ].reduce(math.min);
          if (wall >= bestDistance) continue;
          if (_isBlocked(area, piece, catalog)) continue;
          best = candidate;
          bestDistance = wall;
        }
      }
      if (best != null) return best;
    }
    return best;
  }

  bool _isBlocked(Rect area, Furniture piece, Map<String, Furniture> catalog) {
    if (piece.kind.isFlat) return false;
    if (_overlap(area, doorSwing)) return true;
    return placements.any((other) {
      final otherPiece = catalog[other.furnitureId];
      return otherPiece != null &&
          !otherPiece.kind.isFlat &&
          _overlap(area, other.footprint(otherPiece));
    });
  }

  /// Touching edges do not count.
  static bool _overlap(Rect a, Rect b) {
    final shared = a.intersect(b);
    return shared.width > 1 && shared.height > 1;
  }

  /// Everything wrong with the layout: pieces too large, collisions, a blocked
  /// door and gaps too narrow to walk through.
  List<PlanIssue> issues(Map<String, Furniture> catalog) {
    final placed = [
      for (final placement in placements)
        if (catalog[placement.furnitureId] case final piece?)
          if (!piece.kind.isFlat)
            (placement, piece, placement.footprint(piece)),
    ];
    final issues = <PlanIssue>[];
    for (final (i, (placement, piece, area)) in placed.indexed) {
      final isInside =
          area.left >= -1 &&
          area.top >= -1 &&
          area.right <= widthCm + 1 &&
          area.bottom <= depthCm + 1;
      if (!isInside) {
        issues.add(
          PlanIssue('${piece.name} is too large for this room', {placement.id}),
        );
        continue;
      }
      if (_overlap(area, doorSwing)) {
        issues.add(PlanIssue('${piece.name} blocks the door', {placement.id}));
      }
      for (final (other, otherPiece, otherArea) in placed.skip(i + 1)) {
        final ids = {placement.id, other.id};
        if (_overlap(area, otherArea)) {
          issues.add(
            PlanIssue('${piece.name} and ${otherPiece.name} overlap', ids),
          );
        } else if (_gap(area, otherArea) case final gap?
            when gap > 8 &&
                gap < walkwayCm &&
                !_belongTogether(piece, otherPiece)) {
          issues.add(
            PlanIssue(
              'Only ${gap.round()} cm to walk between ${piece.name} and '
              '${otherPiece.name}',
              ids,
            ),
          );
        }
      }
    }
    return issues;
  }

  /// Distance between facing sides, or null when they do not face each other.
  static double? _gap(Rect a, Rect b) {
    final overlapX = math.min(a.right, b.right) - math.max(a.left, b.left);
    final overlapY = math.min(a.bottom, b.bottom) - math.max(a.top, b.top);
    if (overlapY > 20) {
      return math.max(a.left, b.left) - math.min(a.right, b.right);
    }
    if (overlapX > 20) {
      return math.max(a.top, b.top) - math.min(a.bottom, b.bottom);
    }
    return null;
  }

  /// Seats at tables, tables at sofas and lamps anywhere may stand close.
  static bool _belongTogether(Furniture a, Furniture b) {
    const close = {
      FurnitureKind.coffeeTable,
      FurnitureKind.chair,
      FurnitureKind.bench,
      FurnitureKind.nightstand,
      FurnitureKind.floorLamp,
    };
    return close.contains(a.kind) || close.contains(b.kind);
  }

  @override
  List<Object?> get props => [
    id,
    name,
    widthCm,
    depthCm,
    budget,
    door,
    window,
    placements,
  ];
}
