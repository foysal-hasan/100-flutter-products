import 'package:museo/core/core.dart';

import '../../domain/museum.dart';
import '../widgets/painting.dart';

/// Full-screen picture with pinch and double-tap zoom.
class ZoomPage extends StatefulWidget {
  const ZoomPage({super.key, required this.artwork});

  final Artwork artwork;

  @override
  State<ZoomPage> createState() => _ZoomPageState();
}

class _ZoomPageState extends State<ZoomPage> {
  final _view = TransformationController();
  Offset _tap = Offset.zero;

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  void _toggle() {
    if (_view.value.getMaxScaleOnAxis() > 1.01) {
      _view.value = Matrix4.identity();
      return;
    }
    const scale = 2.6;
    _view.value = Matrix4.identity()
      ..translateByDouble(-_tap.dx * (scale - 1), -_tap.dy * (scale - 1), 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF120E0B),
    appBar: AppBar(
      backgroundColor: const Color(0xFF120E0B),
      foregroundColor: Colors.white,
    ),
    body: Column(
      children: [
        Expanded(
          child: GestureDetector(
            onDoubleTapDown: (d) => _tap = d.localPosition,
            onDoubleTap: _toggle,
            child: InteractiveViewer(
              transformationController: _view,
              maxScale: 6,
              child: Center(
                child: AspectRatio(
                  aspectRatio: 0.86,
                  child: Painting(widget.artwork),
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  widget.artwork.title,
                  textAlign: TextAlign.center,
                  style: context.text.titleLarge?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pinch or double-tap to look closer',
                  style: context.text.bodyMedium?.copyWith(
                    color: Colors.white60,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
