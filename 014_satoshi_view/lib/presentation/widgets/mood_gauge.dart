import 'dart:math' as math;

import 'package:satoshi_view/core/core.dart';

import '../../domain/coin.dart';
import 'common.dart';

/// Half-circle gauge from fear to greed.
class MoodCard extends StatelessWidget {
  const MoodCard({super.key, required this.mood});

  final int mood;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Row(
      children: [
        Semantics(
          label: 'Market mood $mood of 100, ${moodLabel(mood)}',
          child: SizedBox(
            width: 120,
            height: 68,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: mood / 100),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (_, t, _) => CustomPaint(
                painter: _GaugePainter(t, context.colors.onSurface),
              ),
            ),
          ),
        ),
        const SizedBox(width: Gap.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Muted('Market mood'),
              Text(moodLabel(mood), style: context.text.titleLarge),
              Muted(
                '$mood of 100, from rising coins and momentum',
                maxLines: 2,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _GaugePainter extends CustomPainter {
  const _GaugePainter(this.value, this.ink);

  final double value;
  final Color ink;

  static const _colors = [
    Color(0xFFCB3A31),
    Color(0xFFE8833A),
    Color(0xFFE9B949),
    Color(0xFF8DBB5A),
    Color(0xFF1C9A63),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    const width = 11.0;
    final radius = size.width / 2 - width / 2;
    final centre = Offset(size.width / 2, size.height - 6);
    final rect = Rect.fromCircle(center: centre, radius: radius);
    const gap = 0.05;
    final sweep = math.pi / _colors.length;
    for (final (i, color) in _colors.indexed) {
      canvas.drawArc(
        rect,
        math.pi + i * sweep + gap / 2,
        sweep - gap,
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = width,
      );
    }
    final angle = math.pi * (1 + value);
    canvas
      ..drawLine(
        centre,
        centre + Offset(math.cos(angle), math.sin(angle)) * (radius - 14),
        Paint()
          ..color = ink
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 3.5,
      )
      ..drawCircle(centre, 5.5, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.value != value || old.ink != ink;
}
