import 'package:mathsprint/core/core.dart';

import '../../domain/facts.dart';
import '../../domain/run.dart';
import '../../domain/skill.dart';

const trackRed = Color(0xFFD9392F);
const goodGreen = Color(0xFF16A34A);

const playerColors = [
  0xFFEF4444,
  0xFF2563EB,
  0xFF0D9488,
  0xFFD97706,
  0xFF9333EA,
  0xFFDB2777,
];

Color skillColor(Skill? skill) => switch (skill) {
  Skill.addition => const Color(0xFFEF4444),
  Skill.subtraction => const Color(0xFF2563EB),
  Skill.multiplication => const Color(0xFFD97706),
  Skill.division => const Color(0xFF0D9488),
  Skill.missing => const Color(0xFF9333EA),
  Skill.squares => const Color(0xFFDB2777),
  Skill.percent => const Color(0xFF4D8B0C),
  Skill.order => const Color(0xFF4F46E5),
  null => const Color(0xFF334155),
};

IconData playerIcon(String name) => switch (name) {
  'rocket' => Icons.rocket_launch_rounded,
  'cat' => Icons.pets_rounded,
  'bolt' => Icons.bolt_rounded,
  'star' => Icons.star_rounded,
  'ball' => Icons.sports_soccer_rounded,
  'leaf' => Icons.eco_rounded,
  'music' => Icons.music_note_rounded,
  _ => Icons.anchor_rounded,
};

IconData runIcon(RunKind kind) => switch (kind) {
  RunKind.sprint => Icons.timer_rounded,
  RunKind.marathon => Icons.directions_run_rounded,
  RunKind.survival => Icons.gpp_maybe_rounded,
  RunKind.practice => Icons.self_improvement_rounded,
  RunKind.daily => Icons.today_rounded,
  RunKind.custom => Icons.tune_rounded,
};

Color factColor(BuildContext context, FactState state) => switch (state) {
  FactState.unseen => context.colors.outlineVariant,
  FactState.weak => const Color(0xFFEF4444),
  FactState.learning => const Color(0xFFF5B533),
  FactState.fast => const Color(0xFF22A35A),
};

/// Square tile with the operation symbol.
class SkillBadge extends StatelessWidget {
  const SkillBadge(this.skill, {super.key, this.size = 46});

  final Skill? skill;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * 0.14),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: skillColor(skill),
      borderRadius: BorderRadius.circular(8),
    ),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        skill?.symbol ?? '±',
        style: context.text.headlineMedium?.copyWith(
          color: Colors.white,
          fontSize: size * 0.56,
          height: 1.1,
        ),
      ),
    ),
  );
}

class PlayerAvatar extends StatelessWidget {
  const PlayerAvatar({
    super.key,
    required this.icon,
    required this.color,
    this.size = 44,
  });

  final String icon;
  final int color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: Color(color), shape: BoxShape.circle),
    child: Icon(playerIcon(icon), color: Colors.white, size: size * 0.54),
  );
}

/// `3.4 s`
String secondsLabel(double seconds) => '${seconds.toStringAsFixed(1)} s';

/// `1:04.2`
String raceTime(int ms) {
  final minutes = ms ~/ 60000;
  final rest = (ms % 60000) / 1000;
  return minutes == 0
      ? '${rest.toStringAsFixed(1)} s'
      : '$minutes:${rest.toStringAsFixed(1).padLeft(4, '0')}';
}

/// Main figure of a run: time for a marathon, score otherwise.
String runFigure(Run run) =>
    run.kind == RunKind.marathon ? raceTime(run.marathonMs) : '${run.score}';
