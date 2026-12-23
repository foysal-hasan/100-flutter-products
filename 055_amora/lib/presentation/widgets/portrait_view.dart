import 'package:amora/core/core.dart';

import '../../domain/profile.dart';
import 'portrait_painter.dart';

/// Illustrated person standing in for a photo. [shot] varies the setting.
class PortraitView extends StatelessWidget {
  const PortraitView(this.portrait, {super.key, this.shot = 0, this.label});

  final Portrait portrait;
  final int shot;
  final String? label;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: label,
    child: RepaintBoundary(
      child: CustomPaint(
        painter: PortraitPainter(portrait, shot),
        child: const SizedBox.expand(),
      ),
    ),
  );
}

/// Round portrait for lists.
class PortraitAvatar extends StatelessWidget {
  const PortraitAvatar(this.portrait, {super.key, this.size = 56, this.label});

  final Portrait portrait;
  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: ClipOval(child: PortraitView(portrait, label: label)),
  );
}
