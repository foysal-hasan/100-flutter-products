import 'package:sleepwell/core/core.dart';

import 'moon.dart';

/// Large moon over a starry sky with smaller phases below.
class MoonArt extends StatelessWidget {
  const MoonArt({super.key, this.compact = false});

  final bool compact;

  static const _lit = Color(0xFFF2C879);

  @override
  Widget build(BuildContext context) {
    final shade = Colors.white.withValues(alpha: 0.12);
    return NightSky(
      child: Center(
        child: FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                CustomPaint(
                  size: Size.square(compact ? 110 : 190),
                  painter: MoonPainter(0.86, lit: _lit, shade: shade),
                ),
                if (!compact) ...[
                  const SizedBox(height: 44),
                  Row(
                    spacing: 14,
                    children: [
                      for (final phase in const [0.2, 0.45, 0.7, 0.55, 0.95])
                        CustomPaint(
                          size: const Size.square(34),
                          painter: MoonPainter(phase, lit: _lit, shade: shade),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Two habits with their effect on the score.
class HabitArt extends StatelessWidget {
  const HabitArt({super.key});

  @override
  Widget build(BuildContext context) => NightSky(
    dawn: true,
    child: Center(
      child: FittedBox(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            spacing: 14,
            children: [
              for (final (icon, label, points, good) in const [
                (Icons.ac_unit_rounded, 'Cool room', '+12', true),
                (Icons.menu_book_rounded, 'Reading', '+7', true),
                (Icons.coffee_rounded, 'Late caffeine', '-15', false),
              ])
                Container(
                  width: 280,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(icon, color: Colors.white),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          label,
                          style: context.text.titleMedium?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Text(
                        points,
                        style: context.text.titleLarge?.copyWith(
                          color: good
                              ? const Color(0xFF9BE8C0)
                              : const Color(0xFFFFC2B3),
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
