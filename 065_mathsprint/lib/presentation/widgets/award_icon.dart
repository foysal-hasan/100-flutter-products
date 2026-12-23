import 'package:mathsprint/core/core.dart';

import '../../domain/coach.dart';

class AwardIcon extends StatelessWidget {
  const AwardIcon({super.key, required this.progress, this.size = 56});

  final AwardProgress progress;
  final double size;

  static IconData _icon(Award award) => switch (award) {
    Award.runner => Icons.directions_run_rounded,
    Award.sharp => Icons.gps_fixed_rounded,
    Award.tables => Icons.grid_on_rounded,
    Award.regular => Icons.today_rounded,
    Award.climber => Icons.stairs_rounded,
    Award.streaker => Icons.local_fire_department_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final color = switch (progress.level) {
      0 => context.colors.outlineVariant,
      1 => const Color(0xFFB8733A),
      2 => const Color(0xFF7D8CA0),
      _ => const Color(0xFFDC9A12),
    };
    return Semantics(
      label: '${progress.award.title}, level ${progress.level}',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          border: Border.all(
            color: Color.lerp(color, Colors.white, 0.45)!,
            width: size * 0.07,
          ),
        ),
        child: Icon(
          _icon(progress.award),
          size: size * 0.5,
          color: progress.level == 0
              ? context.colors.onSurfaceVariant
              : Colors.white,
        ),
      ),
    );
  }
}
