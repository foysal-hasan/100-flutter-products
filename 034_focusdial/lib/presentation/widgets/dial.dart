import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:focusdial/core/core.dart';

/// Sixty-minute dial, like a kitchen timer: the lit part is [minutes]. With
/// [onTurn] the ring can be dragged to choose a length in steps of five.
class Dial extends StatefulWidget {
  const Dial({
    super.key,
    required this.minutes,
    required this.color,
    required this.child,
    this.onTurn,
  });

  /// May be fractional. Above 60 the whole ring is lit.
  final double minutes;
  final Color color;
  final Widget child;
  final ValueChanged<int>? onTurn;

  @override
  State<Dial> createState() => _DialState();
}

class _DialState extends State<Dial> {
  int? _last;

  /// Only the ring turns the dial, so that the page still scrolls from inside.
  bool _isOnRing(Offset position, double size) {
    final distance = (position - Offset(size / 2, size / 2)).distance;
    return distance > size * 0.33 && distance < size * 0.54;
  }

  void _turn(Offset position, double size) {
    final angle = (position - Offset(size / 2, size / 2)).direction;
    final turns = (angle / (math.pi * 2) + 0.25) % 1;
    final step = (turns * 12).round();
    final minutes = step == 0 ? 60 : step * 5;
    // Ignore the jump between 5 and 60 while dragging past the top.
    final last = _last;
    if (minutes == last || last != null && (minutes - last).abs() > 30) return;
    _last = minutes;
    widget.onTurn!(minutes);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final size = box.biggest.shortestSide;
      final onTurn = widget.onTurn;
      final face = SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _DialPainter(
            minutes: widget.minutes,
            color: widget.color,
            track: context.colors.outlineVariant,
            handle: onTurn != null,
          ),
          child: Center(child: widget.child),
        ),
      );
      if (onTurn == null) return face;
      final current = widget.minutes.round();
      return Semantics(
        slider: true,
        label: 'Session length',
        value: '$current minutes',
        increasedValue: '${math.min(60, current + 5)} minutes',
        decreasedValue: '${math.max(5, current - 5)} minutes',
        onIncrease: () => onTurn(math.min(60, current + 5)),
        onDecrease: () => onTurn(math.max(5, current - 5)),
        child: RawGestureDetector(
          gestures: {
            _RingRecognizer:
                GestureRecognizerFactoryWithHandlers<_RingRecognizer>(
                  _RingRecognizer.new,
                  (recognizer) => recognizer
                    ..accepts = ((position) => _isOnRing(position, size))
                    ..onStart = (details) {
                      _last = null;
                      _turn(details.localPosition, size);
                    }
                    ..onUpdate = (details) =>
                        _turn(details.localPosition, size),
                ),
          },
          child: face,
        ),
      );
    },
  );
}

/// Claims drags that begin on the ring before a surrounding scroll view does.
class _RingRecognizer extends PanGestureRecognizer {
  bool Function(Offset localPosition) accepts = (_) => true;

  @override
  bool isPointerAllowed(PointerEvent event) =>
      accepts(event.localPosition) && super.isPointerAllowed(event);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.minutes,
    required this.color,
    required this.track,
    required this.handle,
  });

  final double minutes;
  final Color color;
  final Color track;
  final bool handle;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 6;
    Offset direction(double minute) =>
        Offset.fromDirection(minute / 60 * math.pi * 2 - math.pi / 2);
    final lit = minutes.clamp(0, 60).toDouble();
    if (lit > 0) {
      canvas.drawCircle(
        center,
        radius * 0.98,
        Paint()
          ..shader = RadialGradient(
            colors: [color.withValues(alpha: 0.16), color.withValues(alpha: 0)],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }
    for (var i = 0; i < 60; i++) {
      final major = i % 5 == 0;
      final strength = (lit - i).clamp(0.0, 1.0);
      canvas.drawLine(
        center + direction(i.toDouble()) * (radius - (major ? 28 : 19)),
        center + direction(i.toDouble()) * radius,
        Paint()
          ..color = Color.lerp(track, color, strength)!
          ..strokeWidth = major ? 5 : 3
          ..strokeCap = StrokeCap.round,
      );
    }
    if (handle) {
      final at = center + direction(lit) * (radius - 14);
      canvas
        ..drawCircle(at, 13, Paint()..color = color)
        ..drawCircle(at, 5, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.minutes != minutes ||
      old.color != color ||
      old.track != track ||
      old.handle != handle;
}
