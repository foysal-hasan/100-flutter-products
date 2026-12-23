import 'package:radiogarden/core/core.dart';

import '../../domain/fm_band.dart';
import '../../domain/station.dart';

/// Horizontal analogue scale that scrolls under a fixed needle.
class Dial extends StatefulWidget {
  const Dial({
    super.key,
    required this.frequency,
    required this.stations,
    required this.onChanged,
  });

  final double frequency;
  final List<Station> stations;
  final ValueChanged<double> onChanged;

  static const pixelsPerMhz = 74.0;

  @override
  State<Dial> createState() => _DialState();
}

class _DialState extends State<Dial> {
  double _raw = 0;

  @override
  Widget build(BuildContext context) => Semantics(
    slider: true,
    label: 'Tuner dial',
    value: '${widget.frequency} megahertz',
    increasedValue: '${FmBand.clamp(widget.frequency + 0.1)}',
    decreasedValue: '${FmBand.clamp(widget.frequency - 0.1)}',
    onIncrease: () => widget.onChanged(widget.frequency + 0.1),
    onDecrease: () => widget.onChanged(widget.frequency - 0.1),
    child: GestureDetector(
      onHorizontalDragStart: (_) => _raw = widget.frequency,
      onHorizontalDragUpdate: (d) {
        _raw = (_raw - d.delta.dx / Dial.pixelsPerMhz).clamp(
          FmBand.min,
          FmBand.max,
        );
        widget.onChanged(_raw);
      },
      child: Container(
        height: 132,
        foregroundDecoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              context.colors.surface,
              context.colors.surface.withValues(alpha: 0),
              context.colors.surface.withValues(alpha: 0),
              context.colors.surface,
            ],
            stops: const [0, 0.2, 0.8, 1],
          ),
        ),
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: widget.frequency),
          duration: const Duration(milliseconds: 180),
          builder: (context, value, _) => CustomPaint(
            size: Size.infinite,
            painter: _DialPainter(
              frequency: value,
              stations: widget.stations,
              ink: context.colors.onSurface,
              needle: context.colors.tertiary,
              number: context.text.titleSmall!,
              label: context.text.labelSmall!,
            ),
          ),
        ),
      ),
    ),
  );
}

class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.frequency,
    required this.stations,
    required this.ink,
    required this.needle,
    required this.number,
    required this.label,
  });

  final double frequency;
  final List<Station> stations;
  final Color ink;
  final Color needle;
  final TextStyle number;
  final TextStyle label;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    double x(double f) => size.width / 2 + (f - frequency) * Dial.pixelsPerMhz;
    for (var tick = 875; tick <= 1080; tick++) {
      final dx = x(tick / 10);
      if (dx < -30 || dx > size.width + 30) continue;
      final isMajor = tick % 10 == 0;
      canvas.drawLine(
        Offset(dx, 26),
        Offset(dx, isMajor ? 62 : (tick % 5 == 0 ? 52 : 42)),
        Paint()
          ..color = ink.withValues(alpha: isMajor ? 0.9 : 0.35)
          ..strokeWidth = isMajor ? 2 : 1.2,
      );
      if (isMajor) {
        _text(canvas, '${tick ~/ 10}', number.copyWith(color: ink), dx, 68);
      }
    }
    for (final s in stations) {
      final dx = x(s.frequency);
      if (dx < -60 || dx > size.width + 60) continue;
      final isTuned = (s.frequency - frequency).abs() < 0.05;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(dx, 100),
            width: isTuned ? 30 : 16,
            height: 6,
          ),
          const Radius.circular(3),
        ),
        Paint()..color = isTuned ? needle : ink.withValues(alpha: 0.55),
      );
      _text(
        canvas,
        s.city,
        label.copyWith(
          color: isTuned ? needle : ink.withValues(alpha: 0.7),
          fontWeight: isTuned ? FontWeight.w700 : null,
        ),
        dx,
        108,
        maxWidth: 62,
      );
    }
    final centre = size.width / 2;
    final paint = Paint()
      ..color = needle
      ..strokeWidth = 3;
    canvas
      ..drawLine(Offset(centre, 8), Offset(centre, 94), paint)
      ..drawPath(
        Path()
          ..moveTo(centre - 9, 0)
          ..lineTo(centre + 9, 0)
          ..lineTo(centre, 15)
          ..close(),
        paint,
      );
  }

  void _text(
    Canvas canvas,
    String value,
    TextStyle style,
    double x,
    double y, {
    double maxWidth = 80,
  }) {
    final text = TextPainter(
      text: TextSpan(text: value, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '.',
    )..layout(maxWidth: maxWidth);
    text
      ..paint(canvas, Offset(x - text.width / 2, y))
      ..dispose();
  }

  @override
  bool shouldRepaint(_DialPainter old) => true;
}
