import 'package:lingoleap/core/core.dart';

import '../../domain/rewards.dart';

IconData medalIcon(Medal medal) => switch (medal) {
  Medal.streak => Icons.local_fire_department_rounded,
  Medal.scholar => Icons.school_rounded,
  Medal.collector => Icons.translate_rounded,
  Medal.sharp => Icons.gps_fixed_rounded,
  Medal.xp => Icons.bolt_rounded,
  Medal.reader => Icons.auto_stories_rounded,
};

/// Bronze, silver, gold, then emerald.
Color medalColor(BuildContext context, int level) => switch (level) {
  0 => context.colors.onSurfaceVariant,
  1 => const Color(0xFFC17A3A),
  2 => const Color(0xFF7F92A6),
  3 => const Color(0xFFE09B00),
  _ => const Color(0xFF14A06B),
};

class MedalIcon extends StatelessWidget {
  const MedalIcon({super.key, required this.progress, this.size = 56});

  final MedalProgress progress;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = medalColor(context, progress.level);
    return Container(
      width: size,
      height: size,
      decoration: ShapeDecoration(
        color: color.withValues(alpha: progress.level == 0 ? 0.12 : 1),
        shape: const StarBorder.polygon(sides: 6, pointRounding: 0.35),
      ),
      child: Icon(
        medalIcon(progress.medal),
        size: size * 0.46,
        color: progress.level == 0 ? color : Colors.white,
      ),
    );
  }
}

class MedalBadge extends StatelessWidget {
  const MedalBadge({super.key, required this.progress});

  final MedalProgress progress;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
    child: Column(
      children: [
        MedalIcon(progress: progress),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(progress.medal.title, style: context.text.titleSmall),
        ),
        Text(
          progress.level == 0 ? 'Locked' : 'Level ${progress.level}',
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}
