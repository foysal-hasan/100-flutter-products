import 'package:amora/core/core.dart';

/// Palettes and shapes a portrait can choose from.
abstract final class PortraitStyle {
  static const skins = [
    Color(0xFFF6D3BE),
    Color(0xFFE8B48F),
    Color(0xFFC98B62),
    Color(0xFF8D5A3B),
    Color(0xFF5E3A28),
  ];
  static const hairs = [
    Color(0xFF2B1D1A),
    Color(0xFF6B3F2A),
    Color(0xFFA8592F),
    Color(0xFFE0B066),
    Color(0xFFB8A1D9),
    Color(0xFFB9B4B0),
  ];
  static const tops = [
    Color(0xFFF43F5E),
    Color(0xFF1F3A5F),
    Color(0xFFF2B84B),
    Color(0xFF2F7D6B),
    Color(0xFF7C3AED),
    Color(0xFFEFE6DC),
  ];
  static const backdrops = [
    (Color(0xFFFFD9CF), Color(0xFFFF9E8A)),
    (Color(0xFFD8D2F5), Color(0xFF9D8BE0)),
    (Color(0xFFCFE6DC), Color(0xFF7FBBA3)),
    (Color(0xFFFCE4B8), Color(0xFFF3B65C)),
    (Color(0xFFCFE0F2), Color(0xFF82ACD6)),
  ];

  /// Short, bun, long, curly, beard.
  static const styleCount = 5;
}

/// Sun, window, leaves or hills behind the person.
void paintBackdrop(Canvas canvas, Size size, int backdrop, int shot) {
  final (light, deep) = PortraitStyle.backdrops[(backdrop + shot * 2) % 5];
  final soft = Paint()..color = deep.withValues(alpha: 0.55);
  canvas.drawColor(light, BlendMode.src);
  switch ((backdrop + shot) % 4) {
    case 0:
      canvas.drawCircle(
        Offset(size.width * 0.5, size.height * 0.44),
        size.width * 0.42,
        soft,
      );
    case 1:
      for (var i = 0; i < 4; i++) {
        final column = i.isEven ? 0.08 : 0.54;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              size.width * column,
              size.height * (0.06 + (i ~/ 2) * 0.32),
              size.width * 0.38,
              size.height * 0.28,
            ),
            Radius.circular(size.width * 0.04),
          ),
          soft,
        );
      }
    case 2:
      for (var i = 0; i < 9; i++) {
        final x = size.width * (i % 3) / 2;
        final y = size.height * (0.04 + (i ~/ 3) * 0.26);
        canvas
          ..save()
          ..translate(x, y)
          ..rotate(0.6 + i * 0.9)
          ..drawOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: size.width * 0.13,
              height: size.width * 0.34,
            ),
            soft,
          )
          ..restore();
      }
    case _:
      for (var i = 0; i < 3; i++) {
        final y = size.height * (0.30 + i * 0.2);
        canvas.drawPath(
          Path()
            ..moveTo(0, size.height)
            ..lineTo(0, y)
            ..quadraticBezierTo(
              size.width * (i.isEven ? 0.3 : 0.7),
              y - size.height * 0.16,
              size.width,
              y + size.height * 0.04,
            )
            ..lineTo(size.width, size.height)
            ..close(),
          Paint()..color = deep.withValues(alpha: 0.28),
        );
      }
  }
}
