import 'package:calmspace/core/core.dart';

import 'breathing_orb.dart';
import 'mood_style.dart';
import 'scene_art.dart';

/// Dusk landscape with a slowly glowing orb.
class DuskArt extends StatelessWidget {
  const DuskArt({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) => SceneArt(
    color: const Color(0xFF5B7DB1),
    seed: 3,
    radius: 28,
    night: true,
    skyOnly: true,
    child: Center(
      child: BreathingOrb(
        size: compact ? 120 : 230,
        scale: 0.7,
        color: Colors.white,
        duration: const Duration(seconds: 4),
        child: Icon(
          Icons.spa_rounded,
          size: compact ? 26 : 44,
          color: const Color(0xFF5B7DB1),
        ),
      ),
    ),
  );
}

/// A rising path of moods for the second onboarding slide.
class LiftArt extends StatelessWidget {
  const LiftArt({super.key});

  @override
  Widget build(BuildContext context) => SceneArt(
    color: const Color(0xFFD39B52),
    seed: 5,
    skyOnly: true,
    radius: 28,
    child: Center(
      child: FittedBox(
        child: SizedBox(
          width: 300,
          height: 300,
          child: Stack(
            children: [
              for (var level = 1; level <= 5; level++)
                Align(
                  alignment: Alignment(-1.1 + level * 0.38, 1.1 - level * 0.4),
                  child: CircleAvatar(
                    radius: 22.0 + level * 2,
                    backgroundColor: Colors.white,
                    child: Icon(
                      levelIcon(level),
                      size: 34,
                      color: levelColor(level),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
