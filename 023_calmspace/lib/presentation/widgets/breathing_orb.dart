import 'package:calmspace/core/core.dart';

/// Layered circles that swell and settle. [scale] is 0 to 1.
class BreathingOrb extends StatelessWidget {
  const BreathingOrb({
    super.key,
    required this.scale,
    required this.duration,
    required this.child,
    this.size = 270,
    this.color,
  });

  final double scale;
  final Duration duration;
  final double size;
  final Color? color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tone = color ?? context.colors.primary;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (final (i, alpha) in const [0.12, 0.2, 0.9].indexed)
            AnimatedContainer(
              duration: duration,
              curve: Curves.easeInOut,
              width: size * (0.5 + 0.5 * scale) * (1 - i * 0.17),
              height: size * (0.5 + 0.5 * scale) * (1 - i * 0.17),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: tone.withValues(alpha: alpha),
              ),
            ),
          child,
        ],
      ),
    );
  }
}
