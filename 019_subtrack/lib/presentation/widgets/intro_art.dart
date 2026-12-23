import 'package:subtrack/core/core.dart';

import '../../domain/subscription.dart';
import 'glow_panel.dart';
import 'subscription_tile.dart';

const _tile = Color(0xFF1E1220);

/// Orbiting services around a monthly total, used by onboarding and sign-in.
class OrbitArt extends StatelessWidget {
  const OrbitArt({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: CustomPaint(
      painter: const GlowPainter(),
      child: Center(
        child: FittedBox(
          child: SizedBox.square(
            dimension: 330,
            child: Stack(
              alignment: Alignment.center,
              children: [
                for (final size in const [300.0, 208.0])
                  Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0x40FFFFFF)),
                    ),
                  ),
                Container(
                  width: 130,
                  height: 130,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        r'$187',
                        style: context.text.headlineMedium?.copyWith(
                          color: const Color(0xFFC81E6A),
                        ),
                      ),
                      Text(
                        'a month',
                        style: context.text.bodySmall?.copyWith(color: _tile),
                      ),
                    ],
                  ),
                ),
                for (final (name, category, x, y, size) in const [
                  ('Tunes', SubscriptionCategory.music, -0.75, -0.72, 62.0),
                  ('Video', SubscriptionCategory.video, 0.2, -0.98, 54.0),
                  ('Cloud', SubscriptionCategory.cloud, 0.95, -0.25, 58.0),
                  ('Gym', SubscriptionCategory.fitness, 0.62, 0.78, 64.0),
                  ('Play', SubscriptionCategory.games, -0.28, 0.98, 52.0),
                  ('News', SubscriptionCategory.news, -0.98, 0.3, 58.0),
                ])
                  Align(
                    alignment: Alignment(x, y),
                    child: ServiceArt(
                      name: name,
                      category: category,
                      size: size,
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

/// A trial about to turn into a charge.
class TrialArt extends StatelessWidget {
  const TrialArt({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: ColoredBox(
      color: _tile,
      child: Center(
        child: FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              spacing: 14,
              children: [
                for (final (name, category, line, amount, strong) in const [
                  (
                    'Draftly',
                    SubscriptionCategory.work,
                    'Trial ends tomorrow',
                    r'$11.00',
                    true,
                  ),
                  (
                    'Streamly',
                    SubscriptionCategory.video,
                    r'Now $2.00 more',
                    r'$15.99',
                    false,
                  ),
                  (
                    'Liftlab Gym',
                    SubscriptionCategory.fitness,
                    'Cancel by Friday',
                    r'$39.00',
                    false,
                  ),
                ])
                  Container(
                    width: 290,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: strong
                          ? const Color(0xFFC81E6A)
                          : const Color(0xFF33203A),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      spacing: 12,
                      children: [
                        ServiceArt(name: name, category: category),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: context.text.titleSmall?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                line,
                                style: context.text.bodySmall?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          amount,
                          style: context.text.titleSmall?.copyWith(
                            color: Colors.white,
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
    ),
  );
}
