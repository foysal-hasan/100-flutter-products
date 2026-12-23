import 'package:focusdial/core/core.dart';

import 'dial.dart';

/// Onboarding illustration: the dial, set to 25 minutes.
class DialArt extends StatelessWidget {
  const DialArt({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF3B0D0D), Color(0xFF120404)],
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Dial(
            minutes: 25,
            color: const Color(0xFFF87171),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '25:00',
                  style: context.text.displayLarge?.copyWith(
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Turn to set',
                  style: context.text.titleMedium?.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
