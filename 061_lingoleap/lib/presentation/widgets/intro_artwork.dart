import 'package:lingoleap/core/core.dart';

import 'chunky.dart';
import 'mascot.dart';
import 'palette.dart';

/// Coloured panel shared by the onboarding illustrations.
class _Panel extends StatelessWidget {
  const _Panel({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(32),
    ),
    padding: const EdgeInsets.all(20),
    child: Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(width: 290, child: child),
      ),
    ),
  );
}

/// Lupo asking a question from a real lesson.
class LessonArtwork extends StatelessWidget {
  const LessonArtwork({super.key});

  @override
  Widget build(BuildContext context) => _Panel(
    color: context.colors.primary,
    child: const Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        MascotSays('El gato bebe leche.', size: 110, mood: Mood.cheering),
        SizedBox(height: 4),
        OptionTile(label: 'The cat drinks milk', tone: OptionTone.right),
        OptionTile(label: 'The dog drinks water', tone: OptionTone.idle),
        OptionTile(label: 'The cat eats bread', tone: OptionTone.idle),
      ],
    ),
  );
}

/// Review intervals growing with each stage.
class MemoryArtwork extends StatelessWidget {
  const MemoryArtwork({super.key});

  @override
  Widget build(BuildContext context) => _Panel(
    color: gemColor,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 10,
          children: [
            for (final (i, label) in const [
              '1 d',
              '3 d',
              '1 wk',
              '2 wk',
              '5 wk',
            ].indexed)
              Expanded(
                child: Column(
                  children: [
                    Text(label, style: context.text.labelLarge),
                    const SizedBox(height: 6),
                    Container(
                      height: 40.0 + i * 34,
                      decoration: BoxDecoration(
                        color: Color.lerp(
                          context.colors.tertiary,
                          gemColor,
                          i / 4,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
        const MascotSays('la manzana', mood: Mood.thinking),
      ],
    ),
  );
}

class LeagueArtwork extends StatelessWidget {
  const LeagueArtwork({super.key});

  @override
  Widget build(BuildContext context) => _Panel(
    color: context.colors.tertiary,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 10,
      children: [
        Icon(
          Icons.local_fire_department_rounded,
          size: 110,
          color: context.colors.tertiary,
        ),
        for (final (name, xp) in const [
          ('Noor', 195),
          ('You', 142),
          ('Theo', 138),
        ])
          AppCard(
            padding: const EdgeInsets.all(12),
            child: Row(
              spacing: 12,
              children: [
                Avatar(name, size: 34),
                Expanded(child: Text(name, style: context.text.titleMedium)),
                Text('$xp XP', style: context.text.titleSmall),
              ],
            ),
          ),
      ],
    ),
  );
}

class AuthArtwork extends StatelessWidget {
  const AuthArtwork({super.key});

  @override
  Widget build(BuildContext context) => _Panel(
    color: context.colors.primary,
    child: const MascotSays('¡Hola de nuevo!', size: 112, mood: Mood.cheering),
  );
}
