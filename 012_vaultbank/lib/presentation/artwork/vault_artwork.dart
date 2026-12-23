import 'dart:math' as math;

import 'package:vaultbank/core/core.dart';

const _navy = Color(0xFF14213D);
const _gold = Color(0xFFFCA311);

/// Vault door drawn with brass bolts and a dial.
class VaultDoor extends StatelessWidget {
  const VaultDoor({super.key, this.size = 240});

  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: const _DoorPainter());
}

class _DoorPainter extends CustomPainter {
  const _DoorPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    Offset polar(double angle, double radius) =>
        c + Offset(math.cos(angle), math.sin(angle)) * radius;
    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width;

    canvas
      ..drawCircle(c, r, Paint()..color = const Color(0xFF26375F))
      ..drawCircle(
        c,
        r * 0.86,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF3A4E7E), Color(0xFF1B2A4C)],
          ).createShader(Rect.fromCircle(center: c, radius: r)),
      );
    for (var i = 0; i < 12; i++) {
      canvas.drawCircle(
        polar(i * math.pi / 6, r * 0.93),
        r * 0.03,
        Paint()..color = _gold,
      );
    }
    for (var i = 0; i < 60; i++) {
      canvas.drawLine(
        polar(i * math.pi / 30, r * 0.66),
        polar(i * math.pi / 30, r * (i % 5 == 0 ? 0.58 : 0.62)),
        stroke(Colors.white.withValues(alpha: i % 5 == 0 ? 0.75 : 0.3), 2),
      );
    }
    for (var i = 0; i < 3; i++) {
      final angle = -math.pi / 2 + i * math.pi * 2 / 3;
      canvas
        ..drawLine(c, polar(angle, r * 0.46), stroke(_gold, r * 0.075))
        ..drawCircle(polar(angle, r * 0.46), r * 0.075, Paint()..color = _gold);
    }
    canvas
      ..drawCircle(c, r * 0.15, Paint()..color = _gold)
      ..drawCircle(c, r * 0.07, Paint()..color = _navy);
  }

  @override
  bool shouldRepaint(_DoorPainter old) => false;
}

/// Navy backdrop shared by onboarding and sign-in.
class VaultStage extends StatelessWidget {
  const VaultStage({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1F3160), Color(0xFF0D1629)],
        ),
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(padding: const EdgeInsets.all(20), child: child),
        ),
      ),
    ),
  );
}

/// Onboarding scene: a payment stopped by a protective check.
class PaymentCheckArtwork extends StatelessWidget {
  const PaymentCheckArtwork({super.key});

  @override
  Widget build(BuildContext context) => VaultStage(
    child: SizedBox(
      width: 280,
      child: Column(
        spacing: 12,
        children: [
          for (final (icon, title, body, tone) in const [
            (
              Icons.verified_user_outlined,
              'New payee',
              'Capped for 24 hours',
              _gold,
            ),
            (
              Icons.copy_all_rounded,
              'Same amount twice?',
              'You sent it 2 hours ago',
              Color(0xFF7FB2FF),
            ),
            (
              Icons.ac_unit_rounded,
              'Card frozen',
              'Every payment blocked',
              Color(0xFF8FE0C0),
            ),
          ])
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white12),
              ),
              child: Row(
                children: [
                  Icon(icon, color: tone, size: 26),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: context.text.titleSmall?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          body,
                          style: context.text.bodySmall?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}
