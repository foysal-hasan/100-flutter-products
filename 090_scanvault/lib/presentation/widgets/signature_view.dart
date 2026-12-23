import 'package:scanvault/core/core.dart';

import '../../domain/geometry.dart';
import 'paper_view.dart';

/// Handwriting in a 2 to 1 box.
class SignatureView extends StatelessWidget {
  const SignatureView({super.key, required this.strokes, required this.color});

  final List<List<Point>> strokes;
  final Color color;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 2,
    child: CustomPaint(painter: _SignaturePainter(strokes, color)),
  );
}

class _SignaturePainter extends CustomPainter {
  const _SignaturePainter(this.strokes, this.color);

  final List<List<Point>> strokes;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) =>
      paintStrokes(canvas, Offset.zero & size, strokes, color);

  @override
  bool shouldRepaint(_SignaturePainter old) => true;
}

/// Writing surface that reports every stroke through [onChanged].
class SignaturePad extends StatefulWidget {
  const SignaturePad({
    super.key,
    required this.strokes,
    required this.color,
    required this.onChanged,
  });

  final List<List<Point>> strokes;
  final Color color;
  final ValueChanged<List<List<Point>>> onChanged;

  @override
  State<SignaturePad> createState() => _SignaturePadState();
}

class _SignaturePadState extends State<SignaturePad> {
  // Several touch events can arrive before the next frame rebuilds the pad.
  late List<List<Point>> _strokes = widget.strokes;

  @override
  void didUpdateWidget(SignaturePad old) {
    super.didUpdateWidget(old);
    _strokes = widget.strokes;
  }

  void _change(List<List<Point>> strokes) {
    _strokes = strokes;
    widget.onChanged(strokes);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final size = Size(box.maxWidth, box.maxWidth / 2);
      Point at(Offset position) => (
        x: (position.dx / size.width).clamp(0.0, 1.0),
        y: (position.dy / size.height).clamp(0.0, 1.0),
      );
      return GestureDetector(
        key: const ValueKey('signature_pad'),
        onPanStart: (details) => _change([
          ..._strokes,
          [at(details.localPosition)],
        ]),
        onPanUpdate: (details) => _change([
          ..._strokes.take(_strokes.length - 1),
          [..._strokes.last, at(details.localPosition)],
        ]),
        child: Container(
          width: size.width,
          height: size.height,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: context.colors.outlineVariant),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 20,
                right: 20,
                bottom: size.height * 0.24,
                child: Container(height: 1, color: const Color(0xFFB8C0CC)),
              ),
              if (_strokes.isEmpty)
                Center(
                  child: Text(
                    'Sign with your finger',
                    style: context.text.bodyLarge?.copyWith(
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                ),
              SignatureView(strokes: _strokes, color: widget.color),
            ],
          ),
        ),
      );
    },
  );
}
