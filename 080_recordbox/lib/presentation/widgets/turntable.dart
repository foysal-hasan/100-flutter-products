import 'dart:math' as math;

import 'package:recordbox/core/core.dart';

import 'cover_art.dart';
import 'vinyl.dart';

/// Wooden deck seen from above. The disc turns while [isPlaying] and the arm
/// follows [progress] across the side.
class Turntable extends StatefulWidget {
  const Turntable({
    super.key,
    required this.color,
    required this.progress,
    required this.isPlaying,
    required this.rpm,
  });

  /// Label colour, or null for an empty platter.
  final Color? color;
  final double progress;
  final bool isPlaying;
  final int rpm;

  @override
  State<Turntable> createState() => _TurntableState();
}

class _TurntableState extends State<Turntable>
    with SingleTickerProviderStateMixin {
  late final _spin = AnimationController(vsync: this, duration: _turn);

  Duration get _turn => Duration(milliseconds: 60000 ~/ widget.rpm);

  @override
  void initState() {
    super.initState();
    if (widget.isPlaying) _spin.repeat();
  }

  @override
  void didUpdateWidget(Turntable old) {
    super.didUpdateWidget(old);
    if (widget.isPlaying == old.isPlaying && widget.rpm == old.rpm) return;
    _spin.duration = _turn;
    widget.isPlaying ? _spin.repeat() : _spin.stop();
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1.24,
    child: LayoutBuilder(
      builder: (context, box) {
        final h = box.maxHeight;
        final color = widget.color;
        return CustomPaint(
          painter: const _DeckPainter(),
          foregroundPainter: _ArmPainter(
            progress: widget.progress,
            isDown: color != null && (widget.isPlaying || widget.progress > 0),
          ),
          child: Stack(
            children: [
              if (color != null)
                Positioned(
                  left: h * 0.09,
                  top: h * 0.09,
                  child: RotationTransition(
                    turns: _spin,
                    child: Disc(color: color, size: h * 0.82),
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );
}

class _DeckPainter extends CustomPainter {
  const _DeckPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final body = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(h * 0.05),
    );
    canvas
      ..save()
      ..clipRRect(body)
      ..drawRRect(
        body,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF8A5230), Color(0xFF5B3119)],
          ).createShader(Offset.zero & size),
      );
    final grain = Paint()
      ..color = const Color(0x22200E04)
      ..style = PaintingStyle.stroke
      ..strokeWidth = h * 0.006;
    for (var i = 0; i < 16; i++) {
      final y = h * i / 15;
      canvas.drawPath(
        Path()
          ..moveTo(0, y)
          ..cubicTo(
            size.width * .3,
            y + h * .03 * math.sin(i * 1.7),
            size.width * .7,
            y - h * .03 * math.cos(i * 1.3),
            size.width,
            y + h * .01,
          ),
        grain,
      );
    }
    canvas.restore();
    final centre = Offset(h * .5, h * .5);
    canvas
      ..drawCircle(centre, h * .445, Paint()..color = const Color(0xFF2A2422))
      ..drawCircle(centre, h * .43, Paint()..color = const Color(0xFFB9B3AA))
      ..drawCircle(centre, h * .415, Paint()..color = const Color(0xFF38302D))
      ..drawCircle(centre, h * .014, Paint()..color = const Color(0xFFD9D4CB));
    // Speed and pitch controls.
    final x = size.width - h * .15;
    canvas
      ..drawCircle(
        Offset(x, h * .84),
        h * .055,
        Paint()..color = const Color(0xFF2A2422),
      )
      ..drawCircle(
        Offset(x, h * .84),
        h * .04,
        Paint()..color = const Color(0xFFCFC9BF),
      )
      ..drawLine(
        Offset(x, h * .84),
        Offset(x, h * .805),
        Paint()
          ..color = const Color(0xFFC2410C)
          ..strokeWidth = h * .01,
      );
  }

  @override
  bool shouldRepaint(_DeckPainter old) => false;
}

class _ArmPainter extends CustomPainter {
  const _ArmPainter({required this.progress, required this.isDown});

  final double progress;
  final bool isDown;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final pivot = Offset(size.width - h * .15, h * .16);
    final length = h * .64;
    // Straight down is parked; the arm swings in from the run-in groove.
    final angle = isDown ? 0.36 + progress * 0.3 : 0.0;
    final metal = Paint()
      ..color = const Color(0xFFE4DFD6)
      ..strokeWidth = h * .017
      ..strokeCap = StrokeCap.round;
    canvas
      ..save()
      ..translate(pivot.dx + h * .012, pivot.dy + h * .018)
      ..rotate(angle)
      ..drawLine(
        Offset.zero,
        Offset(0, length),
        Paint()
          ..color = const Color(0x44000000)
          ..strokeWidth = h * .02,
      )
      ..restore()
      ..drawCircle(pivot, h * .07, Paint()..color = const Color(0xFF2A2422))
      ..drawCircle(pivot, h * .045, Paint()..color = const Color(0xFFCFC9BF))
      ..save()
      ..translate(pivot.dx, pivot.dy)
      ..rotate(angle)
      ..drawLine(Offset(0, -h * .1), Offset(0, length), metal)
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(0, -h * .1),
            width: h * .06,
            height: h * .055,
          ),
          Radius.circular(h * .01),
        ),
        Paint()..color = const Color(0xFF4A423E),
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-h * .022, length - h * .02, h * .044, h * .085),
          Radius.circular(h * .008),
        ),
        Paint()..color = CoverArt.paper,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_ArmPainter old) =>
      old.progress != progress || old.isDown != isDown;
}
