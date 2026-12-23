import 'package:simmer/core/core.dart';

import 'food_art.dart';

/// Onboarding: a large plate surrounded by smaller ones.
class IntroTable extends StatelessWidget {
  const IntroTable({super.key});

  @override
  Widget build(BuildContext context) => FoodArt(
    'pasta',
    color: context.colors.primary,
    radius: 32,
    scale: 0.86,
    child: const Stack(
      children: [
        Positioned(left: -26, top: -26, child: _Plate('soup', 0xFFCFA52B, 124)),
        Positioned(right: -20, top: 8, child: _Plate('oats', 0xFF7D8F4E, 104)),
        Positioned(left: 6, bottom: 14, child: _Plate('bowl', 0xFF5B9A3C, 100)),
        Positioned(
          right: -28,
          bottom: -24,
          child: _Plate('pan', 0xFF3F7F5A, 140),
        ),
      ],
    ),
  );
}

class _Plate extends StatelessWidget {
  const _Plate(this.art, this.color, this.size);

  final String art;
  final int color;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: FoodArt(art, color: Color(color), radius: size, scale: 0.86),
  );
}

/// Onboarding: a planned week turning into a list.
class IntroPlan extends StatelessWidget {
  const IntroPlan({super.key});

  static const _days = [
    ('Mon', 'Coconut lentil dal', 'curry', 0xFFD4A017),
    ('Tue', 'Charred corn tacos', 'taco', 0xFFD97B29),
    ('Wed', 'Ginger salmon parcels', 'fish', 0xFFC8644F),
    ('Thu', 'Lemon chickpea soup', 'soup', 0xFFCFA52B),
  ];

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: context.colors.tertiary.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(32),
    ),
    child: Column(
      spacing: Gap.md,
      children: [
        for (final (day, title, art, color) in _days)
          Expanded(
            child: AppCard(
              padding: const EdgeInsets.all(10),
              child: Row(
                spacing: Gap.md,
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: FoodArt(art, color: Color(color), radius: 16),
                  ),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            day,
                            style: context.text.labelMedium?.copyWith(
                              color: context.colors.primary,
                            ),
                          ),
                          Text(title, style: context.text.titleSmall),
                        ],
                      ),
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

class AuthBanner extends StatelessWidget {
  const AuthBanner({super.key});

  @override
  Widget build(BuildContext context) => FoodArt(
    'pan',
    color: context.colors.tertiary,
    radius: 32,
    scale: 0.92,
    sides: const ['soup', 'loaf'],
  );
}
