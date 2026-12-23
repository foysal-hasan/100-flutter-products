import 'package:goalpot/core/core.dart';

import 'pot_jar.dart';

/// A shelf of jars, used by onboarding and sign-in.
class ShelfArt extends StatelessWidget {
  const ShelfArt({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF7C3AED), Color(0xFF4C1D95)],
        ),
      ),
      child: Center(
        child: FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                for (final row in const [
                  [
                    (0.85, 0xFFF59E0B, Icons.flight_takeoff_rounded, 112.0),
                    (0.4, 0xFF2DD4BF, Icons.umbrella_rounded, 92.0),
                  ],
                  [
                    (0.62, 0xFFF472B6, Icons.palette_rounded, 88.0),
                    (1.0, 0xFF34D399, Icons.check_rounded, 104.0),
                    (0.25, 0xFF60A5FA, Icons.laptop_mac_rounded, 92.0),
                  ],
                ]) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: 18,
                    children: [
                      for (final (fill, color, icon, height) in row)
                        JarFill(
                          ratio: fill,
                          color: Color(color),
                          icon: icon,
                          height: height,
                          onColor: true,
                        ),
                    ],
                  ),
                  Container(
                    width: 310,
                    height: 9,
                    margin: const EdgeInsets.only(bottom: 26),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDDD6FE),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// The three kinds of rules dropping money into one jar.
class RulesArt extends StatelessWidget {
  const RulesArt({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: ColoredBox(
      color: const Color(0xFFFEF3C7),
      child: Center(
        child: FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              spacing: 12,
              children: [
                for (final (icon, text, amount, indent) in const [
                  (Icons.bolt_rounded, 'Every Friday', r'+$15.00', 0.0),
                  (Icons.toll_rounded, 'Bakery, rounded up', r'+$0.60', 26.0),
                  (
                    Icons.local_cafe_rounded,
                    'Skipped a coffee',
                    r'+$4.50',
                    8.0,
                  ),
                ])
                  Padding(
                    padding: EdgeInsets.only(left: indent),
                    child: Container(
                      width: 260,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        spacing: 10,
                        children: [
                          Icon(icon, color: const Color(0xFF7C3AED)),
                          Expanded(
                            child: Text(
                              text,
                              style: context.text.titleSmall?.copyWith(
                                color: const Color(0xFF1F1147),
                              ),
                            ),
                          ),
                          Text(
                            amount,
                            style: context.text.titleSmall?.copyWith(
                              color: const Color(0xFF0D7A5F),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const Icon(
                  Icons.arrow_downward_rounded,
                  color: Color(0xFFB45309),
                ),
                const JarFill(
                  ratio: 0.55,
                  color: Color(0xFF7C3AED),
                  icon: Icons.music_note_rounded,
                  height: 128,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
