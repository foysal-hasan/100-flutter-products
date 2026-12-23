import 'dart:math' as math;

import 'package:nestling/core/core.dart';

import '../../domain/floor_plan.dart';
import '../../domain/furniture.dart';
import 'plan_symbol.dart';
import 'room_painter.dart';

/// Room from above at a uniform scale. Pieces can be tapped and dragged when
/// [onMoved] is given.
class FloorPlanView extends StatefulWidget {
  const FloorPlanView({
    super.key,
    required this.plan,
    required this.catalog,
    this.selectedId,
    this.problemIds = const {},
    this.snaps = true,
    this.onSelected,
    this.onMoved,
    this.sizeLabel,
  });

  final RoomPlan plan;
  final Map<String, Furniture> catalog;
  final String? selectedId;

  /// Placements outlined as conflicting.
  final Set<String> problemIds;
  final bool snaps;
  final ValueChanged<String?>? onSelected;
  final ValueChanged<Placement>? onMoved;

  /// Formats wall lengths; hidden when null.
  final String Function(int centimetres)? sizeLabel;

  @override
  State<FloorPlanView> createState() => _FloorPlanViewState();
}

class _FloorPlanViewState extends State<FloorPlanView> {
  /// Piece under the finger, updated without saving.
  Placement? _dragged;

  void _drag(Placement placement, Furniture piece, Offset deltaCm) {
    final current = _dragged ?? placement;
    final area = current.footprint(piece);
    final bounds = widget.plan.bounds;
    double keep(double value, double half, double room) =>
        half * 2 >= room ? room / 2 : value.clamp(half, room - half);
    setState(
      () => _dragged = current.copyWith(
        x: keep(current.x + deltaCm.dx, area.width / 2, bounds.width),
        y: keep(current.y + deltaCm.dy, area.height / 2, bounds.height),
      ),
    );
  }

  void _drop(Furniture piece) {
    final dragged = _dragged;
    if (dragged == null) return;
    widget.onMoved!(widget.plan.settle(dragged, piece, snaps: widget.snaps));
    setState(() => _dragged = null);
  }

  @override
  Widget build(BuildContext context) {
    final plan = widget.plan;
    return LayoutBuilder(
      builder: (context, box) {
        final margin = widget.sizeLabel == null ? 8.0 : 26.0;
        final scale = math.min(
          (box.maxWidth - margin * 2) / plan.widthCm,
          (box.maxHeight - margin * 2) / plan.depthCm,
        );
        final width = plan.widthCm * scale;
        final height = plan.depthCm * scale;
        final ordered = [
          for (final placement in plan.placements)
            if (widget.catalog[placement.furnitureId] case final piece?)
              (_dragged?.id == placement.id ? _dragged! : placement, piece),
        ]..sort((a, b) => _layer(a.$2).compareTo(_layer(b.$2)));
        return Center(
          child: SizedBox(
            width: width + margin * 2,
            height: height + margin * 2,
            child: Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    onTap: widget.onSelected == null
                        ? null
                        : () => widget.onSelected!(null),
                    child: CustomPaint(
                      painter: RoomPainter(
                        plan: plan,
                        scale: scale,
                        margin: margin,
                        wall: context.colors.onSurface,
                        floor: context.colors.surfaceContainerLow,
                        line: context.colors.outlineVariant,
                        glass: context.colors.tertiary,
                        labels: widget.sizeLabel == null
                            ? null
                            : (
                                widget.sizeLabel!(plan.widthCm),
                                widget.sizeLabel!(plan.depthCm),
                              ),
                        style: context.text.labelSmall!,
                      ),
                    ),
                  ),
                ),
                for (final (placement, piece) in ordered)
                  _item(placement, piece, scale, margin),
              ],
            ),
          ),
        );
      },
    );
  }

  static int _layer(Furniture piece) => switch (piece.kind) {
    FurnitureKind.rug => 0,
    FurnitureKind.floorLamp => 2,
    _ => 1,
  };

  Widget _item(
    Placement placement,
    Furniture piece,
    double scale,
    double margin,
  ) {
    final area = placement.footprint(piece);
    final isEditable = widget.onMoved != null;
    final outline = widget.problemIds.contains(placement.id)
        ? context.colors.error
        : widget.selectedId == placement.id
        ? context.colors.primary
        : null;
    return Positioned(
      left: margin + area.left * scale,
      top: margin + area.top * scale,
      width: area.width * scale,
      height: area.height * scale,
      child: Semantics(
        label: piece.name,
        button: isEditable,
        child: GestureDetector(
          key: ValueKey('placement_${placement.id}'),
          behavior: HitTestBehavior.opaque,
          onTap: widget.onSelected == null
              ? null
              : () => widget.onSelected!(placement.id),
          onPanStart: isEditable
              ? (_) => widget.onSelected?.call(placement.id)
              : null,
          onPanUpdate: isEditable
              ? (details) => _drag(placement, piece, details.delta / scale)
              : null,
          onPanEnd: isEditable ? (_) => _drop(piece) : null,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: outline == null
                  ? null
                  : Border.all(color: outline, width: 2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: RotatedBox(
              quarterTurns: placement.quarterTurns,
              child: CustomPaint(
                painter: PlanSymbolPainter(
                  piece.kind,
                  Color(piece.finishValue(placement.finish)),
                ),
                size: Size.infinite,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
