import 'package:worldclock/core/core.dart';

import '../../data/city_catalog.dart';
import 'analog_clock.dart';
import 'world_map.dart';

/// Onboarding illustration: the live map above three clocks.
class IntroArt extends StatelessWidget {
  const IntroArt({super.key});

  static const _clocks = [
    ('San Francisco', 7, 10, true),
    ('London', 15, 10, true),
    ('Tokyo', 23, 10, false),
  ];

  @override
  Widget build(BuildContext context) => FittedBox(
    child: SizedBox(
      width: 330,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF16202F),
              borderRadius: BorderRadius.circular(24),
            ),
            child: WorldMap(
              utc: DateTime.utc(2026, 9, 20, 15, 10),
              cities: [
                for (final id in ['san-francisco', 'london', 'tokyo'])
                  catalogCity(id),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final (name, hour, minute, isDay) in _clocks)
                Column(
                  children: [
                    AnalogClock(
                      time: DateTime.utc(2026, 9, 20, hour, minute),
                      isDay: isDay,
                      size: 78,
                    ),
                    const SizedBox(height: 8),
                    Text(name, style: context.text.labelLarge),
                  ],
                ),
            ],
          ),
        ],
      ),
    ),
  );
}
