import 'dart:math' as math;

import 'package:nestling/core/core.dart';

import '../../domain/furniture.dart';
import 'furniture_art.dart';

/// Pieces standing side by side against a wall, all at the same scale.
class RoomScene extends StatelessWidget {
  const RoomScene(
    this.pieces, {
    super.key,
    this.finishes = const {},
    this.radius = 20,
    this.wall,
  });

  final List<Furniture> pieces;

  /// Finish by furniture id; defaults to the first finish.
  final Map<String, String> finishes;
  final double radius;

  /// Wall colour; mixed from the first piece when null.
  final Color? wall;

  static const _gapCm = 26.0;
  static const _floorShare = 0.2;

  Color _colorOf(Furniture piece) =>
      Color(piece.finishValue(finishes[piece.id] ?? piece.finishes.keys.first));

  @override
  Widget build(BuildContext context) {
    final tone = pieces.isEmpty
        ? context.colors.primary
        : _colorOf(pieces.first);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final wallColor =
        wall ??
        Color.lerp(
          isDark ? const Color(0xFF3B332C) : const Color(0xFFF1E7DB),
          tone,
          isDark ? 0.2 : 0.16,
        )!;
    final floorColor = Color.lerp(
      isDark ? const Color(0xFF55453A) : const Color(0xFFD9C2A7),
      tone,
      0.16,
    )!;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: LayoutBuilder(
        builder: (context, box) {
          final standing = pieces.where((p) => !p.kind.isFlat).toList();
          final rugs = pieces.where((p) => p.kind.isFlat).toList();
          final widthCm =
              standing.fold<double>(0, (sum, p) => sum + p.widthCm) +
              _gapCm * (standing.length + 1);
          final tallest = standing.fold<double>(
            60,
            (m, p) => math.max(m, FurnitureArt.heightOf(p)),
          );
          final scale = math.min(
            box.maxWidth / math.max(widthCm, 90),
            box.maxHeight * (1 - _floorShare * 0.55) / (tallest * 1.14),
          );
          final baseline = box.maxHeight * _floorShare * 0.55;
          var x = (box.maxWidth - (widthCm - _gapCm * 2) * scale) / 2;
          return Stack(
            children: [
              Positioned.fill(child: ColoredBox(color: wallColor)),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: box.maxHeight * _floorShare,
                child: ColoredBox(color: floorColor),
              ),
              for (final rug in rugs)
                Positioned(
                  left: rugs.length == pieces.length
                      ? box.maxWidth * 0.1
                      : box.maxWidth * 0.16,
                  right: rugs.length == pieces.length
                      ? box.maxWidth * 0.1
                      : box.maxWidth * 0.16,
                  bottom: rugs.length == pieces.length
                      ? box.maxHeight * 0.14
                      : box.maxHeight * 0.02,
                  height: rugs.length == pieces.length
                      ? box.maxHeight * 0.66
                      : box.maxHeight * 0.13,
                  child: CustomPaint(
                    painter: rugs.length == pieces.length
                        ? FurniturePainter(rug.kind, _colorOf(rug))
                        : _FloorRugPainter(_colorOf(rug)),
                  ),
                ),
              for (final piece in standing)
                () {
                  final width = piece.widthCm * scale;
                  final height = FurnitureArt.heightOf(piece) * scale;
                  final left = x;
                  x += width + _gapCm * scale;
                  return Positioned(
                    left: left,
                    bottom: baseline,
                    width: width,
                    height: height,
                    child: CustomPaint(
                      painter: FurniturePainter(piece.kind, _colorOf(piece)),
                    ),
                  );
                }(),
            ],
          );
        },
      ),
    );
  }
}

/// A rug seen at a low angle, narrowing towards the wall.
class _FloorRugPainter extends CustomPainter {
  const _FloorRugPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    Path shape(double inset) => Path()
      ..moveTo(size.width * (0.1 + inset), size.height * inset * 2)
      ..lineTo(size.width * (0.9 - inset), size.height * inset * 2)
      ..lineTo(size.width * (1 - inset * 1.4), size.height * (1 - inset * 2))
      ..lineTo(size.width * inset * 1.4, size.height * (1 - inset * 2))
      ..close();
    canvas
      ..drawPath(
        shape(0),
        Paint()..color = Color.lerp(color, Colors.black, 0.14)!,
      )
      ..drawPath(shape(0.03), Paint()..color = color)
      ..drawPath(
        shape(0.08),
        Paint()
          ..color = Color.lerp(color, Colors.white, 0.35)!
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
  }

  @override
  bool shouldRepaint(_FloorRugPainter old) => old.color != color;
}

/// Square picture of the piece behind an id.
class ProductThumb extends StatelessWidget {
  const ProductThumb({
    super.key,
    required this.furnitureId,
    this.finish,
    this.size = 64,
  });

  final String furnitureId;
  final String? finish;
  final double size;

  @override
  Widget build(BuildContext context) {
    final piece = context.watch<CollectionCubit<Furniture>>().byId(furnitureId);
    return SizedBox.square(
      dimension: size,
      child: piece == null
          ? const Icon(Icons.chair_outlined)
          : RoomScene(
              [piece],
              radius: size * 0.22,
              finishes: {furnitureId: ?finish},
            ),
    );
  }
}
