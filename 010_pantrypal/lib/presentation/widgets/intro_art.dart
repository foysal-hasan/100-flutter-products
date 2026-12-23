import 'dart:math' as math;

import 'package:pantrypal/core/core.dart';

import 'product_art.dart';

/// A stocked cupboard drawn from the app's own products.
class IntroShelves extends StatelessWidget {
  const IntroShelves({super.key, this.rows = _all});

  final List<List<String>> rows;

  static const _all = [
    ['tin', 'pasta', 'jar'],
    ['milk', 'eggs', 'cheese'],
    ['apple', 'bread', 'leaves'],
    ['bag', 'soap', 'frozen'],
  ];

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: ColoredBox(
        color: dark ? const Color(0xFF22302A) : const Color(0xFFDDEFE5),
        child: Column(
          children: [
            for (final row in rows) ...[
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: LayoutBuilder(
                    builder: (context, constraints) => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final art in row)
                          ProductArt(
                            art,
                            size: math.min(
                              constraints.maxHeight.clamp(20, 96),
                              constraints.maxWidth / row.length - 10,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                height: 11,
                color: dark ? const Color(0xFF6E5233) : const Color(0xFFD3A873),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Onboarding: a yoghurt with two days left.
class IntroExpiry extends StatelessWidget {
  const IntroExpiry({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: context.colors.tertiary.withValues(alpha: 0.25),
      borderRadius: BorderRadius.circular(28),
    ),
    child: Column(
      children: [
        const Expanded(
          child: FittedBox(child: ProductArt('banana', size: 200)),
        ),
        const SizedBox(height: Gap.lg),
        AppCard(
          child: Row(
            spacing: Gap.md,
            children: [
              const ProductTile('stack', size: 52),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bananas, 2 days left',
                      style: context.text.titleSmall?.copyWith(
                        color: const Color(0xFFC47A12),
                      ),
                    ),
                    Text('How about pancakes?', style: context.text.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class AuthBanner extends StatelessWidget {
  const AuthBanner({super.key});

  @override
  Widget build(BuildContext context) => const IntroShelves(
    rows: [
      ['milk', 'cheese', 'tomato', 'pasta'],
    ],
  );
}
