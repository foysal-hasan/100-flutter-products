import 'package:quizarena/core/core.dart';

import '../../domain/career.dart';

class MedalIcon extends StatelessWidget {
  const MedalIcon({super.key, required this.progress, this.size = 56});

  final MedalProgress progress;
  final double size;

  static IconData _icon(Medal medal) => switch (medal) {
    Medal.brain => Icons.psychology_rounded,
    Medal.flawless => Icons.verified_rounded,
    Medal.loyal => Icons.today_rounded,
    Medal.survivor => Icons.favorite_rounded,
    Medal.duellist => Icons.sports_mma_rounded,
    Medal.author => Icons.edit_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final color = switch (progress.level) {
      0 => context.colors.outlineVariant,
      1 => const Color(0xFFC2783A),
      2 => const Color(0xFF94A3B8),
      _ => const Color(0xFFEAB308),
    };
    return Semantics(
      label: '${progress.medal.title}, level ${progress.level}',
      child: Container(
        width: size,
        height: size,
        decoration: ShapeDecoration(
          color: color,
          shape: const StarBorder(
            points: 8,
            innerRadiusRatio: 0.84,
            pointRounding: 0.5,
            valleyRounding: 0.4,
          ),
        ),
        child: Icon(
          _icon(progress.medal),
          size: size * 0.46,
          color: progress.level == 0
              ? context.colors.onSurfaceVariant
              : const Color(0xFF1C1030),
        ),
      ),
    );
  }
}
