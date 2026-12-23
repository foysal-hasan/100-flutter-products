import 'package:fastwindow/core/core.dart';

import 'fast_ring.dart';

/// The running timer as it appears in the app.
class IntroTimerArt extends StatelessWidget {
  const IntroTimerArt({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(28),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(28),
      color: context.colors.primary.withValues(alpha: 0.1),
    ),
    child: FittedBox(
      child: SizedBox(
        width: 286,
        child: Column(
          spacing: 24,
          children: [
            FastRing(
              progress: 0.72,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Fasting',
                    style: context.text.titleSmall?.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                  Text('11:31:20', style: context.text.displaySmall),
                  const Text('4:28:40 left'),
                ],
              ),
            ),
            AppCard(
              child: Row(
                children: [
                  for (final (label, time) in const [
                    ('Started', 'Mon 20:00'),
                    ('16 h goal', 'Tue 12:00'),
                  ])
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label, style: context.text.bodySmall),
                          Text(time, style: context.text.titleMedium),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Day dial with meals inside the eating window.
class IntroDialArt extends StatelessWidget {
  const IntroDialArt({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(28),
      color: context.colors.tertiary.withValues(alpha: 0.1),
    ),
    child: FittedBox(
      child: DayDial(
        spans: const [(0, 725), (1200, 1440)],
        meals: const [760, 940, 1150],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('16:8', style: context.text.headlineSmall),
            Text('3 meals', style: context.text.bodySmall),
          ],
        ),
      ),
    ),
  );
}

/// Dial above the sign-in form.
class AuthArt extends StatelessWidget {
  const AuthArt({super.key});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      gradient: LinearGradient(
        colors: [
          context.colors.primary.withValues(alpha: 0.18),
          context.colors.tertiary.withValues(alpha: 0.18),
        ],
      ),
    ),
    child: Center(
      child: DayDial(
        size: 156,
        spans: const [(0, 725), (1200, 1440)],
        meals: const [760, 940, 1150],
        child: Icon(
          Icons.restaurant_rounded,
          color: context.colors.tertiary,
          size: 32,
        ),
      ),
    ),
  );
}
