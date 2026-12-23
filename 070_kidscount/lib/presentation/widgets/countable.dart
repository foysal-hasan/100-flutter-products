import 'package:kidscount/core/core.dart';

const _objects = [
  (Icons.apple, Color(0xFFEF4444)),
  (Icons.cruelty_free_rounded, Color(0xFF8B5CF6)),
  (Icons.local_florist_rounded, Color(0xFFEC4899)),
  (Icons.directions_car_rounded, Color(0xFF0EA5E9)),
  (Icons.sailing_rounded, Color(0xFF0284C7)),
  (Icons.cookie_rounded, Color(0xFFB45309)),
  (Icons.icecream_rounded, Color(0xFFF97316)),
  (Icons.emoji_nature_rounded, Color(0xFFCA8A04)),
];

/// One countable picture.
class Countable extends StatelessWidget {
  const Countable(
    this.object, {
    super.key,
    required this.size,
    this.isGone = false,
  });

  final int object;
  final double size;

  /// Faded and crossed out.
  final bool isGone;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _objects[object % _objects.length];
    return Stack(
      alignment: Alignment.center,
      children: [
        Icon(
          icon,
          size: size,
          color: color.withValues(alpha: isGone ? 0.28 : 1),
        ),
        if (isGone)
          Icon(
            Icons.close_rounded,
            size: size * 0.9,
            color: context.colors.onSurface,
          ),
      ],
    );
  }
}

/// [count] pictures in rows of at most five, so amounts are easy to grasp.
class CountableGroup extends StatelessWidget {
  const CountableGroup({
    super.key,
    required this.count,
    required this.object,
    required this.size,
    this.gone = 0,
  });

  final int count;
  final int object;
  final double size;

  /// The last ones are crossed out.
  final int gone;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$count things',
    excludeSemantics: true,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var row = 0; row * 5 < count; row++)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = row * 5; i < count && i < row * 5 + 5; i++)
                Countable(object, size: size, isGone: i >= count - gone),
            ],
          ),
      ],
    ),
  );
}
