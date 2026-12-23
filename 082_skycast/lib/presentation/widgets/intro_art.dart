import 'package:skycast/core/core.dart';

import '../../domain/weather.dart';
import 'sky_scene.dart';

/// The app's own animated sky with a sample reading.
class SkyArtwork extends StatelessWidget {
  const SkyArtwork({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: SkyScene(
      sky: Sky.partly,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              '21°',
              style: context.text.displayLarge?.copyWith(
                color: Colors.white,
                fontSize: 92,
                height: 1,
              ),
            ),
            Text(
              'Rain from 17:00',
              style: context.text.titleLarge?.copyWith(color: Colors.white),
            ),
          ],
        ),
      ),
    ),
  );
}

/// A day of activity scores: good hours stand tall.
class PlannerArtwork extends StatelessWidget {
  const PlannerArtwork({super.key});

  static const _scores = [.2, .25, .4, .62, .9, 1.0, .94, .7, .35, .15];

  @override
  Widget build(BuildContext context) => ArtTile(
    color: const Color(0xFF1E6F8F),
    seed: 8,
    radius: 28,
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.directions_bike_rounded,
                color: Colors.white,
                size: 34,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  'Great from 11:00 to 14:00',
                  style: context.text.titleMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final score in _scores)
                  Expanded(
                    child: FractionallySizedBox(
                      heightFactor: score,
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: score > 0.85
                              ? const Color(0xFFFBBF24)
                              : Colors.white.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
