import 'package:forkful/core/core.dart';

import 'food_art.dart';
import 'route_map.dart';

/// Onboarding collage made of menu illustrations.
class IntroCollage extends StatelessWidget {
  const IntroCollage({super.key});

  static const _tiles = [
    ('burger', 0xFFC8452D),
    ('ramen', 0xFF28527A),
    ('taco', 0xFFB23A67),
    ('pizza', 0xFF2F7D4F),
    ('bowl', 0xFF5B9A3C),
    ('bao', 0xFF8C4A9E),
  ];

  @override
  Widget build(BuildContext context) => Column(
    spacing: Gap.md,
    children: [
      for (var row = 0; row < 3; row++)
        Expanded(
          child: Row(
            spacing: Gap.md,
            children: [
              for (var col = 0; col < 2; col++)
                Expanded(
                  flex: (row + col).isEven ? 6 : 4,
                  child: SizedBox.expand(
                    child: FoodArt(
                      _tiles[row * 2 + col].$1,
                      color: Color(_tiles[row * 2 + col].$2),
                      radius: 26,
                      scale: 0.8,
                    ),
                  ),
                ),
            ],
          ),
        ),
    ],
  );
}

/// Onboarding preview of live tracking.
class IntroTracking extends StatelessWidget {
  const IntroTracking({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Stack(
      children: [
        RouteMap(progress: 0.62, height: constraints.maxHeight),
        Positioned(
          left: 16,
          right: 16,
          bottom: 16,
          child: AppCard(
            child: Row(
              spacing: Gap.md,
              children: [
                const SizedBox.square(
                  dimension: 52,
                  child: FoodArt(
                    'burger',
                    color: Color(0xFFC8452D),
                    radius: 14,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('On the way', style: context.text.titleMedium),
                      Text(
                        'Ember & Bun',
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '8 min',
                  style: context.text.titleLarge?.copyWith(
                    color: context.colors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// Banner above the sign-in form.
class AuthBanner extends StatelessWidget {
  const AuthBanner({super.key});

  @override
  Widget build(BuildContext context) => FoodArt(
    'pizza',
    color: context.colors.primary,
    radius: 28,
    scale: 0.92,
    sides: const ['burger', 'ramen'],
  );
}
