import 'dart:math' as math;

import 'package:chatterbox/core/core.dart';

/// Number of pictures in the built-in demo library.
const libraryPhotos = 9;

/// Painted landscape standing in for a camera photo.
class PhotoArt extends StatelessWidget {
  const PhotoArt(this.seed, {super.key, this.label = 'Photo'});

  final int seed;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: label,
    child: CustomPaint(painter: _PhotoPainter(seed), size: Size.infinite),
  );
}

class _PhotoPainter extends CustomPainter {
  const _PhotoPainter(this.seed);

  final int seed;

  static const _palettes = [
    (Color(0xFFFFD6A5), Color(0xFFF28482), Color(0xFF6D3B5E)),
    (Color(0xFFBDE0FE), Color(0xFF6CA6C1), Color(0xFF1D4E5F)),
    (Color(0xFFFDE2E4), Color(0xFFCDB4DB), Color(0xFF5E548E)),
    (Color(0xFFFFF1C9), Color(0xFFA7C957), Color(0xFF386641)),
    (Color(0xFFE8E4DC), Color(0xFFC2A98B), Color(0xFF5B4636)),
    (Color(0xFF243B55), Color(0xFF3F6C8F), Color(0xFF0B1622)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final (sky, mid, deep) = _palettes[seed % _palettes.length];
    final random = math.Random(seed * 31 + 5);
    final rect = Offset.zero & size;
    canvas
      ..clipRect(rect)
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [sky, Color.lerp(sky, mid, 0.7)!],
          ).createShader(rect),
      )
      ..drawCircle(
        Offset(
          size.width * (0.2 + random.nextDouble() * 0.6),
          size.height * (0.22 + random.nextDouble() * 0.16),
        ),
        size.shortestSide * 0.11,
        Paint()..color = Colors.white.withValues(alpha: 0.85),
      );
    for (var layer = 0; layer < 4; layer++) {
      final base = size.height * (0.46 + layer * 0.13);
      final height = size.height * (0.13 - layer * 0.018);
      final phase = random.nextDouble() * math.pi * 2;
      final path = Path()..moveTo(0, size.height);
      for (var step = 0; step <= 40; step++) {
        final t = step / 40;
        path.lineTo(
          t * size.width,
          base -
              math.sin(t * math.pi * (1.4 + layer * 0.5) + phase) * height -
              math.sin(t * math.pi * 5 + phase) * height * 0.22,
        );
      }
      canvas.drawPath(
        path
          ..lineTo(size.width, size.height)
          ..close(),
        Paint()..color = Color.lerp(mid, deep, layer / 3)!,
      );
    }
  }

  @override
  bool shouldRepaint(_PhotoPainter old) => old.seed != seed;
}

/// Stylised street map with a pin, drawn from [seed].
class MapArt extends StatelessWidget {
  const MapArt(this.seed, {super.key});

  final int seed;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _MapPainter(
      seed,
      dark: Theme.of(context).brightness == Brightness.dark,
    ),
    child: const Center(
      child: Icon(Icons.location_on, size: 34, color: Color(0xFFE5484D)),
    ),
  );
}

class _MapPainter extends CustomPainter {
  const _MapPainter(this.seed, {required this.dark});

  final int seed;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(seed);
    final road = Paint()
      ..color = dark ? const Color(0xFF3B4450) : Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7;
    canvas
      ..clipRect(Offset.zero & size)
      ..drawColor(
        dark ? const Color(0xFF252C35) : const Color(0xFFE6EBE4),
        BlendMode.src,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            size.width * (0.05 + random.nextDouble() * 0.5),
            size.height * 0.1,
            size.width * 0.34,
            size.height * 0.42,
          ),
          const Radius.circular(10),
        ),
        Paint()
          ..color = dark ? const Color(0xFF2F4A3B) : const Color(0xFFC7E3C1),
      );
    for (var i = 0; i < 4; i++) {
      final y = size.height * (0.1 + i * 0.28);
      final x = size.width * (0.08 + i * 0.27);
      canvas
        ..drawLine(
          Offset(0, y),
          Offset(size.width, y + (random.nextDouble() - 0.5) * 40),
          road,
        )
        ..drawLine(
          Offset(x, 0),
          Offset(x + (random.nextDouble() - 0.5) * 50, size.height),
          road,
        );
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) => old.seed != seed || old.dark != dark;
}
