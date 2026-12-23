import 'dart:math';

import 'package:kidscount/core/core.dart';

import '../../domain/player.dart';

enum Mood { happy, cheer, thinking }

/// Painted animal friend.
class Buddy extends StatelessWidget {
  const Buddy(
    this.animal, {
    super.key,
    required this.size,
    this.mood = Mood.happy,
  });

  final Animal animal;
  final double size;
  final Mood mood;

  @override
  Widget build(BuildContext context) => Semantics(
    label: animal.label,
    child: CustomPaint(
      size: Size.square(size),
      painter: _BuddyPainter(animal, mood),
    ),
  );
}

enum _Ears { round, pointed, long, eyes, mane }

typedef _Look = ({Color fur, Color light, Color inner, _Ears ears});

const _looks = <Animal, _Look>{
  Animal.fox: (
    fur: Color(0xFFF97316),
    light: Color(0xFFFFF7ED),
    inner: Color(0xFF7C2D12),
    ears: _Ears.pointed,
  ),
  Animal.bear: (
    fur: Color(0xFFA16207),
    light: Color(0xFFFDE9C8),
    inner: Color(0xFFFDE9C8),
    ears: _Ears.round,
  ),
  Animal.cat: (
    fur: Color(0xFF94A3B8),
    light: Color(0xFFF8FAFC),
    inner: Color(0xFFFBCFE8),
    ears: _Ears.pointed,
  ),
  Animal.rabbit: (
    fur: Color(0xFFE9D5FF),
    light: Color(0xFFFFFFFF),
    inner: Color(0xFFF9A8D4),
    ears: _Ears.long,
  ),
  Animal.frog: (
    fur: Color(0xFF4ADE80),
    light: Color(0xFFDCFCE7),
    inner: Color(0xFFFFFFFF),
    ears: _Ears.eyes,
  ),
  Animal.panda: (
    fur: Color(0xFFFFFFFF),
    light: Color(0xFFFFFFFF),
    inner: Color(0xFF1F2937),
    ears: _Ears.round,
  ),
  Animal.lion: (
    fur: Color(0xFFFBBF24),
    light: Color(0xFFFFFBEB),
    inner: Color(0xFFB45309),
    ears: _Ears.mane,
  ),
  Animal.mouse: (
    fur: Color(0xFFCBD5E1),
    light: Color(0xFFFFFFFF),
    inner: Color(0xFFFBCFE8),
    ears: _Ears.round,
  ),
};

class _BuddyPainter extends CustomPainter {
  const _BuddyPainter(this.animal, this.mood);

  final Animal animal;
  final Mood mood;

  static const _ink = Color(0xFF1F2937);

  @override
  void paint(Canvas canvas, Size size) {
    final look = _looks[animal]!;
    final u = size.width / 100;
    Offset p(double x, double y) => Offset(x * u, y * u);
    Paint fill(Color c) => Paint()..color = c;
    void oval(double x, double y, double w, double h, Color c) =>
        canvas.drawOval(
          Rect.fromCenter(center: p(x, y), width: w * u, height: h * u),
          fill(c),
        );
    final isPanda = animal == Animal.panda;
    final earColor = isPanda ? look.inner : look.fur;

    switch (look.ears) {
      case _Ears.round:
        final wide = animal == Animal.mouse ? 36.0 : 26.0;
        for (final x in [22.0, 78.0]) {
          oval(x, 26, wide, wide, earColor);
          if (!isPanda) oval(x, 27, wide * 0.6, wide * 0.6, look.inner);
        }
      case _Ears.pointed:
        for (final side in [-1, 1]) {
          Path ear(double scale) => Path()
            ..moveTo(p(50 + side * 38, 0).dx, p(0, 50 - 26 * scale).dy)
            ..lineTo(p(50 + side * 36.0, 0).dx, p(0, 8 + 14 * (1 - scale)).dy)
            ..lineTo(p(50 + side * 12.0, 0).dx, p(0, 28).dy)
            ..close();
          canvas
            ..drawPath(
              ear(1),
              fill(earColor)
                ..strokeWidth = 5 * u
                ..strokeJoin = StrokeJoin.round,
            )
            ..drawPath(ear(0.4), fill(look.inner));
        }
      case _Ears.long:
        for (final x in [34.0, 66.0]) {
          oval(x, 22, 17, 44, earColor);
          oval(x, 24, 8, 30, look.inner);
        }
      case _Ears.eyes:
        for (final x in [30.0, 70.0]) {
          oval(x, 28, 28, 28, look.fur);
        }
      case _Ears.mane:
        for (var i = 0; i < 12; i++) {
          final a = i / 12 * 2 * pi;
          oval(50 + cos(a) * 36, 55 + sin(a) * 34, 26, 26, look.inner);
        }
        for (final x in [27.0, 73.0]) {
          oval(x, 28, 18, 18, look.fur);
        }
    }

    final head = Rect.fromCenter(
      center: p(50, 56),
      width: 78 * u,
      height: 68 * u,
    );
    canvas.drawOval(head, fill(look.fur));
    if (isPanda) {
      canvas.drawOval(
        head,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5 * u
          ..color = const Color(0xFFE2E8F0),
      );
    }
    if (animal == Animal.fox || animal == Animal.cat) {
      canvas
        ..save()
        ..clipPath(Path()..addOval(head));
      for (final x in [26.0, 74.0]) {
        oval(x, 80, 42, 40, look.light);
      }
      canvas.restore();
    } else if (animal != Animal.frog) {
      oval(50, 69, 36, 26, look.light);
    }

    final eyeY = look.ears == _Ears.eyes ? 29.0 : 52.0;
    final eyeX = look.ears == _Ears.eyes ? 20.0 : 17.0;
    for (final side in [-1, 1]) {
      final x = 50 + side * eyeX;
      if (isPanda) oval(x, eyeY + 1, 20, 22, look.inner);
      if (look.ears == _Ears.eyes) oval(x, eyeY, 19, 19, Colors.white);
      if (mood == Mood.cheer) {
        canvas.drawArc(
          Rect.fromCenter(
            center: p(x, eyeY + 2),
            width: 12 * u,
            height: 11 * u,
          ),
          pi,
          pi,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.2 * u
            ..strokeCap = StrokeCap.round
            ..color = isPanda ? Colors.white : _ink,
        );
      } else {
        final up = mood == Mood.thinking ? -2.0 : 0.0;
        oval(x, eyeY + up, 9.5, 11, isPanda ? Colors.white : _ink);
        if (isPanda) oval(x, eyeY + up, 6, 7, _ink);
        oval(x + 1.6, eyeY - 2 + up, 3.4, 3.4, Colors.white);
      }
    }
    for (final x in [21.0, 79.0]) {
      oval(x, 65, 11, 7, const Color(0xFFFB7185).withValues(alpha: 0.45));
    }

    if (animal != Animal.frog) {
      oval(50, 63, 10, 7.5, animal == Animal.rabbit ? look.inner : _ink);
    }
    final mouth = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6 * u
      ..strokeCap = StrokeCap.round;
    switch (mood) {
      case Mood.cheer:
        canvas
          ..drawArc(
            Rect.fromCenter(center: p(50, 71), width: 20 * u, height: 19 * u),
            0,
            pi,
            true,
            fill(const Color(0xFF9F1239)),
          )
          ..drawOval(
            Rect.fromCenter(center: p(50, 77.5), width: 10 * u, height: 5 * u),
            fill(const Color(0xFFFB7185)),
          );
      case Mood.happy:
        canvas.drawArc(
          Rect.fromCenter(center: p(50, 69), width: 18 * u, height: 13 * u),
          0.25,
          pi - 0.5,
          false,
          mouth,
        );
      case Mood.thinking:
        canvas.drawLine(p(45, 75), p(56, 73), mouth);
    }
  }

  @override
  bool shouldRepaint(_BuddyPainter old) =>
      old.animal != animal || old.mood != mood;
}
