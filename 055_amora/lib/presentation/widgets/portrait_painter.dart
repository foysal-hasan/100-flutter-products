import 'dart:math' as math;

import 'package:amora/core/core.dart';

import '../../domain/profile.dart';
import 'portrait_style.dart';

/// Draws the person in front of the backdrop.
class PortraitPainter extends CustomPainter {
  const PortraitPainter(this.portrait, this.shot);

  final Portrait portrait;
  final int shot;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    paintBackdrop(canvas, size, portrait.backdrop, shot);
    final tall = size.height > size.width * 1.15;
    final r = math.min(size.width * 0.21, size.height * 0.2);
    final head = Offset(
      size.width * (shot == 1 ? 0.42 : 0.5),
      size.height * (tall ? 0.40 : 0.44),
    );
    _figure(canvas, size, head, r);
  }

  void _figure(Canvas canvas, Size size, Offset head, double r) {
    final skin = PortraitStyle.skins[portrait.skin % 5];
    final hair = Paint()..color = PortraitStyle.hairs[portrait.hair % 6];
    final top = PortraitStyle.tops[(portrait.top + shot * 2) % 6];
    final shade = Color.lerp(skin, const Color(0xFF5A2A20), 0.22)!;
    Rect face([double grow = 0]) => Rect.fromCenter(
      center: head,
      width: r * (1.72 + grow),
      height: r * (2.12 + grow),
    );

    // Hair that falls behind the shoulders.
    switch (portrait.style % PortraitStyle.styleCount) {
      case 1:
        canvas.drawCircle(head.translate(0, -r * 1.36), r * 0.48, hair);
      case 2:
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTRB(
              head.dx - r * 1.16,
              head.dy - r * 1.18,
              head.dx + r * 1.16,
              head.dy + r * 1.85,
            ),
            topLeft: Radius.circular(r * 1.1),
            topRight: Radius.circular(r * 1.1),
            bottomLeft: Radius.circular(r * 0.5),
            bottomRight: Radius.circular(r * 0.5),
          ),
          hair,
        );
      case 3:
        for (var i = 0; i < 13; i++) {
          final angle = math.pi * (0.86 + i * 0.107);
          canvas.drawCircle(
            head +
                Offset(math.cos(angle) * r * 0.98, math.sin(angle) * r * 1.02),
            r * 0.46,
            hair,
          );
        }
    }

    // Shoulders, neck and head.
    final shoulder = head.dy + r * 1.62;
    canvas
      ..drawPath(
        Path()
          ..moveTo(head.dx - r * 2.05, size.height + 2)
          ..lineTo(head.dx - r * 2.05, shoulder + r * 1.05)
          ..quadraticBezierTo(
            head.dx - r * 1.95,
            shoulder + r * 0.18,
            head.dx - r * 0.55,
            shoulder,
          )
          ..lineTo(head.dx + r * 0.55, shoulder)
          ..quadraticBezierTo(
            head.dx + r * 1.95,
            shoulder + r * 0.18,
            head.dx + r * 2.05,
            shoulder + r * 1.05,
          )
          ..lineTo(head.dx + r * 2.05, size.height + 2)
          ..close(),
        Paint()..color = top,
      )
      ..drawPath(_folds(head, r, shoulder), _line(top, r))
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            head.dx - r * 0.36,
            head.dy + r * 0.6,
            head.dx + r * 0.36,
            head.dy + r * 1.92,
          ),
          Radius.circular(r * 0.36),
        ),
        Paint()..color = shade,
      )
      ..drawArc(
        Rect.fromCenter(
          center: Offset(head.dx, shoulder - r * 0.04),
          width: r * 1.12,
          height: r * 0.86,
        ),
        0,
        math.pi,
        false,
        _line(top, r)..strokeWidth = r * 0.13,
      )
      ..drawCircle(
        head.translate(-r * 0.88, r * 0.12),
        r * 0.17,
        Paint()..color = shade,
      )
      ..drawCircle(
        head.translate(r * 0.88, r * 0.12),
        r * 0.17,
        Paint()..color = shade,
      )
      ..drawOval(face(), Paint()..color = skin);

    _features(canvas, head, r, shade);

    // Fringe and beard follow the outline of the face.
    canvas
      ..save()
      ..clipPath(Path()..addOval(face(0.12)));
    if (portrait.style % PortraitStyle.styleCount == 4) {
      canvas.drawPath(
        Path()
          ..addOval(face(0.2))
          ..addOval(
            Rect.fromCenter(
              center: head.translate(0, -r * 0.18),
              width: r * 1.56,
              height: r * 1.75,
            ),
          )
          ..fillType = PathFillType.evenOdd,
        hair,
      );
    }
    canvas
      ..drawPath(
        Path()
          ..moveTo(head.dx - r * 1.1, head.dy - r * 0.12)
          ..quadraticBezierTo(
            head.dx - r * 0.72,
            head.dy - r * 0.86,
            head.dx + r * 0.1,
            head.dy - r * 0.72,
          )
          ..quadraticBezierTo(
            head.dx + r * 0.72,
            head.dy - r * 0.68,
            head.dx + r * 1.1,
            head.dy - r * 0.05,
          )
          ..lineTo(head.dx + r * 1.2, head.dy - r * 1.4)
          ..lineTo(head.dx - r * 1.2, head.dy - r * 1.4)
          ..close(),
        hair,
      )
      ..restore();
  }

  Paint _line(Color top, double r) => Paint()
    ..color = Color.lerp(top, const Color(0xFF2B1020), 0.24)!
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = r * 0.05;

  /// Sleeve seams, and a button row on every other top.
  Path _folds(Offset head, double r, double shoulder) {
    final path = Path();
    for (final side in const [-1.0, 1.0]) {
      path
        ..moveTo(head.dx + side * r * 1.42, shoulder + r * 1.05)
        ..quadraticBezierTo(
          head.dx + side * r * 1.34,
          shoulder + r * 1.7,
          head.dx + side * r * 1.4,
          shoulder + r * 3,
        );
    }
    if (portrait.top.isOdd) {
      for (var i = 0; i < 4; i++) {
        path.addOval(
          Rect.fromCircle(
            center: Offset(head.dx, shoulder + r * (0.78 + i * 0.5)),
            radius: r * 0.035,
          ),
        );
      }
    }
    return path;
  }

  void _features(Canvas canvas, Offset head, double r, Color shade) {
    final line = Paint()
      ..color = const Color(0xFF3B211C)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = r * 0.055;
    for (final side in const [-1.0, 1.0]) {
      canvas
        ..drawArc(
          Rect.fromCenter(
            center: head.translate(side * r * 0.36, r * 0.02),
            width: r * 0.26,
            height: r * 0.2,
          ),
          math.pi * 1.08,
          math.pi * 0.84,
          false,
          line,
        )
        ..drawCircle(
          head.translate(side * r * 0.5, r * 0.34),
          r * 0.15,
          Paint()..color = const Color(0xFFF0566B).withValues(alpha: 0.22),
        );
    }
    canvas
      ..drawArc(
        Rect.fromCenter(
          center: head.translate(0, r * 0.2),
          width: r * 0.16,
          height: r * 0.16,
        ),
        0.2,
        math.pi * 0.7,
        false,
        Paint()
          ..color = shade
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = r * 0.055,
      )
      ..drawArc(
        Rect.fromCenter(
          center: head.translate(0, r * 0.44),
          width: r * 0.52,
          height: r * 0.34,
        ),
        math.pi * 0.14,
        math.pi * 0.72,
        false,
        line,
      );
  }

  @override
  bool shouldRepaint(PortraitPainter old) =>
      old.portrait != portrait || old.shot != shot;
}
