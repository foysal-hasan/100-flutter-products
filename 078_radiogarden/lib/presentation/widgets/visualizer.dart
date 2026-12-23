import 'dart:math' as math;

import 'package:radiogarden/core/core.dart';

/// Simulated spectrum; flat when paused, jagged between stations.
class Visualizer extends StatefulWidget {
  const Visualizer({
    super.key,
    required this.active,
    required this.noise,
    required this.color,
  });

  final bool active;
  final bool noise;
  final Color color;

  @override
  State<Visualizer> createState() => _VisualizerState();
}

class _VisualizerState extends State<Visualizer>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  @override
  void initState() {
    super.initState();
    if (widget.active) _controller.repeat();
  }

  @override
  void didUpdateWidget(Visualizer old) {
    super.didUpdateWidget(old);
    if (widget.active == old.active) return;
    widget.active ? _controller.repeat() : _controller.stop();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 64,
    width: double.infinity,
    child: CustomPaint(
      painter: _BarsPainter(
        _controller,
        widget.active,
        widget.noise,
        widget.color,
      ),
    ),
  );
}

class _BarsPainter extends CustomPainter {
  _BarsPainter(this.time, this.active, this.noise, this.color)
    : super(repaint: time);

  final Animation<double> time;
  final bool active;
  final bool noise;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const count = 36;
    final step = size.width / count;
    final t = time.value * math.pi * 2;
    final random = math.Random((time.value * 90).floor());
    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeWidth = step * 0.5;
    for (var i = 0; i < count; i++) {
      final wave = noise
          ? random.nextDouble() * 0.5
          : (math.sin(t * 6 + i * 0.7) * math.sin(t * 4 + i * 0.31)).abs();
      final h = active ? (0.08 + wave * 0.8) * size.height : 3.0;
      final x = step * (i + 0.5);
      canvas.drawLine(
        Offset(x, (size.height - h) / 2),
        Offset(x, (size.height + h) / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.active != active || old.noise != noise || old.color != color;
}
