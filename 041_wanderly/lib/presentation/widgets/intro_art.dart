import 'package:wanderly/core/core.dart';

import '../../domain/trip.dart';
import 'kinds.dart';
import 'scene.dart';

/// Onboarding illustration: a day plan floating over a landscape.
class PlanArtwork extends StatelessWidget {
  const PlanArtwork({super.key});

  @override
  Widget build(BuildContext context) => const Scene(
    color: Color(0xFF0D9488),
    style: 'Mountain',
    seed: 4,
    radius: 28,
    child: Padding(
      padding: EdgeInsets.all(22),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 280,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              _PlanLine('08:00', 'Pass lookout', ActivityKind.sight, 0),
              _PlanLine('12:30', 'Tagine lunch', ActivityKind.food, 26),
              _PlanLine(
                '16:15',
                'Train to the coast',
                ActivityKind.transport,
                0,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _PlanLine extends StatelessWidget {
  const _PlanLine(this.time, this.title, this.kind, this.inset);

  final String time;
  final String title;
  final ActivityKind kind;
  final double inset;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(left: inset, right: 26 - inset),
    child: AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          KindBadge(icon: kind.icon, color: kind.color, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleSmall),
                Text(time, style: context.text.bodySmall),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Onboarding illustration: a shared bill split three ways.
class SplitArtwork extends StatelessWidget {
  const SplitArtwork({super.key});

  @override
  Widget build(BuildContext context) => Scene(
    color: const Color(0xFFEA580C),
    style: 'City',
    seed: 8,
    radius: 28,
    child: Padding(
      padding: const EdgeInsets.all(22),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 270,
          child: AppCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Harbour dinner', style: context.text.titleMedium),
                Text(r'$96.00', style: context.text.headlineMedium),
                const SizedBox(height: 14),
                for (final (name, share) in const [
                  ('Alex Morgan', r'paid, gets $64.00'),
                  ('Priya Nair', r'owes $32.00'),
                  ('Tom Becker', r'owes $32.00'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Avatar(name, size: 30),
                        const SizedBox(width: 10),
                        Expanded(child: Text(name.split(' ').first)),
                        Text(share, style: context.text.labelMedium),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Sign-in header.
class WelcomeArtwork extends StatelessWidget {
  const WelcomeArtwork({super.key});

  @override
  Widget build(BuildContext context) => Scene(
    color: const Color(0xFF0891B2),
    style: 'Beach',
    seed: 2,
    radius: 26,
    child: SceneShade(
      child: Align(
        alignment: Alignment.bottomRight,
        child: Text(
          'Wanderly',
          style: context.text.headlineMedium?.copyWith(color: Colors.white),
        ),
      ),
    ),
  );
}
