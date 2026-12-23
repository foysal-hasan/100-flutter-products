import 'dart:math' as math;

import 'package:podwave/core/core.dart';

/// Seekable waveform. [marks] are chapter starts from 0 to 1.
class Waveform extends StatelessWidget {
  const Waveform({
    super.key,
    required this.seed,
    required this.progress,
    required this.marks,
    required this.onSeek,
  });

  final int seed;
  final double progress;
  final List<double> marks;
  final ValueChanged<double> onSeek;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      void seek(Offset at) =>
          onSeek((at.dx / constraints.maxWidth).clamp(0.0, 1.0));
      return Semantics(
        slider: true,
        label: 'Position',
        value: Fmt.percent(progress),
        increasedValue: Fmt.percent((progress + .05).clamp(0, 1)),
        decreasedValue: Fmt.percent((progress - .05).clamp(0, 1)),
        onIncrease: () => onSeek((progress + .05).clamp(0, 1)),
        onDecrease: () => onSeek((progress - .05).clamp(0, 1)),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => seek(d.localPosition),
          onHorizontalDragUpdate: (d) => seek(d.localPosition),
          child: CustomPaint(
            size: Size(constraints.maxWidth, 64),
            painter: _WavePainter(
              seed: seed,
              progress: progress,
              marks: marks,
              active: context.colors.primary,
              idle: context.colors.onSurface.withValues(alpha: .22),
              mark: context.colors.tertiary,
            ),
          ),
        ),
      );
    },
  );
}

class _WavePainter extends CustomPainter {
  const _WavePainter({
    required this.seed,
    required this.progress,
    required this.marks,
    required this.active,
    required this.idle,
    required this.mark,
  });

  final int seed;
  final double progress;
  final List<double> marks;
  final Color active;
  final Color idle;
  final Color mark;

  static const _bars = 56;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(seed);
    final step = size.width / _bars;
    for (var i = 0; i < _bars; i++) {
      final swell = .55 + .45 * math.sin(i / 5 + seed % 7);
      final height =
          size.height * .82 * (.16 + random.nextDouble() * .84 * swell);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(step * (i + .5), size.height * .46),
            width: step * .55,
            height: height,
          ),
          const Radius.circular(4),
        ),
        Paint()..color = i / _bars < progress ? active : idle,
      );
    }
    for (final m in marks.where((m) => m > 0)) {
      canvas.drawCircle(
        Offset(size.width * m, size.height - 3),
        2.6,
        Paint()..color = mark,
      );
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) =>
      old.progress != progress || old.active != active || old.seed != seed;
}
