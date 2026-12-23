import 'package:pulsefit/core/core.dart';

const _icons = {
  'Chest': Icons.shield_rounded,
  'Back': Icons.airline_seat_flat_angled_rounded,
  'Shoulders': Icons.accessibility_new_rounded,
  'Arms': Icons.sports_handball_rounded,
  'Core': Icons.adjust_rounded,
  'Legs': Icons.directions_run_rounded,
  'Full body': Icons.bolt_rounded,
};

const _colors = {
  'Chest': Color(0xFFFF6B5E),
  'Back': Color(0xFF9B7BFF),
  'Shoulders': Color(0xFFFFB020),
  'Arms': Color(0xFF3BA7FF),
  'Core': Color(0xFF22C3B5),
  'Legs': Color(0xFFFF8A3D),
  'Full body': Color(0xFFE85C9A),
};

IconData muscleIcon(String muscle) =>
    _icons[muscle] ?? Icons.fitness_center_rounded;

Color muscleColor(String muscle) => _colors[muscle] ?? const Color(0xFF8A8D98);

/// Rounded square carrying the muscle's icon and colour.
class MuscleBadge extends StatelessWidget {
  const MuscleBadge(this.muscle, {super.key, this.size = 46});

  final String muscle;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: muscleColor(muscle).withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(size * 0.32),
    ),
    child: Icon(
      muscleIcon(muscle),
      size: size * 0.5,
      color: muscleColor(muscle),
    ),
  );
}
