import 'package:nestling/core/core.dart';

import 'furniture.dart';

enum Wall {
  top('Top'),
  right('Right'),
  bottom('Bottom'),
  left('Left');

  const Wall(this.label);

  final String label;

  bool get isHorizontal => this == top || this == bottom;
}

/// A door or window. [offsetCm] runs from the left or upper corner.
class Opening extends Equatable {
  const Opening({
    required this.wall,
    required this.offsetCm,
    required this.widthCm,
  });

  final Wall wall;
  final double offsetCm;
  final double widthCm;

  @override
  List<Object?> get props => [wall, offsetCm, widthCm];
}

/// A piece on the floor plan. [x] and [y] are its centre in centimetres.
class Placement extends Equatable {
  const Placement({
    required this.id,
    required this.furnitureId,
    required this.finish,
    required this.x,
    required this.y,
    this.quarterTurns = 0,
  });

  final String id;
  final String furnitureId;
  final String finish;
  final double x;
  final double y;
  final int quarterTurns;

  Placement copyWith({
    double? x,
    double? y,
    int? quarterTurns,
    String? finish,
  }) => Placement(
    id: id,
    furnitureId: furnitureId,
    finish: finish ?? this.finish,
    x: x ?? this.x,
    y: y ?? this.y,
    quarterTurns: (quarterTurns ?? this.quarterTurns) % 4,
  );

  /// Floor area covered by [piece] after rotation.
  Rect footprint(Furniture piece) {
    final isSideways = quarterTurns.isOdd;
    return Rect.fromCenter(
      center: Offset(x, y),
      width: (isSideways ? piece.depthCm : piece.widthCm).toDouble(),
      height: (isSideways ? piece.widthCm : piece.depthCm).toDouble(),
    );
  }

  @override
  List<Object?> get props => [id, furnitureId, finish, x, y, quarterTurns];
}

/// Something wrong with a plan, and the placements involved.
class PlanIssue extends Equatable {
  const PlanIssue(this.message, this.placementIds);

  final String message;
  final Set<String> placementIds;

  @override
  List<Object?> get props => [message, placementIds];
}
