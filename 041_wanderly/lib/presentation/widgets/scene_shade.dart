import 'package:wanderly/core/core.dart';

/// Darkens the lower part of a scene so white text stays readable.
class SceneShade extends StatelessWidget {
  const SceneShade({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.black.withValues(alpha: 0.25),
          Colors.black.withValues(alpha: 0.05),
          Colors.black.withValues(alpha: 0.72),
        ],
        stops: const [0, 0.3, 1],
      ),
    ),
    child: Padding(padding: padding ?? const EdgeInsets.all(20), child: child),
  );
}
