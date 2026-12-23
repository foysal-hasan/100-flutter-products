import 'package:brewhouse/core/core.dart';

import '../../domain/drink_config.dart';
import 'drink_art.dart';

/// Onboarding: a shelf of drinks with visible layers.
class IntroShelf extends StatelessWidget {
  const IntroShelf({super.key});

  static const _rows = [
    [('latte', 0xFFB98B5E), ('matcha', 0xFF6F9147)],
    [('icedlatte', 0xFFC08A4B), ('mocha', 0xFF6B3F2E)],
    [('croissant', 0xFFD9A05B), ('tonic', 0xFFB5662F)],
  ];

  @override
  Widget build(BuildContext context) => Column(
    spacing: Gap.md,
    children: [
      for (final (i, row) in _rows.indexed)
        Expanded(
          child: Row(
            spacing: Gap.md,
            children: [
              for (final (j, (art, color)) in row.indexed)
                Expanded(
                  flex: (i + j).isEven ? 6 : 5,
                  child: SizedBox.expand(
                    child: ArtPanel(
                      art: art,
                      color: Color(color),
                      radius: 26,
                      scale: 0.84,
                    ),
                  ),
                ),
            ],
          ),
        ),
    ],
  );
}

/// Onboarding: the stamp card, half full.
class IntroStamps extends StatelessWidget {
  const IntroStamps({super.key});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: const Color(0xFF3A271D),
      borderRadius: BorderRadius.circular(28),
    ),
    padding: const EdgeInsets.all(28),
    child: Column(
      spacing: 14,
      children: [
        for (var row = 0; row < 4; row++)
          Expanded(
            child: Row(
              spacing: 14,
              children: [
                for (var i = row * 2; i < row * 2 + 2; i++)
                  Expanded(
                    child: _Stamp(index: i, filled: i < 5),
                  ),
              ],
            ),
          ),
      ],
    ),
  );
}

class _Stamp extends StatelessWidget {
  const _Stamp({required this.index, required this.filled});

  final int index;
  final bool filled;

  @override
  Widget build(BuildContext context) => Container(
    alignment: Alignment.center,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(99),
      color: filled ? const Color(0xFFE8B873) : null,
      border: Border.all(
        color: filled ? const Color(0xFFE8B873) : Colors.white30,
        width: 2,
      ),
    ),
    child: Icon(
      index == 7 ? Icons.redeem_rounded : Icons.coffee_rounded,
      size: 34,
      color: filled ? const Color(0xFF3A271D) : Colors.white38,
    ),
  );
}

class AuthBanner extends StatelessWidget {
  const AuthBanner({super.key});

  @override
  Widget build(BuildContext context) => const Row(
    spacing: Gap.md,
    children: [
      Expanded(
        child: SizedBox.expand(
          child: ArtPanel(art: 'flat', color: Color(0xFF9C6B4A), radius: 24),
        ),
      ),
      Expanded(
        child: SizedBox.expand(
          child: ArtPanel(
            art: 'coldbrew',
            color: Color(0xFFD9A05B),
            radius: 24,
            config: DrinkConfig(size: CupSize.large),
          ),
        ),
      ),
    ],
  );
}
