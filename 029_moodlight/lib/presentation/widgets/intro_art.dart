import 'package:moodlight/core/core.dart';

import '../../domain/mood_entry.dart';
import 'mood_context.dart';
import 'mood_face.dart';

/// Glowing face surrounded by the other moods.
class IntroFacesArt extends StatelessWidget {
  const IntroFacesArt({super.key});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(36),
      gradient: RadialGradient(
        radius: 0.9,
        colors: [
          context.colors.primary.withValues(alpha: 0.5),
          context.colors.tertiary.withValues(alpha: 0.12),
        ],
      ),
    ),
    child: const Stack(
      children: [
        Align(child: MoodFace(Mood.great, size: 168)),
        Align(
          alignment: Alignment(-0.78, -0.72),
          child: MoodFace(Mood.okay, size: 76),
        ),
        Align(
          alignment: Alignment(0.8, -0.58),
          child: MoodFace(Mood.good, size: 62),
        ),
        Align(
          alignment: Alignment(-0.72, 0.74),
          child: MoodFace(Mood.low, size: 60),
        ),
        Align(
          alignment: Alignment(0.72, 0.7),
          child: MoodFace(Mood.awful, size: 78),
        ),
      ],
    ),
  );
}

/// Field of mood-coloured pixels.
class IntroPixelsArt extends StatelessWidget {
  const IntroPixelsArt({super.key});

  @override
  Widget build(BuildContext context) => Column(
    spacing: 8,
    children: [
      for (var row = 0; row < 11; row++)
        Expanded(
          child: Row(
            spacing: 8,
            children: [
              for (var col = 0; col < 8; col++)
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: context.moodColor(
                        Mood.values[(row * 7 + col * 5 + row * col) % 5],
                      ),
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
            ],
          ),
        ),
    ],
  );
}

/// Row of faces above the sign-in form.
class AuthArt extends StatelessWidget {
  const AuthArt({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 18),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(32),
      gradient: LinearGradient(
        colors: [
          context.colors.tertiary.withValues(alpha: 0.24),
          context.colors.primary.withValues(alpha: 0.3),
        ],
      ),
    ),
    child: Center(
      child: FittedBox(
        child: Row(
          spacing: 10,
          children: [for (final mood in Mood.values) MoodFace(mood, size: 58)],
        ),
      ),
    ),
  );
}
