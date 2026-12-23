import 'package:petpals/core/core.dart';

import '../../domain/pet.dart';

/// Illustrated pet drawn from species and coat colour. Family pets wear a
/// collar.
class PetPortrait extends StatelessWidget {
  const PetPortrait({super.key, required this.pet, this.radius = 20});

  final Pet pet;
  final double radius;

  @override
  Widget build(BuildContext context) => PetFace(
    species: pet.species,
    color: pet.color,
    label: '${pet.name}, ${pet.breed}',
    seed: pet.name.codeUnits.fold(0, (a, b) => a + b),
    hasCollar: pet.owned,
    radius: radius,
  );
}

class PetFace extends StatelessWidget {
  const PetFace({
    super.key,
    required this.species,
    required this.color,
    required this.label,
    this.seed = 0,
    this.hasCollar = false,
    this.radius = 20,
  });

  final Species species;
  final Color color;
  final String label;

  /// Picks the markings.
  final int seed;
  final bool hasCollar;
  final double radius;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: CustomPaint(
        size: Size.infinite,
        painter: _PetPainter(species, color, seed, hasCollar),
      ),
    ),
  );
}

class _PetPainter extends CustomPainter {
  const _PetPainter(this.species, this.color, this.seed, this.hasCollar);

  final Species species;
  final Color color;
  final int seed;
  final bool hasCollar;

  static const _backdrops = [
    Color(0xFFFDE2B3), Color(0xFFCDE8E1), Color(0xFFFBD5C5), //
    Color(0xFFD9E3F7), Color(0xFFE9DDF5),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final backdrop = _backdrops[seed % _backdrops.length];
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = backdrop)
      ..drawCircle(
        Offset(size.width / 2, size.height * 0.62),
        size.shortestSide * 0.46,
        Paint()..color = Colors.white.withValues(alpha: 0.45),
      );
    final unit = size.shortestSide / 100;
    canvas
      ..translate(size.width / 2, size.height - 44 * unit)
      ..scale(unit);

    final coat = Paint()..color = color;
    final shade = Paint()..color = Color.lerp(color, Colors.black, 0.26)!;
    final light = Paint()..color = Color.lerp(color, Colors.white, 0.68)!;

    // Shoulders and chest.
    canvas
      ..drawOval(
        Rect.fromCenter(center: const Offset(0, 52), width: 66, height: 64),
        coat,
      )
      ..drawOval(
        Rect.fromCenter(center: const Offset(0, 52), width: 30, height: 48),
        light,
      );
    if (hasCollar) {
      canvas
        ..drawArc(
          Rect.fromCenter(center: const Offset(0, 14), width: 50, height: 34),
          0.35,
          2.44,
          false,
          Paint()
            ..color = const Color(0xFF0F766E)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5,
        )
        ..drawCircle(
          const Offset(0, 34),
          4.5,
          Paint()..color = const Color(0xFFF5B301),
        );
    }
    _ears(canvas, shade, light);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 62, height: 55),
      coat,
    );
    canvas
      ..save()
      ..clipPath(
        Path()..addOval(
          Rect.fromCenter(center: Offset.zero, width: 62, height: 55),
        ),
      );
    _markings(canvas, shade, light);
    canvas.restore();
    _face(canvas, light);
  }

  void _ears(Canvas canvas, Paint shade, Paint light) {
    for (final side in const [-1.0, 1.0]) {
      canvas
        ..save()
        ..scale(side, 1);
      switch (species) {
        case Species.dog:
          canvas.drawPath(
            Path()
              ..moveTo(18, -23)
              ..cubicTo(38, -30, 46, -4, 38, 15)
              ..cubicTo(33, 22, 25, 12, 25, 0)
              ..close(),
            shade,
          );
        case Species.cat:
          canvas
            ..drawPath(
              Path()
                ..moveTo(30, -6)
                ..quadraticBezierTo(32, -34, 27, -43)
                ..quadraticBezierTo(14, -36, 5, -24)
                ..close(),
              shade,
            )
            ..drawPath(
              Path()
                ..moveTo(25, -15)
                ..lineTo(25, -34)
                ..lineTo(13, -25)
                ..close(),
              light,
            );
        case Species.rabbit:
          canvas
            ..rotate(0.12)
            ..drawOval(
              Rect.fromCenter(
                center: const Offset(10, -42),
                width: 15,
                height: 46,
              ),
              shade,
            )
            ..drawOval(
              Rect.fromCenter(
                center: const Offset(10, -40),
                width: 7,
                height: 33,
              ),
              light,
            );
      }
      canvas.restore();
    }
  }

  void _markings(Canvas canvas, Paint shade, Paint light) {
    switch (seed % 4) {
      case 1:
        canvas.drawPath(
          Path()
            ..moveTo(-5, -30)
            ..lineTo(5, -30)
            ..quadraticBezierTo(4, -8, 11, 8)
            ..lineTo(-11, 8)
            ..quadraticBezierTo(-4, -8, -5, -30),
          light,
        );
      case 2:
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(16, -7), width: 25, height: 27),
          shade,
        );
      case 3:
        for (final x in const [-9.0, 0.0, 9.0]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset(x, -24), width: 3.4, height: 14),
              const Radius.circular(2),
            ),
            shade,
          );
        }
    }
  }

  void _face(Canvas canvas, Paint light) {
    final ink = Paint()..color = const Color(0xFF1C1917);
    final line = Paint()
      ..color = ink.color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.6;
    canvas
      ..drawOval(
        Rect.fromCenter(center: const Offset(0, 13), width: 31, height: 23),
        light,
      )
      ..drawOval(
        Rect.fromCenter(
          center: const Offset(0, 7),
          width: species == Species.dog ? 11 : 7,
          height: species == Species.dog ? 7.5 : 5,
        ),
        species == Species.dog
            ? ink
            : (Paint()..color = const Color(0xFFD9707A)),
      );
    for (final side in const [-1.0, 1.0]) {
      canvas
        ..drawCircle(
          Offset(14 * side, -5),
          6.2,
          Paint()..color = Colors.white.withValues(alpha: 0.85),
        )
        ..drawCircle(Offset(14 * side, -5), 4.9, ink)
        ..drawCircle(
          Offset(14 * side + 1.6, -6.7),
          1.6,
          Paint()..color = Colors.white,
        )
        ..drawArc(
          Rect.fromCenter(center: Offset(4 * side, 12), width: 8, height: 8),
          0,
          3.14,
          false,
          line,
        );
      if (species != Species.dog) {
        for (final tilt in const [-2.0, 2.0]) {
          canvas.drawLine(
            Offset(17 * side, 12 + tilt * 0.6),
            Offset(33 * side, 11 + tilt * 2),
            line..strokeWidth = 0.9,
          );
        }
        line.strokeWidth = 1.6;
      }
    }
  }

  @override
  bool shouldRepaint(_PetPainter old) =>
      old.species != species ||
      old.color != color ||
      old.seed != seed ||
      old.hasCollar != hasCollar;
}
