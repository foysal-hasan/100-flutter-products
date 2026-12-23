import 'dart:math' as math;

import 'package:gadgetry/core/core.dart';

import '../../domain/gadget.dart';

part 'device_shapes.dart';

/// Front view of a device in its colour, on a 100 x 100 canvas.
class DeviceArt extends StatelessWidget {
  const DeviceArt({super.key, required this.kind, required this.color});

  DeviceArt.of(Gadget gadget, {super.key})
    : kind = gadget.kind,
      color = Color(gadget.color);

  final GadgetKind kind;
  final Color color;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: CustomPaint(painter: _DevicePainter(kind, color)),
  );
}

class _DevicePainter extends CustomPainter {
  _DevicePainter(this.kind, this.color);

  final GadgetKind kind;
  final Color color;

  late final _body = Paint()..color = color;
  late final _dark = Paint()..color = Color.lerp(color, Colors.black, 0.35)!;
  late final _light = Paint()..color = Color.lerp(color, Colors.white, 0.35)!;
  static final _ink = Paint()..color = const Color(0xFF14171F);
  static final _metal = Paint()..color = const Color(0xFFC7CEDB);

  late Canvas _c;

  void _box(
    double l,
    double t,
    double r,
    double b,
    double radius,
    Paint paint,
  ) =>
      _c.drawRRect(RRect.fromLTRBR(l, t, r, b, Radius.circular(radius)), paint);

  void _dot(double x, double y, double radius, Paint paint) =>
      _c.drawCircle(Offset(x, y), radius, paint);

  Paint _stroke(Paint base, double width) => Paint()
    ..color = base.color
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = width;

  /// Screen with a wallpaper made of two bands of the device colour.
  void _screen(double l, double t, double r, double b, double radius) {
    final shape = RRect.fromLTRBR(l, t, r, b, Radius.circular(radius));
    _c
      ..save()
      ..clipRRect(shape)
      ..drawRect(
        Rect.fromLTRB(l, t, r, b),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(color, Colors.white, 0.42)!,
              Color.lerp(color, Colors.black, 0.3)!,
            ],
          ).createShader(Rect.fromLTRB(l, t, r, b)),
      )
      ..drawCircle(
        Offset(l + (r - l) * 0.85, t + (b - t) * 0.9),
        (b - t) * 0.55,
        Paint()..color = Colors.white.withValues(alpha: 0.16),
      )
      ..drawCircle(
        Offset(l + (r - l) * 0.95, t + (b - t) * 1.02),
        (b - t) * 0.38,
        Paint()..color = Colors.white.withValues(alpha: 0.18),
      )
      ..restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    _c = canvas..scale(size.width / 100, size.height / 100);
    canvas.drawOval(
      const Rect.fromLTWH(18, 91, 64, 6),
      Paint()..color = const Color(0x22000000),
    );
    switch (kind) {
      case GadgetKind.phone:
        _phone();
      case GadgetKind.fold:
        _box(16, 14, 84, 92, 6, _dark);
        _screen(19, 17, 81, 89, 4);
        _c.drawLine(
          const Offset(50, 17),
          const Offset(50, 89),
          _stroke(_dark, 1),
        );
        _dot(74, 24, 1.6, _ink);
      case GadgetKind.laptop:
        _c.translate(0, 12);
        _box(17, 22, 83, 72, 4, _ink);
        _screen(20, 25, 80, 68, 2);
        _box(6, 72, 94, 80, 4, _metal);
        _box(40, 72, 60, 75, 2, _light);
      case GadgetKind.headphones:
        _headphones();
      case GadgetKind.buds:
        _buds();
      case GadgetKind.speaker:
        _speaker();
      case GadgetKind.watch:
        _watch(isBand: false);
      case GadgetKind.band:
        _watch(isBand: true);
      case GadgetKind.camera:
        _camera();
      case GadgetKind.actionCam:
        _box(20, 30, 80, 80, 8, _ink);
        _box(20, 30, 80, 38, 4, _body);
        _dot(62, 58, 15, _metal);
        _dot(62, 58, 11.5, _ink);
        _dot(62, 58, 6, _dark);
        _dot(59, 55, 2, _light);
        _screen(27, 46, 43, 62, 2);
        _dot(30, 72, 2, _body);
      case GadgetKind.charger:
        _box(38, 20, 44, 34, 1.5, _metal);
        _box(56, 20, 62, 34, 1.5, _metal);
        _box(26, 32, 74, 88, 9, _body);
        _box(26, 32, 74, 48, 9, _light);
        for (final y in [60.0, 69.0, 78.0]) {
          _box(42, y, 58, y + 4, 2, _ink);
        }
      case GadgetKind.hub:
        _c.drawPath(
          Path()
            ..moveTo(50, 42)
            ..cubicTo(50, 24, 74, 34, 74, 14),
          _stroke(_dark, 4),
        );
        _box(68, 8, 80, 18, 2, _metal);
        _box(12, 42, 88, 66, 6, _body);
        for (final x in [20.0, 34.0, 48.0]) {
          _box(x, 50, x + 9, 57, 1.5, _ink);
        }
        _box(63, 48, 78, 60, 1.5, _ink);
      case GadgetKind.sleeve:
        _box(14, 30, 86, 86, 6, _dark);
        _box(14, 24, 86, 62, 6, _body);
        for (var x = 20.0; x < 84; x += 5) {
          _c.drawLine(Offset(x, 59), Offset(x + 2.4, 59), _stroke(_light, 0.9));
        }
        _dot(50, 54, 2.6, _metal);
      case GadgetKind.powerBank:
        _box(30, 14, 70, 90, 8, _body);
        _box(30, 14, 70, 30, 8, _dark);
        _box(43, 19, 57, 23, 2, _ink);
        for (var i = 0; i < 4; i++) {
          _dot(41 + i * 6, 80, 1.5, i < 3 ? _light : _dark);
        }
    }
  }

  @override
  bool shouldRepaint(_DevicePainter old) =>
      old.kind != kind || old.color != color;
}

/// Device picture on engineering paper.
class DeviceStage extends StatelessWidget {
  const DeviceStage({
    super.key,
    required this.kind,
    required this.color,
    this.padding = 12,
    this.radius = 10,
  });

  DeviceStage.of(
    Gadget gadget, {
    super.key,
    this.padding = 12,
    this.radius = 10,
  }) : kind = gadget.kind,
       color = Color(gadget.color);

  final GadgetKind kind;
  final Color color;
  final double padding;
  final double radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: CustomPaint(
      painter: _GridPainter(
        Color.alphaBlend(
          color.withValues(alpha: 0.10),
          context.colors.surfaceContainerLow,
        ),
        color.withValues(alpha: 0.13),
      ),
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Center(
          child: DeviceArt(kind: kind, color: color),
        ),
      ),
    ),
  );
}

class _GridPainter extends CustomPainter {
  const _GridPainter(this.background, this.line);

  final Color background;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);
    final paint = Paint()
      ..color = line
      ..strokeWidth = 0.8;
    for (var x = 0.0; x < size.width; x += 14) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y < size.height; y += 14) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) =>
      old.background != background || old.line != line;
}

/// Small square picture of the gadget behind an id.
class ProductThumb extends StatelessWidget {
  const ProductThumb({super.key, required this.gadgetId, this.size = 60});

  final String gadgetId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final gadget = context.watch<CollectionCubit<Gadget>>().byId(gadgetId);
    return SizedBox.square(
      dimension: size,
      child: gadget == null
          ? const Icon(Icons.devices_other_rounded)
          : DeviceStage.of(gadget, padding: size * 0.08),
    );
  }
}
