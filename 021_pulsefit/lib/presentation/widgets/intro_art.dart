import 'package:pulsefit/core/core.dart';

import 'body_map.dart';

/// Onboarding and sign-in illustration built from the muscle map.
class IntroArt extends StatelessWidget {
  const IntroArt({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) => ArtTile(
    color: const Color(0xFFD92D3A),
    seed: 4,
    radius: 28,
    child: Center(
      child: FittedBox(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: BodyMap(
            height: compact ? 120 : 260,
            color: Colors.white,
            idle: Colors.white.withValues(alpha: 0.18),
            levels: const {
              'Chest': 1,
              'Shoulders': 0.8,
              'Back': 0.9,
              'Arms': 0.5,
              'Legs': 0.35,
            },
          ),
        ),
      ),
    ),
  );
}

/// Mock set log used on the second onboarding slide.
class LogArt extends StatelessWidget {
  const LogArt({super.key});

  @override
  Widget build(BuildContext context) => ArtTile(
    color: const Color(0xFF5B3FD6),
    seed: 9,
    radius: 28,
    child: Center(
      child: FittedBox(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            spacing: 12,
            children: [
              for (final (load, reps, done) in const [
                ('60 kg', '8 reps', true),
                ('60 kg', '8 reps', true),
                ('62.5 kg', '8 reps', false),
              ])
                Container(
                  width: 270,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: done ? 0.16 : 1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        done
                            ? Icons.check_circle_rounded
                            : Icons.trending_up_rounded,
                        color: done ? Colors.white : const Color(0xFF5B3FD6),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          load,
                          style: context.text.titleLarge?.copyWith(
                            color: done ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                      Text(
                        reps,
                        style: context.text.titleSmall?.copyWith(
                          color: done ? Colors.white : Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
