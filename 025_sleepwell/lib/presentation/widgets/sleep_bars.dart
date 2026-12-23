import 'dart:math' as math;

import 'package:sleepwell/core/core.dart';

import '../../domain/night.dart';

/// When each night began and ended, as floating bars on a shared clock.
class SleepBars extends StatelessWidget {
  const SleepBars({super.key, required this.nights, this.height = 190});

  /// Oldest first.
  final List<Night> nights;
  final double height;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Semantics(
        label: 'Bed and wake times of ${nights.length} nights',
        child: CustomPaint(
          size: Size(double.infinity, height),
          painter: _BarsPainter(
            nights,
            bar: context.colors.primary,
            grid: context.colors.outlineVariant,
            text: context.text.labelSmall!.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
      const SizedBox(height: 6),
      Padding(
        padding: const EdgeInsets.only(left: _BarsPainter.gutter),
        child: Row(
          children: [
            for (final (i, n) in nights.indexed)
              Expanded(
                child: Text(
                  nights.length <= 7
                      ? Fmt.pattern('E', n.wakeTime)
                      : i % (nights.length ~/ 7) == 0
                      ? '${n.wakeTime.day}'
                      : '',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.visible,
                  style: context.text.labelSmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ),
    ],
  );
}

class _BarsPainter extends CustomPainter {
  const _BarsPainter(
    this.nights, {
    required this.bar,
    required this.grid,
    required this.text,
  });

  static const gutter = 38.0;

  final List<Night> nights;
  final Color bar;
  final Color grid;
  final TextStyle text;

  /// Minutes after noon of the evening before.
  static double _start(Night n) =>
      ((n.bedtime.hour * 60 + n.bedtime.minute - 720) % 1440).toDouble();

  @override
  void paint(Canvas canvas, Size size) {
    if (nights.isEmpty) return;
    final first = nights.map(_start).reduce(math.min);
    final last = nights
        .map((n) => _start(n) + n.duration.inMinutes)
        .reduce(math.max);
    // Whole even hours around all bars.
    final from = (first / 120).floor() * 120.0;
    final to = (last / 120).ceil() * 120.0;
    double y(double minute) => (minute - from) / (to - from) * size.height;
    for (var m = from; m <= to; m += 120) {
      canvas.drawLine(
        Offset(gutter, y(m)),
        Offset(size.width, y(m)),
        Paint()..color = grid,
      );
      final hour = ((m + 720) ~/ 60) % 24;
      final label = TextPainter(
        textDirection: TextDirection.ltr,
        text: TextSpan(text: '${'$hour'.padLeft(2, '0')}:00', style: text),
      )..layout();
      label
        ..paint(
          canvas,
          Offset(
            0,
            (y(m) - label.height / 2).clamp(0, size.height - label.height),
          ),
        )
        ..dispose();
    }
    final step = (size.width - gutter) / nights.length;
    final width = math.min(18.0, step * 0.56);
    for (final (i, n) in nights.indexed) {
      final start = _start(n);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            gutter + step * (i + 0.5) - width / 2,
            y(start),
            gutter + step * (i + 0.5) + width / 2,
            y(start + n.duration.inMinutes),
          ),
          Radius.circular(width / 2),
        ),
        Paint()..color = bar.withValues(alpha: 0.4 + n.quality * 0.12),
      );
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.nights != nights || old.bar != bar;
}
