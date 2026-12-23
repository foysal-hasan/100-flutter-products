import 'dart:async';
import 'dart:math';

import 'package:kidscount/core/core.dart';

import '../../domain/level.dart';
import '../../domain/tracing.dart';
import '../family_context.dart';
import 'buddy.dart';
import 'game_frame.dart';

/// Writing numerals with a finger, stroke by stroke.
class TracingBoard extends StatefulWidget {
  const TracingBoard({
    super.key,
    required this.level,
    required this.onFinished,
  });

  final Level level;
  final void Function(int correct, int total, List<String> mistakes) onFinished;

  @override
  State<TracingBoard> createState() => _TracingBoardState();
}

class _TracingBoardState extends State<TracingBoard> {
  late final List<int> _numerals = [
    for (var n = widget.level.variant; n <= widget.level.max; n++) n,
    if (widget.level.max == 9) 0,
  ];
  late NumeralTracer _tracer = NumeralTracer(_numerals.first);
  final _mistakes = <String>[];
  int _done = 0;
  Offset? _last;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _move(Offset position, Size size) {
    if (_tracer.isDone) return;
    final to = Offset(position.dx / size.width, position.dy / size.height);
    final from = _last ?? to;
    // Fast fingers skip pixels, so the way between two events is filled in.
    final steps = max(1, ((to - from).distance / 0.03).ceil());
    final stroke = _tracer.stroke;
    for (var i = 1; i <= steps; i++) {
      final p = Offset.lerp(from, to, i / steps)!;
      _tracer.touch(p.dx, p.dy);
      if (_tracer.stroke != stroke) break;
    }
    _last = to;
    if (_tracer.stroke != stroke) context.buzz(strong: _tracer.isDone);
    setState(() {});
    if (_tracer.isDone) {
      if (!_tracer.isNeat) _mistakes.add('Write ${_tracer.numeral}');
      _done++;
      _timer = Timer(const Duration(milliseconds: 1000), _next);
    }
  }

  void _next() {
    if (_done == _numerals.length) {
      widget.onFinished(
        _numerals.length - _mistakes.length,
        _numerals.length,
        _mistakes,
      );
    } else {
      setState(() {
        _last = null;
        _tracer = NumeralTracer(_numerals[_done]);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = skillColor(widget.level.skill);
    return GameFrame(
      color: color,
      prompt: 'Write the ${_tracer.numeral}',
      steps: _numerals.length,
      done: _done,
      mood: _tracer.isDone ? Mood.cheer : Mood.happy,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Center(
          child: AspectRatio(
            aspectRatio: 0.82,
            child: LayoutBuilder(
              builder: (context, box) => GestureDetector(
                onPanDown: (d) {
                  _last = null;
                  _move(d.localPosition, box.biggest);
                },
                onPanUpdate: (d) => _move(d.localPosition, box.biggest),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(
                      width: 4,
                      color: color.withValues(alpha: 0.3),
                    ),
                  ),
                  child: CustomPaint(
                    size: box.biggest,
                    painter: _TracePainter(
                      tracer: _tracer,
                      progress: _tracer.stroke * 1000 + _tracer.reached,
                      color: color,
                      track: context.colors.onSurface.withValues(alpha: 0.10),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TracePainter extends CustomPainter {
  const _TracePainter({
    required this.tracer,
    required this.progress,
    required this.color,
    required this.track,
  });

  final NumeralTracer tracer;

  /// Changes whenever the drawing does.
  final int progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    Offset at(Spot s) => Offset(s.x * size.width, s.y * size.height);
    void line(List<Spot> spots, Color color, double width) {
      if (spots.isEmpty) return;
      final path = Path()..moveTo(at(spots.first).dx, at(spots.first).dy);
      for (final s in spots.skip(1)) {
        path.lineTo(at(s).dx, at(s).dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.width * width
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = color,
      );
    }

    for (final s in tracer.strokes) {
      line(s, track, 0.17);
    }
    for (var i = 0; i < tracer.stroke; i++) {
      line(tracer.strokes[i], color, 0.14);
    }
    if (tracer.isDone) return;
    final current = tracer.strokes[tracer.stroke];
    if (tracer.reached > 0) {
      line(current.take(tracer.reached).toList(), color, 0.14);
    }
    for (var i = tracer.reached; i < current.length; i += 3) {
      canvas.drawCircle(
        at(current[i]),
        size.width * 0.011,
        Paint()..color = color.withValues(alpha: 0.7),
      );
    }
    final target = at(tracer.target!);
    canvas
      ..drawCircle(
        target,
        size.width * 0.085,
        Paint()..color = Play.star.withValues(alpha: 0.45),
      )
      ..drawCircle(target, size.width * 0.055, Paint()..color = Play.star);
    // Arrow towards the next spots.
    final ahead = at(current[min(tracer.reached + 5, current.length - 1)]);
    final direction = ahead - target;
    if (direction.distance < 1) return;
    final angle = direction.direction;
    final r = size.width * 0.03;
    canvas.drawPath(
      Path()..addPolygon([
        for (final a in [0.0, 2.4, -2.4])
          target + Offset(cos(angle + a), sin(angle + a)) * r,
      ], true),
      Paint()..color = const Color(0xFF78350F),
    );
  }

  @override
  bool shouldRepaint(_TracePainter old) =>
      old.tracer != tracer || old.progress != progress || old.track != track;
}
